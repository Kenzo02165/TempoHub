// TempoHub Log Relay - Cloudflare Worker
// Variaveis secretas (Settings > Variables and Secrets):
//   DISCORD_WEBHOOK = URL da sua webhook do Discord
//   RELAY_TOKEN     = token longo e aleatorio (o mesmo que vai no Auth.lua)

const RATE_LIMIT = 12;          // maximo de logs por IP...
const RATE_WINDOW_MS = 60_000;  // ...a cada 60 segundos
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

export default {
  async fetch(request, env) {
    if (request.method !== "POST") {
      return new Response("TempoHub relay online", { status: 200 });
    }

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
