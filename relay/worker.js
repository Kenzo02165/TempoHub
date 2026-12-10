// TempoHub v3.2 Relay + Discord Bot Slash Commands (Cloudflare Worker + KV)
//
// Variaveis Secretas (Settings > Variables and Secrets):
//   DISCORD_WEBHOOK    = URL da webhook do canal de logs
//   RELAY_TOKEN        = token secreto do Auth.lua
//   DISCORD_PUBLIC_KEY = Public Key do seu Bot no Discord Developer Portal (para /discord)
//   OWNER_DISCORD_ID   = Seu User ID do Discord (so voce pode usar comandos ADM)
//
// Binding KV (Settings > Bindings > Add > KV Namespace):
//   Variable name: TEMPO_KV

const RATE_LIMIT = 20;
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
  announcement: "TempoHub v3.2 • Edicao Especial de Natal",
  minVersion: "3.0",
  updateMessage: "Nova versao disponivel! Recarregue o Loader.",
  banned: [], // [{ target: "user_ou_hwid", reason: "...", at: "..." }]
  extraWallpapers: [],
  extraMusic: [],
};

async function getConfig(env) {
  if (!env.TEMPO_KV) return { ...DEFAULT_CONFIG };
  const raw = await env.TEMPO_KV.get("hub_config");
  if (!raw) return { ...DEFAULT_CONFIG };
  try {
    return { ...DEFAULT_CONFIG, ...JSON.parse(raw) };
  } catch {
    return { ...DEFAULT_CONFIG };
  }
}

async function saveConfig(env, cfg) {
  if (!env.TEMPO_KV) return false;
  await env.TEMPO_KV.put("hub_config", JSON.stringify(cfg));
  return true;
}

async function getOnlineList(env) {
  if (!env.TEMPO_KV) return [];
  const raw = await env.TEMPO_KV.get("online_sessions");
  if (!raw) return [];
  try {
    const now = Date.now();
    const arr = JSON.parse(raw);
    return Array.isArray(arr) ? arr.filter((s) => now - (s.ts || 0) < 300_000) : [];
  } catch {
    return [];
  }
}

