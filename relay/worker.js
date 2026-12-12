// TempoHub v3.5 — Relay seguro (Cloudflare Worker + KeyAuth + D1 + KV)
//
// O QUE MUDOU NA SEGURANCA (v3.5):
//   - O login do KeyAuth agora passa pelo Worker. Ele confere usuario/senha no KeyAuth
//     e devolve um token assinado (HMAC). Chat, Nuvem, Enquete, Ranking e Logs so
//     aceitam esse token. Nenhum segredo fica mais no codigo publico do GitHub.
//   - Quem e Dono e decidido AQUI (variavel OWNER_USERS ou assinatura "Owner" no KeyAuth),
//     depois que o KeyAuth confirmou a senha. Registrar o nome "velych" nao da mais Dono.
//   - Dados que mudam toda hora (online, chat, nuvem, votos, ranking) foram para o D1
//     (100.000 gravacoes/dia gratis). O KV fica so com a configuracao.
//   - /config publico nao mostra mais HWIDs da blacklist nem quem votou.
//
// SECRETS (Settings > Variables and Secrets):
//   HUB_SECRET         = texto aleatorio longo (assina os tokens)            [OBRIGATORIO]
//   DISCORD_WEBHOOK    = webhook do canal de logs                             [OBRIGATORIO]
//   DISCORD_PUBLIC_KEY = Public Key do bot (Developer Portal)                 [OBRIGATORIO p/ bot]
//   OWNER_DISCORD_ID   = seu User ID do Discord                               [OBRIGATORIO p/ bot]
//   ADMIN_PASSWORD     = senha do Painel Admin do site                        [OBRIGATORIO p/ painel]
//   OWNER_USERS        = usuarios KeyAuth que sao Dono, separados por virgula (ex: velych)
//
// BINDINGS (Settings > Bindings):
//   KV Namespace -> nome da variavel: TEMPO_KV
//   D1 Database  -> nome da variavel: DB

const KEYAUTH = { name: "velych", ownerid: "WcuWDkywtH", version: "1.0", versions: ["1.2", "1.3", "1.1"] };
const TOKEN_TTL_MS = 12 * 60 * 60 * 1000;
const ONLINE_WINDOW_MS = 5 * 60 * 1000;

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

const DEFAULT_CONFIG = {
  maintenance: false,
  maintenanceMessage: "TempoHub pausado para atualizacao. Voltamos em breve!",
  announcement: "TempoHub v2.1 • Botao Flutuante, Modo AFK, Radar 2D & Push Urgente",
  minVersion: "2.0",
  updateMessage: "Nova versao disponivel! Execute o Loader novamente.",
  banned: [],
  muted: [],
  extraWallpapers: [],
  extraMusic: [],
  radio: { title: "", source: "", updatedAt: 0 },
  urgentAlert: { id: 0, title: "", message: "", ts: 0 },
  poll: null,
  changelog: [
    "v2.1 • Botao Flutuante com Logo, Modo AFK Render 3D Off, Desbloqueador de FPS, Radar de Amigos e Push Urgente",
    "v2.0 • Redesign Ultra-Animado, Radar 2D, Puxador de Itens por ID, Chapeu Chines 3D, Freecam e /painel Discord"
  ],
};

// ---------------------------------------------------------------- utilidades
const clip = (v, n = 200) => String(v ?? "").replace(/[`@]/g, "'").slice(0, n);
const enc = (s) => new TextEncoder().encode(s);

function json(obj, status = 200) {
  return new Response(JSON.stringify(obj), { status, headers: { "Content-Type": "application/json", ...CORS } });
}

const buckets = new Map();
function limited(key, max, windowMs = 60_000) {
  const now = Date.now();
  const arr = (buckets.get(key) || []).filter((t) => now - t < windowMs);
  arr.push(now);
  buckets.set(key, arr);
  if (buckets.size > 8000) buckets.clear();
  return arr.length > max;
}

function safeEqual(a, b) {
  a = String(a || "");
  b = String(b || "");
  let diff = a.length ^ b.length;
  for (let i = 0; i < Math.max(a.length, b.length); i++) {
    diff |= (a.charCodeAt(i) || 0) ^ (b.charCodeAt(i) || 0);
  }
  return diff === 0;
}

function b64uFromBytes(bytes) {
  let s = "";
  const arr = new Uint8Array(bytes);
  for (let i = 0; i < arr.length; i++) s += String.fromCharCode(arr[i]);
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
function bytesFromB64u(str) {
  let s = String(str).replace(/-/g, "+").replace(/_/g, "/");
  while (s.length % 4) s += "=";
  const bin = atob(s);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

async function hmacKey(secret) {
  return crypto.subtle.importKey("raw", enc(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign", "verify"]);
}

async function signToken(env, payload) {
  const body = b64uFromBytes(enc(JSON.stringify(payload)));
  const sig = await crypto.subtle.sign("HMAC", await hmacKey(env.HUB_SECRET), enc(body));
  return body + "." + b64uFromBytes(sig);
}

async function verifyToken(env, token) {
  if (!env.HUB_SECRET || typeof token !== "string" || !token.includes(".")) return null;
  const [body, sig] = token.split(".");
  try {
    const ok = await crypto.subtle.verify("HMAC", await hmacKey(env.HUB_SECRET), bytesFromB64u(sig), enc(body));
    if (!ok) return null;
    const payload = JSON.parse(new TextDecoder().decode(bytesFromB64u(body)));
    if (!payload || typeof payload.e !== "number" || payload.e < Date.now()) return null;
    return payload;
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------- config (KV)
async function getConfig(env) {
  if (!env.TEMPO_KV) return structuredClone(DEFAULT_CONFIG);
  const raw = await env.TEMPO_KV.get("hub_config");
  if (!raw) return structuredClone(DEFAULT_CONFIG);
  try {
    return { ...structuredClone(DEFAULT_CONFIG), ...JSON.parse(raw) };
  } catch {
    return structuredClone(DEFAULT_CONFIG);
  }
}
async function saveConfig(env, cfg) {
  if (env.TEMPO_KV) await env.TEMPO_KV.put("hub_config", JSON.stringify(cfg));
}

function matchesList(list, candidates) {
  const cands = candidates.filter(Boolean).map((c) => String(c).toLowerCase());
  for (const entry of list || []) {
    const t = String(entry?.target || "").toLowerCase();
    if (t && cands.includes(t)) return entry;
  }
  return null;
}

// ---------------------------------------------------------------- D1
let schemaReady = false;
async function db(env) {
  if (!env.DB) throw new Error("D1 nao configurado (binding DB).");
  if (!schemaReady) {
    await env.DB.batch([
      env.DB.prepare("CREATE TABLE IF NOT EXISTS sessions (key TEXT PRIMARY KEY, hub_user TEXT, roblox TEXT, game TEXT, executor TEXT, version TEXT, ts INTEGER)"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS chat (id INTEGER PRIMARY KEY AUTOINCREMENT, user TEXT, is_owner INTEGER, is_vip INTEGER, game TEXT, text TEXT, ts INTEGER)"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS cloud (user TEXT PRIMARY KEY, data TEXT, ts INTEGER)"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS votes (poll_id TEXT, user TEXT, choice INTEGER, PRIMARY KEY (poll_id, user))"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS stats (user TEXT PRIMARY KEY, minutes REAL DEFAULT 0, songs INTEGER DEFAULT 0, votes INTEGER DEFAULT 0, msgs INTEGER DEFAULT 0, last_ts INTEGER DEFAULT 0)"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS status_hist (bucket INTEGER PRIMARY KEY, online INTEGER)"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS community_items (id INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT, title TEXT, author TEXT, desc TEXT, payload TEXT, likes INTEGER DEFAULT 0, ts INTEGER)"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS community_likes (item_id INTEGER, user TEXT, PRIMARY KEY (item_id, user))"),
      env.DB.prepare("CREATE TABLE IF NOT EXISTS referrals (ref_user TEXT, visitor_hash TEXT, ts INTEGER, PRIMARY KEY (ref_user, visitor_hash))"),
    ]);
    schemaReady = true;
  }
  return env.DB;
}

const STAT_COLS = new Set(["minutes", "songs", "votes", "msgs"]);
async function bumpStat(env, user, col, amount) {
  if (!STAT_COLS.has(col)) return;
  const d = await db(env);
  await d
    .prepare(`INSERT INTO stats (user, ${col}, last_ts) VALUES (?, ?, ?) ON CONFLICT(user) DO UPDATE SET ${col} = ${col} + excluded.${col}, last_ts = excluded.last_ts`)
    .bind(user, amount, Date.now())
    .run();
}

async function onlineCount(env) {
  try {
    const d = await db(env);
    const r = await d.prepare("SELECT COUNT(*) AS c FROM sessions WHERE ts > ?").bind(Date.now() - ONLINE_WINDOW_MS).first();
    return Number(r?.c || 0);
  } catch {
    return 0;
  }
}

async function onlineList(env, limit = 15) {
  const d = await db(env);
  const r = await d
    .prepare("SELECT hub_user, roblox, game, executor, version, ts FROM sessions WHERE ts > ? ORDER BY ts DESC LIMIT ?")
    .bind(Date.now() - ONLINE_WINDOW_MS, limit)
    .all();
  return r.results || [];
}

async function pollWithCounts(env, poll) {
  if (!poll) return null;
  let v1 = 0, v2 = 0;
  try {
    const d = await db(env);
    const r = await d.prepare("SELECT choice, COUNT(*) AS c FROM votes WHERE poll_id = ? GROUP BY choice").bind(String(poll.id)).all();
    for (const row of r.results || []) {
      if (row.choice === 1) v1 = Number(row.c);
      if (row.choice === 2) v2 = Number(row.c);
    }
  } catch {}
  return { id: poll.id, question: poll.question, op1: poll.op1, op2: poll.op2, votes1: v1, votes2: v2 };
}

async function chatList(env, limit = 35) {
  const d = await db(env);
  const r = await d.prepare("SELECT user, is_owner, is_vip, game, text, ts FROM chat ORDER BY id DESC LIMIT ?").bind(limit).all();
  return (r.results || []).reverse().map((m) => ({
    user: m.user, isOwner: m.is_owner === 1, isVip: m.is_vip === 1, game: m.game, text: m.text, ts: m.ts,
  }));
}

// ---------------------------------------------------------------- Discord log
async function sendLog(env, title, isAlert, fields) {
  if (!env.DISCORD_WEBHOOK) return;
  try {
    await fetch(env.DISCORD_WEBHOOK, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        username: "TempoHub Guard",
        allowed_mentions: { parse: [] },
        embeds: [{
          title,
          color: isAlert ? 15548997 : 5793266,
          fields: fields.filter((f) => f.value).map((f) => ({ name: f.name, value: clip(f.value, 300), inline: f.inline !== false })),
          footer: { text: "Velych // TempoHub Monitor v3.5" },
          timestamp: new Date().toISOString(),
        }],
      }),
    });
  } catch {}
}

function clientFields(d) {
  return [
    { name: "Roblox", value: `${clip(d.roblox, 40)} (${clip(d.robloxId, 20)})` },
    { name: "Jogo", value: `${clip(d.game, 60)}\nPlaceId: ${clip(d.placeId, 20)}` },
    { name: "Executor", value: clip(d.executor, 40) },
    { name: "HWID", value: "`" + clip(d.hwid, 100) + "`", inline: false },
    { name: "JobId", value: "`" + clip(d.jobId, 80) + "`", inline: false },
  ];
}

// ---------------------------------------------------------------- KeyAuth
async function kaCall(ver, params) {
  try {
    const r = await fetch(`https://keyauth.win/api/${ver}/`, {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded", "User-Agent": "TempoHub-Relay/3.5" },
      body: new URLSearchParams({ ...params, name: KEYAUTH.name, ownerid: KEYAUTH.ownerid }).toString(),
    });
    const txt = (await r.text()).trim();
    return txt.startsWith("{") ? JSON.parse(txt) : null;
  } catch {
    return null;
  }
}

