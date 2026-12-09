// TempoHub Relay + Discord Bot Slash Commands (Cloudflare Worker + KV)
//
// Variaveis Secretas (Settings > Variables and Secrets):
//   DISCORD_WEBHOOK    = URL da webhook do canal de logs
//   RELAY_TOKEN        = token secreto do Auth.lua
//   DISCORD_PUBLIC_KEY = Public Key do seu Bot no Discord Developer Portal (para /discord)
//   OWNER_DISCORD_ID   = Seu User ID do Discord (so voce pode usar comandos ADM)
//
// Binding KV (Settings > Bindings > Add > KV Namespace):
//   Variable name: TEMPO_KV

const RATE_LIMIT = 12;
const RATE_WINDOW_MS = 60_000;
const hits = new Map();

function limited(ip) {
  const now = Date.now();
  const arr = (hits.get(ip) || []).filter((t) => now - t < RATE_WINDOW_MS);
  arr.push(now);
  hits.set(ip, arr);
  if (hits.size > 5000) hits.clear();
  return arr.length > RATE_LIMIT;
}

const clip = (v, n = 200) => String(v ?? "").replace(/[`@]/g, "'").slice(0, n);

const DEFAULT_CONFIG = {
  maintenance: false,
  maintenanceMessage: "TempoHub pausado para atualizacao. Voltamos em breve!",
  announcement: "TempoHub v3.0 • Edicao Especial de Natal",
  extraWallpapers: [],
  extraMusic: [],
};

async function getConfig(env) {
  if (!env.TEMPO_KV) return DEFAULT_CONFIG;
  const raw = await env.TEMPO_KV.get("hub_config");
  if (!raw) return DEFAULT_CONFIG;
  try {
    return { ...DEFAULT_CONFIG, ...JSON.parse(raw) };
  } catch {
    return DEFAULT_CONFIG;
  }
}

async function saveConfig(env, cfg) {
  if (!env.TEMPO_KV) return false;
  await env.TEMPO_KV.put("hub_config", JSON.stringify(cfg));
  return true;
}

function hexToBytes(hex) {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) {
    out[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  }
  return out;
}

async function verifyDiscordSig(request, bodyText, publicKeyHex) {
  if (!publicKeyHex) return false;
  const sig = request.headers.get("X-Signature-Ed25519");
  const ts = request.headers.get("X-Signature-Timestamp");
  if (!sig || !ts) return false;
  try {
    const key = await crypto.subtle.importKey(
      "raw",
      hexToBytes(publicKeyHex),
      { name: "Ed25519" },
      false,
      ["verify"]
    );
    const data = new TextEncoder().encode(ts + bodyText);
    return await crypto.subtle.verify("Ed25519", key, hexToBytes(sig), data);
  } catch {
    return false;
  }
}

function jsonResp(obj, status = 200) {
  return new Response(JSON.stringify(obj), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

function discordReply(content, ephemeral = false) {
  return jsonResp({
    type: 4,
    data: { content, flags: ephemeral ? 64 : 0 },
  });
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    // 1. GET /config -> Hub le configuracao ao vivo (manutencao, wallpapers, musicas)
    if (request.method === "GET" && url.pathname === "/config") {
      const cfg = await getConfig(env);
      return jsonResp(cfg, 200);
    }

    // 2. POST /discord -> Slash Commands direto do seu canal do Discord!
    if (request.method === "POST" && url.pathname === "/discord") {
      const bodyText = await request.text();
      const valid = await verifyDiscordSig(request, bodyText, env.DISCORD_PUBLIC_KEY);
      if (!valid) return new Response("invalid signature", { status: 401 });

      const interaction = JSON.parse(bodyText);
      if (interaction.type === 1) return jsonResp({ type: 1 }); // Discord PING

      if (interaction.type === 2) {
        const callerId = interaction.member?.user?.id || interaction.user?.id || "";
        if (env.OWNER_DISCORD_ID && callerId !== env.OWNER_DISCORD_ID) {
          return discordReply("Apenas o Dono pode usar comandos do TempoHub.", true);
        }

        const cmd = interaction.data?.name;
        const opts = {};
        for (const o of interaction.data?.options || []) opts[o.name] = o.value;
        const cfg = await getConfig(env);

        if (cmd === "manutencao") {
          cfg.maintenance = Boolean(opts.ativo);
          if (opts.mensagem) cfg.maintenanceMessage = String(opts.mensagem);
          await saveConfig(env, cfg);
          return discordReply(
            cfg.maintenance
              ? `🔒 **TempoHub PAUSADO para atualizacao.**\nMensagem: ${cfg.maintenanceMessage}`
              : "✅ **TempoHub ONLINE novamente!**"
          );
        }

        if (cmd === "addwallpaper") {
          cfg.extraWallpapers.unshift({
            name: clip(opts.nome, 40),
            url: String(opts.url || "").trim(),
            desc: "Adicionado via Discord",
          });
          await saveConfig(env, cfg);
          return discordReply(`🖼️ Wallpaper **${clip(opts.nome, 40)}** adicionado para todos os usuarios!`);
        }

        if (cmd === "addmusica") {
          cfg.extraMusic.unshift({
            title: clip(opts.titulo, 50),
            source: String(opts.fonte || "").trim(),
            kind: String(opts.fonte || "").startsWith("http") ? "MP3 URL" : "Roblox",
          });
          await saveConfig(env, cfg);
          return discordReply(`🎵 Musica **${clip(opts.titulo, 50)}** adicionada ao Player!`);
        }

        if (cmd === "anuncio") {
          cfg.announcement = clip(opts.texto, 160);
          await saveConfig(env, cfg);
          return discordReply(`📢 Anuncio atualizado: **${cfg.announcement}**`);
        }

        if (cmd === "status") {
          return discordReply(
            `📊 **Status TempoHub**\n• Manutencao: **${cfg.maintenance ? "ATIVADA" : "DESATIVADA"}**\n• Wallpapers extras: **${cfg.extraWallpapers.length}**\n• Musicas extras: **${cfg.extraMusic.length}**\n• Anuncio: ${cfg.announcement}`
          );
        }

        return discordReply("Comando desconhecido.", true);
      }
      return jsonResp({ type: 1 });
    }

    // 3. GET / -> Healthcheck
    if (request.method !== "POST") {
      return new Response("TempoHub relay & bot online", { status: 200 });
    }

    // 4. POST / -> Logs do Hub para a Webhook do Discord
    const ip = request.headers.get("CF-Connecting-IP") || "unknown";
    if (limited(ip)) return new Response("rate limited", { status: 429 });

    let d;
    try {
      d = await request.json();
    } catch {
      return new Response("bad request", { status: 400 });
    }

    if (!d || d.token !== env.RELAY_TOKEN) {
      return new Response("forbidden", { status: 403 });
    }

    const isAlert = String(d.event || "").includes("ALERTA");
    const embed = {
      title: isAlert ? "🚨 ALERTA DE SEGURANCA / HWID" : "🛡️ TempoHub • Acesso Registrado",
      color: isAlert ? 15548997 : 5793266,
      fields: [
        { name: "Evento", value: clip(d.event, 100), inline: true },
        { name: "Usuario Hub / Plano", value: clip(`${d.hubUser} (${d.tier})`, 100), inline: true },
        { name: "Roblox", value: clip(`${d.roblox} (${d.robloxId})`, 100), inline: true },
        { name: "Jogo", value: clip(`${d.game}\nPlaceId: ${d.placeId}`, 200), inline: true },
        { name: "Executor", value: clip(d.executor, 60), inline: true },
        { name: "HWID", value: "`" + clip(d.hwid, 120) + "`", inline: false },
        { name: "JobId (Servidor)", value: "`" + clip(d.jobId, 80) + "`", inline: false },
      ],
      footer: { text: "Velych // TempoHub Monitor" },
      timestamp: new Date().toISOString(),
    };
    if (d.extra) embed.fields.push({ name: "Detalhes", value: clip(d.extra, 300), inline: false });

    const res = await fetch(env.DISCORD_WEBHOOK, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        username: "TempoHub Guard",
        allowed_mentions: { parse: [] },
        embeds: [embed],
      }),
    });

    return new Response(res.ok ? "ok" : "discord error", { status: res.ok ? 200 : 502 });
  },
};