async function recordHeartbeat(env, d) {
  if (!env.TEMPO_KV) return;
  const list = await getOnlineList(env);
  const key = `${d.hubUser || "?"}|${d.hwid || "?"}`;
  const filtered = list.filter((s) => s.key !== key);
  filtered.unshift({
    key,
    hubUser: clip(d.hubUser, 40),
    roblox: clip(d.roblox, 40),
    game: clip(d.game, 50),
    executor: clip(d.executor, 30),
    version: clip(d.version, 16),
    ts: Date.now(),
  });
  await env.TEMPO_KV.put("online_sessions", JSON.stringify(filtered.slice(0, 80)));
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

    // 1. GET /config -> Hub le configuracao ao vivo
    if (request.method === "GET" && url.pathname === "/config") {
      const cfg = await getConfig(env);
      return jsonResp(cfg, 200);
    }

    // 2. POST /heartbeat -> Atualiza lista de usuarios online (/online)
    if (request.method === "POST" && url.pathname === "/heartbeat") {
      let d;
      try {
        d = await request.json();
      } catch {
        return new Response("bad request", { status: 400 });
      }
      if (!d || d.token !== env.RELAY_TOKEN) {
        return new Response("forbidden", { status: 403 });
      }
      await recordHeartbeat(env, d);
      return jsonResp({ ok: true }, 200);
    }

    // 3. POST /discord -> Slash Commands direto do Discord
    if (request.method === "POST" && url.pathname === "/discord") {
      const bodyText = await request.text();
      const valid = await verifyDiscordSig(request, bodyText, env.DISCORD_PUBLIC_KEY);
      if (!valid) return new Response("invalid signature", { status: 401 });

      const interaction = JSON.parse(bodyText);
      if (interaction.type === 1) return jsonResp({ type: 1 });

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

        if (cmd === "removerwallpaper") {
          const alvo = String(opts.nome || "").trim().toLowerCase();
          const before = cfg.extraWallpapers.length;
          cfg.extraWallpapers = cfg.extraWallpapers.filter(
            (w) => String(w.name || "").toLowerCase() !== alvo
          );
          await saveConfig(env, cfg);
          return discordReply(
            cfg.extraWallpapers.length < before
              ? `🗑️ Wallpaper **${clip(opts.nome, 40)}** removido!`
              : `⚠️ Wallpaper **${clip(opts.nome, 40)}** nao encontrado.`
          );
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

        if (cmd === "removermusica") {
          const alvo = String(opts.titulo || "").trim().toLowerCase();
          const before = cfg.extraMusic.length;
          cfg.extraMusic = cfg.extraMusic.filter(
            (m) => String(m.title || "").toLowerCase() !== alvo
          );
          await saveConfig(env, cfg);
          return discordReply(
            cfg.extraMusic.length < before
              ? `🗑️ Musica **${clip(opts.titulo, 50)}** removida!`
              : `⚠️ Musica **${clip(opts.titulo, 50)}** nao encontrada.`
          );
        }

        if (cmd === "anuncio") {
          cfg.announcement = clip(opts.texto, 160);
          await saveConfig(env, cfg);
          return discordReply(`📢 Anuncio atualizado: **${cfg.announcement}**`);
        }

        if (cmd === "banir") {
          const target = clip(opts.alvo, 100).trim().toLowerCase();
          const reason = clip(opts.motivo || "Violacao dos termos do TempoHub.", 140);
          cfg.banned = (cfg.banned || []).filter((b) => String(b.target || "").toLowerCase() !== target);
          cfg.banned.unshift({ target, reason, at: new Date().toISOString() });
          await saveConfig(env, cfg);
          return discordReply(`🚫 **${target}** adicionado a Blacklist!\nMotivo: ${reason}`);
        }

        if (cmd === "desbanir") {
          const target = clip(opts.alvo, 100).trim().toLowerCase();
          const before = (cfg.banned || []).length;
          cfg.banned = (cfg.banned || []).filter((b) => String(b.target || "").toLowerCase() !== target);
          await saveConfig(env, cfg);
          return discordReply(
            cfg.banned.length < before
              ? `✅ **${target}** removido da Blacklist.`
              : `⚠️ **${target}** nao estava na Blacklist.`
          );
        }

        if (cmd === "versao") {
          cfg.minVersion = clip(opts.minima, 16);
          if (opts.mensagem) cfg.updateMessage = clip(opts.mensagem, 160);
          await saveConfig(env, cfg);
          return discordReply(
            `🚀 Versao minima definida para **v${cfg.minVersion}**.\nMensagem: ${cfg.updateMessage}`
          );
        }

        if (cmd === "online") {
          const list = await getOnlineList(env);
          if (list.length === 0) {
            return discordReply("👥 **0 usuarios** ativos nos ultimos 5 minutos.");
          }
          const lines = list.slice(0, 15).map((s, i) => {
            const mins = Math.max(0, Math.floor((Date.now() - s.ts) / 60000));
            return `${i + 1}. **${s.hubUser}** (${s.roblox}) • ${s.game} • \`${s.executor}\` (${mins}m)`;
          });
          return discordReply(
            `👥 **Online agora (${list.length}):**\n` + lines.join("\n")
          );
        }

        if (cmd === "status") {
          const online = await getOnlineList(env);
          return discordReply(
            `📊 **Status TempoHub v3.2**\n` +
            `• Manutencao: **${cfg.maintenance ? "ATIVADA" : "DESATIVADA"}**\n` +
            `• Versao minima: **v${cfg.minVersion || "3.0"}**\n` +
            `• Online (5m): **${online.length}**\n` +
            `• Banidos (Blacklist): **${(cfg.banned || []).length}**\n` +
            `• Wallpapers extras: **${cfg.extraWallpapers.length}**\n` +
            `• Musicas extras: **${cfg.extraMusic.length}**\n` +
            `• Anuncio: ${cfg.announcement}`
          );
        }

        return discordReply("Comando desconhecido.", true);
      }
      return jsonResp({ type: 1 });
    }

    // 4. GET / -> Healthcheck
    if (request.method !== "POST") {
      return new Response("TempoHub v3.2 relay & bot online", { status: 200 });
    }

    // 5. POST / -> Logs do Hub para a Webhook do Discord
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
      footer: { text: "Velych // TempoHub Monitor v3.2" },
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