async function kaInit() {
  for (const ver of KEYAUTH.versions) {
    const data = await kaCall(ver, { type: "init", ver: KEYAUTH.version });
    if (data && data.success && data.sessionid) return { ver, sessionid: data.sessionid };
    if (data && data.success === false) return { error: String(data.message || "Falha no KeyAuth.") };
  }
  return { error: "KeyAuth indisponivel no momento." };
}

function isPremiumName(s) {
  return /(vip|premium|natal|owner|admin|dono|lifetime|pro\b)/i.test(String(s || ""));
}

function buildAccount(env, info, fallbackUser) {
  const subs = Array.isArray(info?.subscriptions) ? info.subscriptions : [];
  const first = subs[0] || {};
  const uname = String(info?.username || fallbackUser || "");
  const subName = String(first.subscription || "default");
  const owners = String(env.OWNER_USERS || "").split(",").map((s) => s.trim().toLowerCase()).filter(Boolean);
  const isOwner = owners.includes(uname.toLowerCase()) || /owner/i.test(subName);
  let exp = Number(first.expiry) || 0;
  if (exp > 4102444800) exp = 0;
  return {
    username: uname,
    tier: isOwner ? "Dono (Owner)" : subName,
    isOwner,
    isPremium: isOwner || isPremiumName(subName),
    expiresAt: exp,
    createdAt: Number(info?.createdate) || 0,
  };
}

function versionOlder(have, min) {
  const a = String(have || "0").split(".").map(Number);
  const b = String(min || "0").split(".").map(Number);
  for (let i = 0; i < Math.max(a.length, b.length); i++) {
    const x = a[i] || 0, y = b[i] || 0;
    if (x !== y) return x < y;
  }
  return false;
}

async function handleAuth(request, env, ctx, mode) {
  const ip = request.headers.get("CF-Connecting-IP") || "?";
  if (limited("auth:" + ip, 8)) return json({ ok: false, error: "Muitas tentativas. Aguarde 1 minuto." }, 429);
  if (!env.HUB_SECRET) return json({ ok: false, error: "Servidor sem HUB_SECRET configurado." }, 500);

  let d;
  try { d = await request.json(); } catch { return json({ ok: false, error: "Requisicao invalida." }, 400); }

  const username = clip(d.username, 40).trim();
  const password = String(d.password || "").slice(0, 128);
  const hwid = clip(d.hwid, 120);
  const key = clip(d.key, 120).trim();
  if (username.length < 3 || password.length < 4) return json({ ok: false, error: "Usuario ou senha muito curtos." }, 400);
  if (mode === "register" && !key) return json({ ok: false, error: "Informe sua Key." }, 400);

  const cfg = await getConfig(env);
  const preBan = matchesList(cfg.banned, [username, hwid, d.roblox]);
  if (preBan) {
    ctx.waitUntil(sendLog(env, "🚫 Acesso bloqueado (Blacklist)", true, [{ name: "Usuario", value: username }, ...clientFields({ ...d, hwid })]));
    return json({ ok: false, error: "Bloqueado: " + (preBan.reason || "acesso revogado.") }, 403);
  }

  const init = await kaInit();
  if (init.error) return json({ ok: false, error: init.error }, 502);

  const params = mode === "register"
    ? { type: "register", username, pass: password, key, hwid, sessionid: init.sessionid }
    : { type: "login", username, pass: password, hwid, sessionid: init.sessionid };
  const data = await kaCall(init.ver, params);
  if (!data) return json({ ok: false, error: "KeyAuth nao respondeu." }, 502);

  if (!data.success || typeof data.info !== "object") {
    const msg = String(data.message || "Usuario ou senha invalidos.");
    if (/hwid/i.test(msg)) {
      ctx.waitUntil(sendLog(env, "🚨 ALERTA: HWID diferente", true, [{ name: "Usuario", value: username }, { name: "KeyAuth", value: msg }, ...clientFields({ ...d, hwid })]));
    }
    return json({ ok: false, error: msg }, 401);
  }

  const acc = buildAccount(env, data.info, username);
  const postBan = matchesList(cfg.banned, [acc.username]);
  if (postBan && !acc.isOwner) return json({ ok: false, error: "Bloqueado: " + (postBan.reason || "acesso revogado.") }, 403);
  if (cfg.maintenance && !acc.isOwner) return json({ ok: false, error: cfg.maintenanceMessage }, 503);
  if (!acc.isOwner && cfg.minVersion && versionOlder(d.version, cfg.minVersion)) {
    return json({ ok: false, error: cfg.updateMessage || `Atualize para v${cfg.minVersion}.` }, 426);
  }

  const token = await signToken(env, {
    u: acc.username, o: acc.isOwner, p: acc.isPremium, t: acc.tier, h: hwid, s: init.sessionid, v: init.ver, e: Date.now() + TOKEN_TTL_MS,
  });

  ctx.waitUntil(sendLog(env, mode === "register" ? "🆕 Registro concluido" : "🛡️ Login efetuado", false, [
    { name: "Usuario / Plano", value: `${acc.username} (${acc.tier})` },
    { name: "Versao", value: clip(d.version, 12) },
    ...clientFields({ ...d, hwid }),
  ]));

  return json({ ok: true, token, account: acc });
}

