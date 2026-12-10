// TempoHub v3.4 Relay + Discord Bot + Chat + Cloud Backup + Enquetes (Cloudflare Worker + KV)
//
// Variaveis Secretas (Settings > Variables and Secrets):
//   DISCORD_WEBHOOK    = URL da webhook do canal de logs
//   RELAY_TOKEN        = token secreto do Auth.lua
//   DISCORD_PUBLIC_KEY = Public Key do seu Bot no Discord Developer Portal (para /discord)
//   OWNER_DISCORD_ID   = Seu User ID do Discord (so voce pode usar comandos ADM)
//
// Binding KV (Settings > Bindings > Add > KV Namespace):
//   Variable name: TEMPO_KV

const RATE_LIMIT = 30;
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

const CORS_HEADERS = {
  "Content-Type": "application/json",
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

const DEFAULT_CONFIG = {
  maintenance: false,
  maintenanceMessage: "TempoHub pausado para atualizacao. Voltamos em breve!",
  announcement: "TempoHub v3.4 • Chat Privado, Nuvem & Enquetes",
  minVersion: "3.0",
  updateMessage: "Nova versao disponivel! Recarregue o Loader.",
  banned: [],
  extraWallpapers: [],
  extraMusic: [],
  radio: { title: "", source: "", updatedAt: 0 },
  poll: null, // { id, question, op1, op2, votes1, votes2, voters: [] }
  changelog: [
    "v3.4 • Chat Privado TempoHub, Backup na Nuvem, Enquetes ao Vivo e Site Oficial",
    "v3.3 • Wallpapers corrigidos, Brasas/Estrelas, Aba Servidor, Macros, Radio Discord e UI SFX",
    "v3.2 • Busca Online Audius MP3, Mini-Player, Modo Streamer e Teclado Visual Piano"
  ],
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

async function getChat(env) {
  if (!env.TEMPO_KV) return [];
  const raw = await env.TEMPO_KV.get("hub_chat");
  if (!raw) return [];
  try {
    const arr = JSON.parse(raw);
    return Array.isArray(arr) ? arr : [];
  } catch {
    return [];
  }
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
  return new Response(JSON.stringify(obj), { status, headers: CORS_HEADERS });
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

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    // 1. GET /config -> Hub e Site Oficial leem status ao vivo (com onlineCount)
    if (request.method === "GET" && url.pathname === "/config") {
      const cfg = await getConfig(env);
      const online = await getOnlineList(env);
      return jsonResp({ ...cfg, onlineCount: online.length }, 200);
    }

    // 2. GET /chat -> Le ultimas 35 mensagens do Chat Privado
    if (request.method === "GET" && url.pathname === "/chat") {
      if (url.searchParams.get("token") !== env.RELAY_TOKEN) {
        return new Response("forbidden", { status: 403 });
      }
      const msgs = await getChat(env);
      return jsonResp({ messages: msgs }, 200);
    }

    // 3. POST /chat -> Envia mensagem no Chat Privado
    if (request.method === "POST" && url.pathname === "/chat") {
      const ip = request.headers.get("CF-Connecting-IP") || "unknown";
      if (limited(ip)) return new Response("rate limited", { status: 429 });
      let d;
      try { d = await request.json(); } catch { return new Response("bad", { status: 400 }); }
      if (!d || d.token !== env.RELAY_TOKEN) return new Response("forbidden", { status: 403 });
      const text = clip(d.text, 180).trim();
      if (!text) return jsonResp({ ok: false, error: "Mensagem vazia" }, 400);

      const msgs = await getChat(env);
      msgs.push({
        user: clip(d.user, 32),
        tier: clip(d.tier, 24),
        isOwner: Boolean(d.isOwner),
        game: clip(d.game, 32),
        text,
        ts: Date.now(),
      });
      const trimmed = msgs.slice(-35);
      if (env.TEMPO_KV) await env.TEMPO_KV.put("hub_chat", JSON.stringify(trimmed));
      return jsonResp({ ok: true, messages: trimmed }, 200);
    }

    // 4. GET /cloud & POST /cloud -> Backup de Config na Nuvem por Conta
    if (url.pathname === "/cloud") {
      if (request.method === "GET") {
        if (url.searchParams.get("token") !== env.RELAY_TOKEN) return new Response("forbidden", { status: 403 });
        const user = clip(url.searchParams.get("user"), 40).toLowerCase();
        if (!user || !env.TEMPO_KV) return jsonResp({ ok: false }, 404);
        const raw = await env.TEMPO_KV.get("cloud_cfg:" + user);
        if (!raw) return jsonResp({ ok: false, error: "Nenhum backup salvo na nuvem." }, 404);
        return jsonResp({ ok: true, data: JSON.parse(raw) }, 200);
      }
      if (request.method === "POST") {
        let d;
        try { d = await request.json(); } catch { return new Response("bad", { status: 400 }); }
        if (!d || d.token !== env.RELAY_TOKEN) return new Response("forbidden", { status: 403 });
        const user = clip(d.user, 40).toLowerCase();
        if (!user || !d.data || !env.TEMPO_KV) return jsonResp({ ok: false }, 400);
        const serialized = JSON.stringify(d.data);
        if (serialized.length > 24000) return jsonResp({ ok: false, error: "Config muito grande." }, 413);
        await env.TEMPO_KV.put("cloud_cfg:" + user, serialized);
        return jsonResp({ ok: true }, 200);
      }
    }

    // 5. POST /poll/vote -> Vota na enquete ativa
    if (request.method === "POST" && url.pathname === "/poll/vote") {
      let d;
      try { d = await request.json(); } catch { return new Response("bad", { status: 400 }); }
      if (!d || d.token !== env.RELAY_TOKEN) return new Response("forbidden", { status: 403 });
      const cfg = await getConfig(env);
      if (!cfg.poll) return jsonResp({ ok: false, error: "Nenhuma enquete ativa." }, 404);

      const voter = clip(d.voter, 80).toLowerCase();
      cfg.poll.voters = Array.isArray(cfg.poll.voters) ? cfg.poll.voters : [];
      if (cfg.poll.voters.includes(voter)) {
        return jsonResp({ ok: false, error: "Voce ja votou nesta enquete!", poll: cfg.poll }, 200);
      }
      if (d.choice === 1) cfg.poll.votes1 = (cfg.poll.votes1 || 0) + 1;
      else if (d.choice === 2) cfg.poll.votes2 = (cfg.poll.votes2 || 0) + 1;
      else return jsonResp({ ok: false, error: "Opcao invalida." }, 400);

      cfg.poll.voters.push(voter);
      await saveConfig(env, cfg);
      return jsonResp({ ok: true, poll: cfg.poll }, 200);
    }

    // 6. POST /heartbeat -> Atualiza lista de usuarios online (/online)
    if (request.method === "POST" && url.pathname === "/heartbeat") {
      let d;
      try { d = await request.json(); } catch { return new Response("bad request", { status: 400 }); }
      if (!d || d.token !== env.RELAY_TOKEN) return new Response("forbidden", { status: 403 });
      await recordHeartbeat(env, d);
      return jsonResp({ ok: true }, 200);
    }

    // 7. POST /discord -> Slash Commands direto do Discord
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
          return discordReply(`🖼️ Wallpaper **${clip(opts.nome, 40)}** adicionado!`);
        }

        if (cmd === "removerwallpaper") {
          const alvo = String(opts.nome || "").trim().toLowerCase();
          const before = cfg.extraWallpapers.length;
          cfg.extraWallpapers = cfg.extraWallpapers.filter((w) => String(w.name || "").toLowerCase() !== alvo);
          await saveConfig(env, cfg);
          return discordReply(cfg.extraWallpapers.length < before ? `🗑️ Wallpaper removido!` : `⚠️ Nao encontrado.`);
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
          cfg.extraMusic = cfg.extraMusic.filter((m) => String(m.title || "").toLowerCase() !== alvo);
          await saveConfig(env, cfg);
          return discordReply(cfg.extraMusic.length < before ? `🗑️ Musica removida!` : `⚠️ Nao encontrada.`);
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
          return discordReply(cfg.banned.length < before ? `✅ **${target}** desbanido.` : `⚠️ Nao estava na Blacklist.`);
        }

        if (cmd === "versao") {
          cfg.minVersion = clip(opts.minima, 16);
          if (opts.mensagem) cfg.updateMessage = clip(opts.mensagem, 160);
          await saveConfig(env, cfg);
          return discordReply(`🚀 Versao minima: **v${cfg.minVersion}**\nMensagem: ${cfg.updateMessage}`);
        }

        if (cmd === "radio") {
          const title = clip(opts.titulo, 60);
          const source = String(opts.fonte || "").trim();
          cfg.radio = { title, source, updatedAt: Date.now() };
          await saveConfig(env, cfg);
          return discordReply(`📻 **Radio TempoHub atualizada!** Tocando: **${title}**`);
        }

        if (cmd === "changelog") {
          const nota = clip(opts.nota, 180);
          cfg.changelog = Array.isArray(cfg.changelog) ? cfg.changelog : [];
          cfg.changelog.unshift(nota);
          cfg.changelog = cfg.changelog.slice(0, 10);
          await saveConfig(env, cfg);
          return discordReply(`📝 **Changelog atualizado:**\n• ${nota}`);
        }

        if (cmd === "enquete") {
          const q = clip(opts.pergunta, 120);
          if (q.toLowerCase() === "off" || q.toLowerCase() === "fechar") {
            cfg.poll = null;
            await saveConfig(env, cfg);
            return discordReply("📊 Enquete encerrada e removida do menu.");
          }
          cfg.poll = {
            id: String(Date.now()),
            question: q,
            op1: clip(opts.op1 || "Sim", 40),
            op2: clip(opts.op2 || "Nao", 40),
            votes1: 0,
            votes2: 0,
            voters: [],
          };
          await saveConfig(env, cfg);
          return discordReply(`📊 **Nova Enquete ao Vivo no Hub!**\n❓ ${cfg.poll.question}\n1️⃣ ${cfg.poll.op1}\n2️⃣ ${cfg.poll.op2}`);
        }

        if (cmd === "limparchat") {
          if (env.TEMPO_KV) await env.TEMPO_KV.put("hub_chat", "[]");
          return discordReply("🧹 Chat privado do TempoHub limpo!");
        }

        if (cmd === "online") {
          const list = await getOnlineList(env);
          if (list.length === 0) return discordReply("👥 **0 usuarios** ativos nos ultimos 5 minutos.");
          const lines = list.slice(0, 15).map((s, i) => {
            const mins = Math.max(0, Math.floor((Date.now() - s.ts) / 60000));
            return `${i + 1}. **${s.hubUser}** (${s.roblox}) • ${s.game} • \`${s.executor}\` (${mins}m)`;
          });
          return discordReply(`👥 **Online agora (${list.length}):**\n` + lines.join("\n"));
        }

        if (cmd === "status") {
          const online = await getOnlineList(env);
          const pollTxt = cfg.poll ? `${cfg.poll.question} (${cfg.poll.votes1} vs ${cfg.poll.votes2})` : "Nenhuma";
          return discordReply(
            `📊 **Status TempoHub v3.4**\n` +
            `• Manutencao: **${cfg.maintenance ? "ATIVADA" : "DESATIVADA"}**\n` +
            `• Versao minima: **v${cfg.minVersion || "3.0"}**\n` +
            `• Online (5m): **${online.length}**\n` +
            `• Radio: **${cfg.radio?.title || "Desligada"}**\n` +
            `• Enquete: **${pollTxt}**\n` +
            `• Banidos: **${(cfg.banned || []).length}**\n` +
            `• Anuncio: ${cfg.announcement}`
          );
        }

        return discordReply("Comando desconhecido.", true);
      }
      return jsonResp({ type: 1 });
    }

    // 8. GET / -> Healthcheck
    if (request.method !== "POST") {
      return new Response("TempoHub v3.4 relay, chat, cloud & bot online", { status: 200 });
    }

    // 9. POST / -> Logs do Hub para a Webhook do Discord
    const ip = request.headers.get("CF-Connecting-IP") || "unknown";
    if (limited(ip)) return new Response("rate limited", { status: 429 });

    let d;
    try { d = await request.json(); } catch { return new Response("bad request", { status: 400 }); }
    if (!d || d.token !== env.RELAY_TOKEN) return new Response("forbidden", { status: 403 });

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
      footer: { text: "Velych // TempoHub Monitor v3.4" },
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