async function requireUser(env, token) {
  const p = await verifyToken(env, token);
  if (!p) return null;
  return { user: p.u, isOwner: !!p.o, isPremium: !!p.p, tier: p.t, hwid: p.h, sessionid: p.s, ver: p.v, raw: p };
}

// ---------------------------------------------------------------- chat moderation
const BAD_WORDS = ["porra", "caralho", "puta", "puto", "merda", "viado", "fdp", "vsf", "pqp", "buceta", "arrombado", "desgraca", "foda", "fodase", "corno", "otario", "fuck", "shit", "bitch", "nigga", "nigger", "retard"];
const BAD_RE = new RegExp(`\\b(${BAD_WORDS.join("|")})\\b`, "gi");
const LINK_RE = /(https?:\/\/|www\.|discord\.gg|\b[a-z0-9-]+\.(com|net|gg|xyz|io|me|br)\b)/i;

function moderate(text) {
  let t = String(text || "").replace(/\s+/g, " ").trim().slice(0, 180);
  if (!t) return { error: "Mensagem vazia." };
  if (LINK_RE.test(t)) return { error: "Links nao sao permitidos no chat." };
  const normalized = t.normalize("NFD").replace(/[\u0300-\u036f]/g, "");
  if (BAD_RE.test(normalized)) {
    BAD_RE.lastIndex = 0;
    t = normalized.replace(BAD_RE, (w) => "*".repeat(w.length));
  }
  BAD_RE.lastIndex = 0;
  if (/(.)\1{9,}/.test(t)) return { error: "Mensagem parece spam." };
  return { text: t };
}

// ---------------------------------------------------------------- acoes de admin (Discord + Painel Web)
async function applyAction(env, cmd, opts) {
  const cfg = await getConfig(env);
  const save = () => saveConfig(env, cfg);

  switch (cmd) {
    case "manutencao":
      cfg.maintenance = opts.ativo === true || opts.ativo === "true";
      if (opts.mensagem) cfg.maintenanceMessage = clip(opts.mensagem, 160);
      await save();
      return cfg.maintenance ? `🔒 TempoHub PAUSADO. Mensagem: ${cfg.maintenanceMessage}` : "✅ TempoHub ONLINE novamente!";
    case "anuncio":
      cfg.announcement = clip(opts.texto, 160);
      await save();
      return `📢 Anuncio atualizado: ${cfg.announcement}`;
    case "urgente":
      cfg.urgentAlert = {
        id: Date.now(),
        title: clip(opts.titulo || "ALERTA URGENTE", 50),
        message: clip(opts.mensagem, 180),
        ts: Date.now(),
      };
      await save();
      return `🚨 Push Urgente enviado para todos: ${cfg.urgentAlert.title} — ${cfg.urgentAlert.message}`;
    case "addwallpaper":
      cfg.extraWallpapers.unshift({ name: clip(opts.nome, 40), url: String(opts.url || "").trim().slice(0, 300), desc: "Adicionado pelo Dono" });
      cfg.extraWallpapers = cfg.extraWallpapers.slice(0, 20);
      await save();
      return `🖼️ Wallpaper ${clip(opts.nome, 40)} adicionado!`;
    case "removerwallpaper": {
      const before = cfg.extraWallpapers.length;
      cfg.extraWallpapers = cfg.extraWallpapers.filter((w) => String(w.name).toLowerCase() !== String(opts.nome || "").toLowerCase());
      await save();
      return cfg.extraWallpapers.length < before ? "🗑️ Wallpaper removido." : "⚠️ Wallpaper nao encontrado.";
    }
    case "addmusica":
      cfg.extraMusic.unshift({
        title: clip(opts.titulo, 50),
        source: String(opts.fonte || "").trim().slice(0, 300),
        kind: String(opts.fonte || "").startsWith("http") ? "MP3 URL" : "Roblox",
      });
      cfg.extraMusic = cfg.extraMusic.slice(0, 40);
      await save();
      return `🎵 Musica ${clip(opts.titulo, 50)} adicionada!`;
    case "removermusica": {
      const before = cfg.extraMusic.length;
      cfg.extraMusic = cfg.extraMusic.filter((m) => String(m.title).toLowerCase() !== String(opts.titulo || "").toLowerCase());
      await save();
      return cfg.extraMusic.length < before ? "🗑️ Musica removida." : "⚠️ Musica nao encontrada.";
    }
    case "banir":
    case "mutar": {
      const listName = cmd === "banir" ? "banned" : "muted";
      const target = clip(opts.alvo, 100).trim().toLowerCase();
      if (!target) return "⚠️ Informe o alvo.";
      cfg[listName] = (cfg[listName] || []).filter((b) => String(b.target).toLowerCase() !== target);
      cfg[listName].unshift({ target, reason: clip(opts.motivo || (cmd === "banir" ? "Violacao das regras." : "Comportamento no chat."), 140), at: new Date().toISOString() });
      await save();
      return cmd === "banir" ? `🚫 ${target} banido.` : `🔇 ${target} silenciado no chat.`;
    }
    case "desbanir":
    case "desmutar": {
      const listName = cmd === "desbanir" ? "banned" : "muted";
      const target = clip(opts.alvo, 100).trim().toLowerCase();
      const before = (cfg[listName] || []).length;
      cfg[listName] = (cfg[listName] || []).filter((b) => String(b.target).toLowerCase() !== target);
      await save();
      return cfg[listName].length < before ? `✅ ${target} liberado.` : `⚠️ ${target} nao estava na lista.`;
    }
    case "versao":
      cfg.minVersion = clip(opts.minima, 16);
      if (opts.mensagem) cfg.updateMessage = clip(opts.mensagem, 160);
      await save();
      return `🚀 Versao minima: v${cfg.minVersion}`;
    case "radio":
      cfg.radio = { title: clip(opts.titulo, 60), source: String(opts.fonte || "").trim().slice(0, 300), updatedAt: Date.now() };
      await save();
      return `📻 Radio tocando: ${cfg.radio.title}`;
    case "changelog":
      cfg.changelog = [clip(opts.nota, 180), ...(cfg.changelog || [])].slice(0, 12);
      await save();
      return `📝 Changelog: ${cfg.changelog[0]}`;
    case "enquete": {
      const q = clip(opts.pergunta, 120).trim();
      if (!q || /^(off|fechar)$/i.test(q)) {
        cfg.poll = null;
        await save();
        return "📊 Enquete encerrada.";
      }
      cfg.poll = { id: String(Date.now()), question: q, op1: clip(opts.op1 || "Sim", 40), op2: clip(opts.op2 || "Nao", 40) };
      await save();
      return `📊 Enquete aberta: ${q} (1: ${cfg.poll.op1} | 2: ${cfg.poll.op2})`;
    }
    case "limparchat": {
      const d = await db(env);
      await d.prepare("DELETE FROM chat").run();
      return "🧹 Chat limpo.";
    }
    case "online": {
      const list = await onlineList(env, 15);
      if (!list.length) return "👥 0 usuarios online nos ultimos 5 minutos.";
      return `👥 Online agora (${list.length}):\n` + list.map((s, i) => {
        const mins = Math.max(0, Math.floor((Date.now() - s.ts) / 60000));
        return `${i + 1}. **${s.hub_user}** (${s.roblox}) • ${s.game} • ${s.executor} (${mins}m)`;
      }).join("\n");
    }
    case "status": {
      const online = await onlineCount(env);
      const poll = await pollWithCounts(env, cfg.poll);
      return [
        "📊 **Status TempoHub v3.5**",
        `• Manutencao: **${cfg.maintenance ? "ATIVADA" : "DESATIVADA"}**`,
        `• Versao minima: **v${cfg.minVersion}**`,
        `• Online (5m): **${online}**`,
        `• Radio: **${cfg.radio?.title || "Desligada"}**`,
        `• Enquete: **${poll ? `${poll.question} (${poll.votes1} x ${poll.votes2})` : "Nenhuma"}**`,
        `• Banidos: **${(cfg.banned || []).length}** • Silenciados: **${(cfg.muted || []).length}**`,
        `• Anuncio: ${cfg.announcement}`,
      ].join("\n");
    }
    default:
      return null;
  }
}

// ---------------------------------------------------------------- Discord interactions
function hexToBytes(hex) {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(hex.slice(i * 2, i * 2 + 2), 16);
  return out;
}
async function verifyDiscord(request, bodyText, publicKeyHex) {
  const sig = request.headers.get("X-Signature-Ed25519");
  const ts = request.headers.get("X-Signature-Timestamp");
  if (!publicKeyHex || !sig || !ts) return false;
  try {
    const key = await crypto.subtle.importKey("raw", hexToBytes(publicKeyHex), { name: "Ed25519" }, false, ["verify"]);
    return await crypto.subtle.verify("Ed25519", key, hexToBytes(sig), enc(ts + bodyText));
  } catch {
    return false;
  }
}
function discordReply(content, ephemeral = false) {
  return json({ type: 4, data: { content: String(content).slice(0, 1900), flags: ephemeral ? 64 : 0, allowed_mentions: { parse: [] } } });
}

const V2_FLAG = 32768; // IS_COMPONENTS_V2 (1 << 15)

async function buildPanelV2(env, notice = "") {
  const cfg = await getConfig(env);
  const online = await onlineCount(env);
  const poll = await pollWithCounts(env, cfg.poll);
  const statusLine = cfg.maintenance ? "🔒 **PAUSADO (Manutencao)**" : "🟢 **ONLINE (Operacional)**";
  const pollLine = poll ? `${poll.question} (**${poll.votes1}** x **${poll.votes2}**)` : "Nenhuma ativa";

  const bodyLines = [
    `## 🛡️ Painel de Controle • TempoHub v2.1`,
    `• Status: ${statusLine}  |  👥 Online (5m): **${online}**`,
    `• Versao minima: **v${cfg.minVersion}**  |  📻 Radio: **${cfg.radio?.title || "Desligada"}**`,
    `• 📊 Enquete: ${pollLine}`,
    `• 🚫 Banidos: **${(cfg.banned || []).length}**  |  🔇 Silenciados: **${(cfg.muted || []).length}**  |  🖼️ WPs: **${(cfg.extraWallpapers || []).length}**  |  🎵 Musicas: **${(cfg.extraMusic || []).length}**`,
    `• 📢 Anuncio: *${cfg.announcement}*`,
  ];
  if (notice) bodyLines.push(`\n> **Ultimo comando:** ${notice}`);

  return {
    flags: V2_FLAG,
    components: [
      {
        type: 17, // Container (Components v2)
        accent_color: cfg.maintenance ? 0xf6ca5c : 0xeb4c56,
        components: [
          { type: 10, content: bodyLines.join("\n") }, // TextDisplay
          { type: 14, divider: true, spacing: 1 },      // Separator
          {
            type: 1, // ActionRow 1: Sistema
            components: [
              { type: 2, style: cfg.maintenance ? 3 : 4, custom_id: "btn_toggle_maint", label: cfg.maintenance ? "Liberar Hub" : "Pausar Hub" },
              { type: 2, style: 4, custom_id: "btn_modal_urgente", label: "Push Urgente" },
              { type: 2, style: 1, custom_id: "btn_modal_anuncio", label: "Anuncio" },
              { type: 2, style: 1, custom_id: "btn_modal_radio", label: "Radio" },
              { type: 2, style: 2, custom_id: "btn_refresh", label: "Atualizar" },
            ],
          },
          {
            type: 1, // ActionRow 2: Conteudo & Online
            components: [
              { type: 2, style: 2, custom_id: "btn_modal_wallpaper", label: "+Wallpaper" },
              { type: 2, style: 2, custom_id: "btn_modal_musica", label: "+Musica" },
              { type: 2, style: 2, custom_id: "btn_modal_changelog", label: "Changelog" },
              { type: 2, style: 2, custom_id: "btn_modal_versao", label: "Versao" },
              { type: 2, style: 3, custom_id: "btn_online", label: "Ver Online" },
            ],
          },
          {
            type: 1, // ActionRow 3: Moderacao
            components: [
              { type: 2, style: 4, custom_id: "btn_modal_ban", label: "Banir" },
              { type: 2, style: 2, custom_id: "btn_modal_unban", label: "Desbanir" },
              { type: 2, style: 4, custom_id: "btn_modal_mute", label: "Mutar Chat" },
              { type: 2, style: 2, custom_id: "btn_modal_unmute", label: "Desmutar" },
              { type: 2, style: 2, custom_id: "btn_clear_chat", label: "Limpar Chat" },
            ],
          },
        ],
      },
    ],
  };
}

function modalField(id, label, placeholder, required = true, style = 1) {
  return {
    type: 1,
    components: [{ type: 4, custom_id: id, label, style, placeholder, required }],
  };
}

function buildModal(id) {
  const defs = {
    btn_modal_anuncio: { title: "Atualizar Anuncio", cid: "mod_anuncio", fields: [modalField("texto", "Texto do anuncio", "Ex: TempoHub v2.1 atualizado!")] },
    btn_modal_urgente: { title: "Enviar Alerta Push Urgente", cid: "mod_urgente", fields: [modalField("titulo", "Titulo do Alerta", "Ex: SORTEIO DE KEY!"), modalField("mensagem", "Mensagem Push", "Entre no Discord agora!", true, 2)] },
    btn_modal_radio: { title: "Radio TempoHub", cid: "mod_radio", fields: [modalField("titulo", "Nome da musica", "Ex: Lo-Fi Natal"), modalField("fonte", "Roblox Audio ID ou link .mp3", "Ex: 1848354536")] },
    btn_modal_enquete: { title: "Enquete ao Vivo (digite 'off' p/ fechar)", cid: "mod_enquete", fields: [modalField("pergunta", "Pergunta (ou 'off' para fechar)", "Qual proximo jogo adicionar?"), modalField("op1", "Opcao 1", "Sim", false), modalField("op2", "Opcao 2", "Nao", false)] },
    btn_modal_wallpaper: { title: "Adicionar Wallpaper", cid: "mod_wallpaper", fields: [modalField("nome", "Nome do wallpaper", "Ex: Anime Neon"), modalField("url", "Link direto (.jpg/.png) ou rbxassetid://", "https://...")] },
    btn_modal_musica: { title: "Adicionar Musica", cid: "mod_musica", fields: [modalField("titulo", "Nome da musica", "Ex: Phonk Drift"), modalField("fonte", "Roblox Audio ID ou link .mp3", "Ex: 1846458016")] },
    btn_modal_changelog: { title: "Publicar Changelog", cid: "mod_changelog", fields: [modalField("nota", "Nota da atualizacao", "v3.5 • Novo painel com botoes!", true, 2)] },
    btn_modal_versao: { title: "Versao Minima Obrigatoria", cid: "mod_versao", fields: [modalField("minima", "Versao minima", "Ex: 3.5"), modalField("mensagem", "Mensagem de aviso", "Atualize executando o Loader!", false)] },
    btn_modal_ban: { title: "Banir Usuario / HWID", cid: "mod_ban", fields: [modalField("alvo", "Usuario KeyAuth ou HWID", "nick_ou_hwid"), modalField("motivo", "Motivo", "Violacao das regras", false)] },
    btn_modal_unban: { title: "Desbanir Usuario / HWID", cid: "mod_unban", fields: [modalField("alvo", "Usuario KeyAuth ou HWID", "nick_ou_hwid")] },
    btn_modal_mute: { title: "Silenciar no Chat", cid: "mod_mute", fields: [modalField("alvo", "Usuario KeyAuth ou HWID", "nick_ou_hwid"), modalField("motivo", "Motivo", "Spam no chat", false)] },
    btn_modal_unmute: { title: "Desmutar no Chat", cid: "mod_unmute", fields: [modalField("alvo", "Usuario KeyAuth ou HWID", "nick_ou_hwid")] },
  };
  const m = defs[id];
  if (!m) return null;
  return json({ type: 9, data: { custom_id: m.cid, title: m.title, components: m.fields } });
}

// ---------------------------------------------------------------- roteador
export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    const path = url.pathname.replace(/\/+$/, "") || "/";
    const ip = request.headers.get("CF-Connecting-IP") || "?";

    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });

    try {
      // ---------- publico
      if (request.method === "GET" && path === "/config") {
        const cfg = await getConfig(env);
        const { banned, muted, ...pub } = cfg;
        pub.poll = await pollWithCounts(env, cfg.poll);
        pub.onlineCount = await onlineCount(env);
        return json(pub);
      }

      if (request.method === "GET" && path === "/ranking") {
        const d = await db(env);
        const top = async (col) => (await d.prepare(`SELECT user, ${col} AS v FROM stats WHERE ${col} > 0 ORDER BY ${col} DESC LIMIT 10`).all()).results || [];
        return json({ minutes: await top("minutes"), songs: await top("songs"), msgs: await top("msgs"), votes: await top("votes") });
      }

      if (request.method === "GET" && path === "/community") {
        const d = await db(env);
        const r = await d.prepare("SELECT id, kind, title, author, desc, payload, likes, ts FROM community_items ORDER BY likes DESC, id DESC LIMIT 40").all();
        return json({ ok: true, items: r.results || [] });
      }

      if (request.method === "POST" && path === "/community/publish") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Faca login na sua conta para publicar." }, 401);
        if (limited("pub:" + u.user, 3, 600_000)) return json({ ok: false, error: "Aguarde alguns minutos antes de publicar novamente." }, 429);
        const kind = d.kind === "sheet" ? "sheet" : "theme";
        const title = clip(d.title, 48).trim();
        const desc = clip(d.desc, 120).trim();
        const payload = String(d.payload || "").trim().slice(0, 3500);
        if (title.length < 3 || payload.length < 6) return json({ ok: false, error: "Titulo ou codigo muito curto." }, 400);
        if (kind === "theme" && !payload.startsWith("VELYCH1-")) return json({ ok: false, error: "Codigo de tema precisa comecar com VELYCH1-." }, 400);
        const dbc = await db(env);
        await dbc.prepare("INSERT INTO community_items (kind, title, author, desc, payload, likes, ts) VALUES (?, ?, ?, ?, ?, 0, ?)").bind(kind, title, u.user, desc || (kind === "theme" ? "Tema personalizado" : "Partitura VP Sheet"), payload, Date.now()).run();
        return json({ ok: true, message: "Publicado na Hub Store!" });
      }

      if (request.method === "POST" && path === "/community/like") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Faca login para curtir." }, 401);
        const itemId = Number(d.id);
        if (!itemId) return json({ ok: false, error: "Item invalido." }, 400);
        const dbc = await db(env);
        const res = await dbc.prepare("INSERT OR IGNORE INTO community_likes (item_id, user) VALUES (?, ?)").bind(itemId, u.user.toLowerCase()).run();
        if (!res.meta || res.meta.changes === 0) return json({ ok: false, error: "Voce ja curtiu este item!" });
        await dbc.prepare("UPDATE community_items SET likes = likes + 1 WHERE id = ?").bind(itemId).run();
        return json({ ok: true });
      }

      if (request.method === "POST" && path === "/ref/track") {
        if (limited("ref:" + ip, 10)) return json({ ok: true });
        const d = await request.json().catch(() => ({}));
        const refUser = clip(d.ref || "", 32).trim().toLowerCase().replace(/[^a-z0-9_.-]/g, "");
        if (refUser.length < 2) return json({ ok: false }, 400);
        const hBuf = await crypto.subtle.digest("SHA-256", enc(ip + "|ref|" + refUser));
        const vHash = b64uFromBytes(hBuf).slice(0, 24);
        const dbc = await db(env);
        await dbc.prepare("INSERT OR IGNORE INTO referrals (ref_user, visitor_hash, ts) VALUES (?, ?, ?)").bind(refUser, vHash, Date.now()).run();
        return json({ ok: true });
      }

      if (request.method === "GET" && path === "/ref/stats") {
        const u = await requireUser(env, url.searchParams.get("auth"));
        if (!u) return json({ ok: false, error: "Faca login novamente." }, 401);
        const dbc = await db(env);
        const mine = await dbc.prepare("SELECT COUNT(*) AS c FROM referrals WHERE ref_user = ?").bind(u.user.toLowerCase()).first();
        const top = await dbc.prepare("SELECT ref_user AS user, COUNT(*) AS c FROM referrals GROUP BY ref_user ORDER BY c DESC LIMIT 5").all();
        return json({ ok: true, count: Number(mine?.c || 0), top: top.results || [] });
      }

      if (request.method === "GET" && path === "/coupon/check") {
        const code = String(url.searchParams.get("code") || "").trim().toUpperCase().replace(/[^A-Z0-9_-]/g, "");
        if (!code) return json({ ok: false, error: "Informe um cupom." }, 400);
        const cfg = await getConfig(env);
        const defaults = { NATAL20: { pct: 20, label: "20% OFF Especial" }, VELYCH10: { pct: 10, label: "10% OFF Lancamento" } };
        const map = { ...defaults, ...(cfg.coupons || {}) };
        const found = map[code];
        if (!found) return json({ ok: false, error: "Cupom invalido ou expirado." }, 404);
        return json({ ok: true, code, pct: Number(found.pct || 0), label: String(found.label || (found.pct + "% OFF")) });
      }

      if (request.method === "GET" && path === "/status/history") {
        const d = await db(env);
        const since = Math.floor(Date.now() / 900_000) - 96;
        const r = await d.prepare("SELECT bucket, online FROM status_hist WHERE bucket > ? ORDER BY bucket ASC").bind(since).all();
        return json({ bucketMs: 900_000, points: r.results || [] });
      }

      if (request.method === "POST" && path === "/suggest") {
        if (limited("sug:" + ip, 3, 3600_000)) return json({ ok: false, error: "Limite de sugestoes atingido. Tente mais tarde." }, 429);
        const d = await request.json().catch(() => ({}));
        const kind = clip(d.kind || "Sugestao", 24);
        const author = clip(d.author || "Anonimo", 40);
        const msg = clip(d.message, 400).trim();
        if (msg.length < 5) return json({ ok: false, error: "Escreva pelo menos 5 caracteres." }, 400);
        ctx.waitUntil(sendLog(env, "💡 " + kind + " (Site Oficial)", false, [
          { name: "Enviado por", value: author },
          { name: "Tipo", value: kind },
          { name: "Mensagem", value: msg, inline: false },
        ]));
        return json({ ok: true, message: "Enviado para a equipe do TempoHub!" });
      }

      // ---------- autenticacao
      if (request.method === "POST" && path === "/auth/login") return handleAuth(request, env, ctx, "login");
      if (request.method === "POST" && path === "/auth/register") return handleAuth(request, env, ctx, "register");

      if (request.method === "POST" && path === "/auth/check") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Sessao expirada. Faca login novamente." }, 401);
        const cfg = await getConfig(env);
        const ban = matchesList(cfg.banned, [u.user, u.hwid]);
        if (ban && !u.isOwner) return json({ ok: false, error: "Bloqueado: " + (ban.reason || "acesso revogado.") }, 403);
        if (cfg.maintenance && !u.isOwner) return json({ ok: false, error: cfg.maintenanceMessage, maintenance: true }, 503);
        if (u.sessionid && u.ver) {
          const chk = await kaCall(u.ver, { type: "check", sessionid: u.sessionid });
          if (chk && chk.success === false) return json({ ok: false, error: String(chk.message || "Licenca revogada ou expirada.") }, 401);
        }
        const token = await signToken(env, { ...u.raw, e: Date.now() + TOKEN_TTL_MS });
        return json({ ok: true, token });
      }

      // ---------- rotas que exigem login (token assinado)
      if (request.method === "POST" && path === "/heartbeat") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false }, 401);
        if (limited("hb:" + u.user, 4)) return json({ ok: true });
        const dbc = await db(env);
        const key = `${u.user}|${String(u.hwid).slice(0, 24)}`;
        const prev = await dbc.prepare("SELECT ts FROM sessions WHERE key = ?").bind(key).first();
        const now = Date.now();
        await dbc
          .prepare("INSERT INTO sessions (key, hub_user, roblox, game, executor, version, ts) VALUES (?, ?, ?, ?, ?, ?, ?) ON CONFLICT(key) DO UPDATE SET roblox = excluded.roblox, game = excluded.game, executor = excluded.executor, version = excluded.version, ts = excluded.ts")
          .bind(key, u.user, clip(d.roblox, 40), clip(d.game, 50), clip(d.executor, 30), clip(d.version, 12), now)
          .run();
        if (prev && now - prev.ts > 60_000 && now - prev.ts < 10 * 60_000) {
          await bumpStat(env, u.user, "minutes", Math.round(((now - prev.ts) / 60_000) * 10) / 10);
        }
        const count = await onlineCount(env);
        await dbc
          .prepare("INSERT INTO status_hist (bucket, online) VALUES (?, ?) ON CONFLICT(bucket) DO UPDATE SET online = MAX(online, excluded.online)")
          .bind(Math.floor(now / 900_000), count)
          .run();
        if (Math.random() < 0.02) {
          ctx.waitUntil(dbc.batch([
            dbc.prepare("DELETE FROM sessions WHERE ts < ?").bind(now - 86_400_000),
            dbc.prepare("DELETE FROM status_hist WHERE bucket < ?").bind(Math.floor(now / 900_000) - 700),
            dbc.prepare("DELETE FROM chat WHERE id NOT IN (SELECT id FROM chat ORDER BY id DESC LIMIT 200)"),
          ]));
        }
        return json({ ok: true, online: count });
      }

      if (request.method === "POST" && path === "/log") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false }, 401);
        if (limited("log:" + u.user, 6)) return json({ ok: false, error: "Muitos logs." }, 429);
        const isAlert = /ALERTA/i.test(String(d.event || ""));
        ctx.waitUntil(sendLog(env, isAlert ? "🚨 " + clip(d.event, 80) : "📝 " + clip(d.event, 80), isAlert, [
          { name: "Usuario / Plano", value: `${u.user} (${u.tier})` },
          { name: "Detalhes", value: clip(d.extra, 300), inline: false },
          ...clientFields({ ...d, hwid: u.hwid }),
        ]));
        return json({ ok: true });
      }

      if (path === "/chat") {
        const d = request.method === "POST" ? await request.json().catch(() => ({})) : { auth: url.searchParams.get("auth") };
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Faca login novamente." }, 401);
        if (request.method === "GET") return json({ ok: true, messages: await chatList(env) });

        const cfg = await getConfig(env);
        const ban = matchesList(cfg.banned, [u.user, u.hwid]);
        const mute = matchesList(cfg.muted, [u.user, u.hwid]);
        if ((ban || mute) && !u.isOwner) return json({ ok: false, error: "Voce esta silenciado: " + ((ban || mute).reason || "") }, 403);
        if (!u.isOwner && limited("chat:" + u.user, 1, 4000)) return json({ ok: false, error: "Aguarde alguns segundos entre mensagens." }, 429);

        const mod = moderate(d.text);
        if (mod.error) return json({ ok: false, error: mod.error }, 400);
        const dbc = await db(env);
        const last = await dbc.prepare("SELECT text FROM chat WHERE user = ? ORDER BY id DESC LIMIT 1").bind(u.user).first();
        if (last && last.text === mod.text && !u.isOwner) return json({ ok: false, error: "Mensagem repetida." }, 400);
        await dbc
          .prepare("INSERT INTO chat (user, is_owner, is_vip, game, text, ts) VALUES (?, ?, ?, ?, ?, ?)")
          .bind(u.user, u.isOwner ? 1 : 0, u.isPremium ? 1 : 0, clip(d.game, 32), mod.text, Date.now())
          .run();
        ctx.waitUntil(bumpStat(env, u.user, "msgs", 1));
        return json({ ok: true, messages: await chatList(env) });
      }

      if (path === "/cloud") {
        const d = request.method === "POST" ? await request.json().catch(() => ({})) : { auth: url.searchParams.get("auth") };
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Faca login novamente." }, 401);
        const dbc = await db(env);
        const owner = u.user.toLowerCase();
        if (request.method === "GET") {
          const row = await dbc.prepare("SELECT data, ts FROM cloud WHERE user = ?").bind(owner).first();
          if (!row) return json({ ok: false, error: "Nenhum backup salvo na nuvem." }, 404);
          return json({ ok: true, data: JSON.parse(row.data), savedAt: row.ts });
        }
        if (limited("cloud:" + owner, 6)) return json({ ok: false, error: "Aguarde antes de salvar de novo." }, 429);
        const serialized = JSON.stringify(d.data ?? null);
        if (!d.data || serialized.length > 48_000) return json({ ok: false, error: "Backup vazio ou muito grande." }, 413);
        await dbc
          .prepare("INSERT INTO cloud (user, data, ts) VALUES (?, ?, ?) ON CONFLICT(user) DO UPDATE SET data = excluded.data, ts = excluded.ts")
          .bind(owner, serialized, Date.now())
          .run();
        return json({ ok: true });
      }

      if (request.method === "POST" && path === "/poll/vote") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Faca login novamente." }, 401);
        const cfg = await getConfig(env);
        if (!cfg.poll) return json({ ok: false, error: "Nenhuma enquete ativa." }, 404);
        const choice = Number(d.choice);
        if (choice !== 1 && choice !== 2) return json({ ok: false, error: "Opcao invalida." }, 400);
        const dbc = await db(env);
        const res = await dbc.prepare("INSERT OR IGNORE INTO votes (poll_id, user, choice) VALUES (?, ?, ?)").bind(String(cfg.poll.id), u.user.toLowerCase(), choice).run();
        const poll = await pollWithCounts(env, cfg.poll);
        if (!res.meta || res.meta.changes === 0) return json({ ok: false, error: "Voce ja votou nesta enquete!", poll });
        ctx.waitUntil(bumpStat(env, u.user, "votes", 1));
        return json({ ok: true, poll });
      }

      if (request.method === "POST" && path === "/stats/event") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false }, 401);
        if (d.kind === "song" && !limited("song:" + u.user, 3)) await bumpStat(env, u.user, "songs", 1);
        return json({ ok: true });
      }

      // ---------- Voz Feminina Neural PT-BR (Gemini Neural TTS -> WAV 24kHz de estudio)
      if (request.method === "GET" && path === "/tts") {
        const u = await requireUser(env, url.searchParams.get("auth"));
        if (!u) return new Response("unauthorized", { status: 401 });
        if (limited("tts:" + u.user, 18)) return new Response("rate limited", { status: 429 });
        const text = clip(url.searchParams.get("text") || "", 200).trim();
        if (!text) return new Response("empty", { status: 400 });
        const allowedVoices = { Aoede: "Aoede", Kore: "Kore", Leda: "Leda", Zephyr: "Zephyr" };
        const voiceName = allowedVoices[url.searchParams.get("voice") || "Aoede"] || "Aoede";

        if (env.GEMINI_API_KEY) {
          try {
            const ttsCandidates = ["gemini-2.5-flash-preview-tts", "gemini-2.5-pro-preview-tts", "gemini-3-flash-preview-tts"];
            let b64 = null;
            for (const mName of ttsCandidates) {
              const ttsGemUrl = `https://generativelanguage.googleapis.com/v1beta/models/${mName}:generateContent?key=${encodeURIComponent(env.GEMINI_API_KEY)}`;
              const gr = await fetch(ttsGemUrl, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                  contents: [{ parts: [{ text: "Fale em portugues do Brasil de forma natural, acolhedora e fluida: " + text }] }],
                  generationConfig: {
                    responseModalities: ["AUDIO"],
                    speechConfig: { voiceConfig: { prebuiltVoiceConfig: { voiceName } } },
                  },
                }),
              });
              if (gr.ok) {
                const gData = await gr.json();
                b64 = gData?.candidates?.[0]?.content?.parts?.[0]?.inlineData?.data || null;
                if (b64) break;
              }
            }
            if (b64) {
              const bin = atob(b64);
              const pcmLen = bin.length;
              const wav = new Uint8Array(44 + pcmLen);
              const dv = new DataView(wav.buffer);
              const writeStr = (off, s) => { for (let i = 0; i < s.length; i++) wav[off + i] = s.charCodeAt(i); };
              writeStr(0, "RIFF");
              dv.setUint32(4, 36 + pcmLen, true);
              writeStr(8, "WAVE");
              writeStr(12, "fmt ");
              dv.setUint32(16, 16, true);
              dv.setUint16(20, 1, true);
              dv.setUint16(22, 1, true);
              dv.setUint32(24, 24000, true);
              dv.setUint32(28, 24000 * 2, true);
              dv.setUint16(32, 2, true);
              dv.setUint16(34, 16, true);
              writeStr(36, "data");
              dv.setUint32(40, pcmLen, true);
              for (let i = 0; i < pcmLen; i++) wav[44 + i] = bin.charCodeAt(i);
              return new Response(wav, { status: 200, headers: { "Content-Type": "audio/wav", ...CORS } });
            }
          } catch {}
        }

        const ttsUrl = "https://translate.google.com/translate_tts?ie=UTF-8&tl=pt-BR&client=tw-ob&q=" + encodeURIComponent(text);
        const r = await fetch(ttsUrl, { headers: { "User-Agent": "Mozilla/5.0" } });
        if (!r.ok) return new Response("tts error", { status: 502 });
        return new Response(r.body, { status: 200, headers: { "Content-Type": "audio/mpeg", ...CORS } });
      }

      // ---------- Velych AI (Gemini API com controle do menu + visao por link + scripts Lua seguros)
      if (request.method === "POST" && path === "/ai") {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u) return json({ ok: false, error: "Faca login novamente." }, 401);
        if (limited("ai:" + u.user, 12)) return json({ ok: false, error: "Aguarde alguns segundos antes de perguntar de novo." }, 429);
        if (!env.GEMINI_API_KEY) return json({ ok: false, error: "GEMINI_API_KEY nao configurada nos Secrets do Worker." }, 500);

        const prompt = String(d.prompt || "").trim().slice(0, 800);
        if (!prompt) return json({ ok: false, error: "Digite uma mensagem." }, 400);
        const liveCtx = clip(d.context || "", 500);
        const rawHist = Array.isArray(d.history) ? d.history.slice(-6) : [];

        const sysPrompt = [
          "Voce e a Velych AI, assistente feminina inteligente integrada dentro do TempoHub v2.9 no Roblox.",
          "Responda SEMPRE em JSON puro (sem markdown) no formato:",
          '{"reply":"resposta simpatica, direta e curta em portugues (max 2 frases)","actions":[],"lua":""}',
          "Use 'actions' quando o usuario pedir para ligar/mudar algo no TempoHub OU controlar o personagem dele. Tipos aceitos:",
          'MENU: esp (bool), box (bool), skeleton (bool), chinahat (bool), radar2d (bool), itemradar (bool), freecam (bool), xray (bool),',
          'speed (number 16-120), jump (number 50-200), fly (bool), noclip (bool), autoclick (bool), autosprint (bool), infjump (bool),',
          'clicktp (bool), airwalk (bool), gravity (number 20-250), antifling (bool), antivoid (bool), instant_e (bool),',
          'afk_eco (bool), mute_game (bool), fps_boost (true), ultra_fps (true),',
          'shader ("Cyberpunk"|"Sunset"|"Winter"|"CleanDay"|"Original"),',
          'theme ("Natal (Christmas)"|"Velych Dark"|"Crimson Flame"|"Obsidian Gold"|"Cyber Violet"),',
          'effect ("Neve"|"Brasas"|"Estrelas"|"Fogos"|"Nenhum"), piano (nome da musica).',
          'PERSONAGEM (Autopilot seguro): walk_to_player (nome do jogador), follow_player (nome do jogador), walk_to_waypoint (nome do waypoint),',
          'start_route (true), stop_route (true), jump_times (number 1-10), sit (bool), spin (bool), wander (bool),',
          'emote ("dance"|"dance2"|"dance3"|"wave"|"cheer"|"laugh"|"point"), stop_autopilot (true).',
          "Exemplo: {\"reply\":\"Indo ate o jogador Lucas e acenando pra ele!\",\"actions\":[{\"type\":\"walk_to_player\",\"value\":\"Lucas\"},{\"type\":\"emote\",\"value\":\"wave\"}],\"lua\":\"\"}",
          "Se o usuario pedir um script Lua seguro (utilidade, UI, movimento, efeito visual), coloque o codigo em 'lua'. Nunca gere exploits maliciosos, bypasses ou codigo nocivo.",
          `Contexto atual: usuario=${u.user}, plano=${u.tier}, jogo=${clip(d.game, 40)}.`,
          liveCtx ? `Raio-X do servidor agora: ${liveCtx}` : ""
        ].filter(Boolean).join("\n");

        const parts = [{ text: prompt }];
        const imgMatch = prompt.match(/https?:\/\/\S+\.(?:png|jpg|jpeg|webp)(?:\?\S*)?/i);
        if (imgMatch) {
          try {
            const ir = await fetch(imgMatch[0], { headers: { "User-Agent": "Mozilla/5.0" } });
            if (ir.ok) {
              const buf = await ir.arrayBuffer();
              if (buf.byteLength < 2_500_000) {
                const mime = ir.headers.get("content-type") || "image/jpeg";
                let bin = "";
                const bytes = new Uint8Array(buf);
                for (let i = 0; i < bytes.length; i++) bin += String.fromCharCode(bytes[i]);
                parts.push({ inline_data: { mime_type: mime.split(";")[0], data: btoa(bin) } });
              }
            }
          } catch {}
        }

        const contents = [];
        for (const h of rawHist) {
          if (h && typeof h.text === "string" && h.text.trim()) {
            contents.push({
              role: h.role === "model" ? "model" : "user",
              parts: [{ text: clip(h.text, 300) }],
            });
          }
        }
        contents.push({ role: "user", parts });

        const payloadBody = JSON.stringify({
          system_instruction: { parts: [{ text: sysPrompt }] },
          contents,
          generationConfig: { responseMimeType: "application/json", temperature: 0.6, maxOutputTokens: 700 },
        });

        // Auto-descoberta de modelo Gemini ativo para a API Key do usuario (evita 404 de modelos aposentados)
        const modelCandidates = ["gemini-flash-latest", "gemini-3.5-flash", "gemini-3-flash-preview", "gemini-2.5-flash-lite"];
        let gr = null;
        let lastErr = "";
        for (const mName of modelCandidates) {
          const gemUrl = `https://generativelanguage.googleapis.com/v1beta/models/${mName}:generateContent?key=${encodeURIComponent(env.GEMINI_API_KEY)}`;
          const r = await fetch(gemUrl, { method: "POST", headers: { "Content-Type": "application/json" }, body: payloadBody });
          if (r.ok) { gr = r; break; }
          lastErr = "Erro Gemini (" + r.status + "): " + (await r.text().catch(() => "")).slice(0, 120);
          if (r.status !== 404) break;
        }
        // Fallback final: lista dinamicamente os modelos ativos na conta do usuario
        if (!gr) {
          try {
            const listRes = await fetch(`https://generativelanguage.googleapis.com/v1beta/models?key=${encodeURIComponent(env.GEMINI_API_KEY)}`);
            if (listRes.ok) {
              const listData = await listRes.json();
              const found = (listData.models || []).find((m) =>
                Array.isArray(m.supportedGenerationMethods) &&
                m.supportedGenerationMethods.includes("generateContent") &&
                /gemini/i.test(m.name) &&
                !/tts|embedding|imagen|veo/i.test(m.name)
              );
              if (found && found.name) {
                const dynUrl = `https://generativelanguage.googleapis.com/v1beta/${found.name}:generateContent?key=${encodeURIComponent(env.GEMINI_API_KEY)}`;
                const r2 = await fetch(dynUrl, { method: "POST", headers: { "Content-Type": "application/json" }, body: payloadBody });
                if (r2.ok) gr = r2;
                else lastErr = "Erro Gemini (" + r2.status + "): " + (await r2.text().catch(() => "")).slice(0, 120);
              }
            }
          } catch {}
        }
        if (!gr) return json({ ok: false, error: lastErr || "Nenhum modelo Gemini disponivel na sua API Key." }, 502);
        const gData = await gr.json();
        const rawText = gData?.candidates?.[0]?.content?.parts?.[0]?.text || "";
        let parsed = { reply: rawText || "Prontinho!", actions: [], lua: "" };
        try {
          const clean = rawText.replace(/^```json\s*/i, "").replace(/```$/i, "").trim();
          const obj = JSON.parse(clean);
          if (obj && typeof obj === "object") {
            parsed = {
              reply: clip(obj.reply || "Feito!", 320),
              actions: Array.isArray(obj.actions) ? obj.actions.slice(0, 12) : [],
              lua: typeof obj.lua === "string" ? obj.lua.slice(0, 4000) : "",
            };
          }
        } catch {}
        return json({ ok: true, ...parsed });
      }

      // ---------- Controle do Dono dentro do Roblox (usa o token HMAC do Dono)
      if (request.method === "POST" && (path === "/owner/overview" || path === "/owner/action")) {
        const d = await request.json().catch(() => ({}));
        const u = await requireUser(env, d.auth);
        if (!u || !u.isOwner) return json({ ok: false, error: "Acesso exclusivo do Dono." }, 403);
        if (path === "/owner/overview") {
          const cfg = await getConfig(env);
          return json({ ok: true, maintenance: !!cfg.maintenance, announcement: cfg.announcement, radio: cfg.radio, online: await onlineList(env, 30) });
        }
        const msg = await applyAction(env, String(d.action || ""), d.opts || {});
        if (msg === null) return json({ ok: false, error: "Acao desconhecida." }, 400);
        return json({ ok: true, message: msg });
      }

      // ---------- Painel Admin Web (Authorization: Bearer ADMIN_PASSWORD)
      if (request.method === "POST" && path.startsWith("/admin/")) {
        if (limited("adminfail:" + ip, 5) && !safeEqual((request.headers.get("Authorization") || "").replace(/^Bearer\s+/i, ""), env.ADMIN_PASSWORD)) {
          return json({ ok: false, error: "Muitas tentativas. Aguarde 1 minuto." }, 429);
        }
        const pass = (request.headers.get("Authorization") || "").replace(/^Bearer\s+/i, "");
        if (!env.ADMIN_PASSWORD || !safeEqual(pass, env.ADMIN_PASSWORD)) return json({ ok: false, error: "Senha incorreta." }, 401);
        buckets.delete("adminfail:" + ip);

        if (path === "/admin/overview") {
          const cfg = await getConfig(env);
          return json({
            ok: true,
            config: { ...cfg, poll: await pollWithCounts(env, cfg.poll) },
            online: await onlineList(env, 50),
            chat: await chatList(env, 50),
          });
        }
        if (path === "/admin/action") {
          const d = await request.json().catch(() => ({}));
          const msg = await applyAction(env, String(d.action || ""), d.opts || {});
          if (msg === null) return json({ ok: false, error: "Acao desconhecida." }, 400);
          ctx.waitUntil(sendLog(env, "🛠️ Acao pelo Painel Admin", false, [{ name: "Acao", value: String(d.action) }, { name: "Resultado", value: msg, inline: false }]));
          return json({ ok: true, message: msg });
        }
        return json({ ok: false, error: "Rota admin invalida." }, 404);
      }

      // ---------- Discord interactions (Components v2 /painel + Botoes + Modals)
      if (request.method === "POST" && path === "/discord") {
        const bodyText = await request.text();
        if (!(await verifyDiscord(request, bodyText, env.DISCORD_PUBLIC_KEY))) return new Response("invalid signature", { status: 401 });
        const it = JSON.parse(bodyText);
        if (it.type === 1) return json({ type: 1 });

        const caller = it.member?.user?.id || it.user?.id || "";
        if (!env.OWNER_DISCORD_ID || caller !== env.OWNER_DISCORD_ID) {
          return discordReply("Apenas o Dono pode usar o Painel do TempoHub.", true);
        }

        // Slash command (/painel ou comandos diretos)
        if (it.type === 2) {
          const name = it.data?.name;
          if (name === "painel" || name === "panel") {
            return json({ type: 4, data: await buildPanelV2(env) });
          }
          const opts = {};
          for (const o of it.data?.options || []) opts[o.name] = o.value;
          const msg = await applyAction(env, name, opts);
          return discordReply(msg ?? "Comando desconhecido.", msg === null);
        }

        // Cliques nos botoes do /painel
        if (it.type === 3) {
          const cid = it.data?.custom_id || "";
          if (cid.startsWith("btn_modal_")) {
            return buildModal(cid) || discordReply("Botao desconhecido.", true);
          }
          if (cid === "btn_online") {
            return discordReply(await applyAction(env, "online", {}), true);
          }
          if (cid === "btn_toggle_maint") {
            const cfg = await getConfig(env);
            const msg = await applyAction(env, "manutencao", { ativo: !cfg.maintenance });
            return json({ type: 7, data: await buildPanelV2(env, msg) });
          }
          if (cid === "btn_clear_chat") {
            const msg = await applyAction(env, "limparchat", {});
            return json({ type: 7, data: await buildPanelV2(env, msg) });
          }
          if (cid === "btn_refresh") {
            return json({ type: 7, data: await buildPanelV2(env, "Painel atualizado!") });
          }
          return discordReply("Acao desconhecida.", true);
        }

        // Envio dos formularios (Modals)
        if (it.type === 5) {
          const cid = it.data?.custom_id || "";
          const fields = {};
          for (const row of it.data?.components || []) {
            for (const c of row.components || []) fields[c.custom_id] = c.value;
          }
          const map = {
            mod_anuncio: "anuncio",
            mod_urgente: "urgente",
            mod_radio: "radio",
            mod_enquete: "enquete",
            mod_wallpaper: "addwallpaper",
            mod_musica: "addmusica",
            mod_changelog: "changelog",
            mod_versao: "versao",
            mod_ban: "banir",
            mod_unban: "desbanir",
            mod_mute: "mutar",
            mod_unmute: "desmutar",
          };
          const act = map[cid];
          if (!act) return discordReply("Formulario desconhecido.", true);
          const msg = await applyAction(env, act, fields);
          return json({ type: 7, data: await buildPanelV2(env, msg) });
        }

        return json({ type: 1 });
      }

      // ---------- legado (v3.4 e anteriores usavam token publico)
      if (request.method === "POST" && path === "/") {
        return json({ ok: false, error: "Versao antiga do TempoHub. Execute o Loader novamente." }, 410);
      }

      if (request.method === "GET" && path === "/") return new Response("TempoHub v3.5 relay online", { status: 200, headers: CORS });
      return json({ ok: false, error: "Rota nao encontrada." }, 404);
    } catch (err) {
      return json({ ok: false, error: "Erro interno: " + String(err?.message || err).slice(0, 120) }, 500);
    }
  },
};
