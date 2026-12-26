const API = "https://tempohub-log.pvkis-pdc.workers.dev";
const $ = (id) => document.getElementById(id);

function say(msg, err = false) {
  $("status").style.color = err ? "#f87171" : "#34d399";
  $("status").textContent = msg;
}

async function syncAuth() {
  const { th_token } = await chrome.storage.local.get("th_token");
  $("loginBox").style.display = th_token ? "none" : "block";
  $("mainBox").style.display = th_token ? "flex" : "none";
}

$("loginBtn").onclick = async () => {
  const u = $("user").value.trim();
  const p = $("pass").value;
  if (!u || !p) return say("Preencha usuario e senha.", true);
  say("Autenticando...");
  try {
    const res = await fetch(API + "/auth/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ username: u, password: p, hwid: "WEB-" + u, executor: "Browser" })
    }).then((r) => r.json());
    if (!res.ok || !res.token) return say(res.error || "Falha no login.", true);
    await chrome.storage.local.set({ th_token: res.token });
    say("Conectado! Abra uma partitura e clique em Capturar.");
    syncAuth();
  } catch {
    say("Erro de rede ao conectar.", true);
  }
};

$("logoutBtn").onclick = async () => {
  await chrome.storage.local.remove("th_token");
  syncAuth();
  say("Desconectado.");
};

$("captureBtn").onclick = async () => {
  const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
  if (!tab?.id) return say("Nenhuma aba ativa.", true);
  try {
    const [{ result }] = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      func: () => {
        const sel = window.getSelection()?.toString()?.trim();
        const vpEl = document.querySelector("#sheet-content, .sheet-content, .music-sheet-text, .vp-sheet, pre, article");
        const rawText = sel || (vpEl ? vpEl.innerText : "");
        const h1 = document.querySelector("h1")?.innerText?.trim() || document.title || "";
        // Limpa linhas de texto comuns (Verse, Chorus, Intro, ads) mantendo apenas notacao VP
        const cleaned = rawText
          .split(/\r?\n/)
          .map((l) => l.replace(/\[(Intro|Verse|Chorus|Bridge|Outro|Pre-Chorus|Instrumental)[^\]]*\]/gi, "").trim())
          .filter((l) => {
            if (!l) return false;
            if (/^(verse|chorus|intro|outro|bridge|artist|difficulty|bpm|tempo|virtual\s*piano|subscribe|share|like)/i.test(l)) return false;
            // Mantem linhas que tenham colchetes ou maioria de tokens curtos de notas VP
            return /[\[\]0-9]/.test(l) || l.split(/\s+/).every((tok) => tok.length <= 6);
          })
          .join("\n");
        return { title: h1.replace(/\s*[-|].*$/, "").trim(), sheet: cleaned || rawText.trim() };
      }
    });
    if (!result?.sheet) return say("Selecione o texto da partitura ou abra no VirtualPiano.net.", true);
    if (result.title && !$("title").value) $("title").value = result.title;
    $("sheet").value = result.sheet;
    say("Partitura capturada! Revise e clique em Enviar.");
  } catch {
    say("Nao foi possivel ler esta aba.", true);
  }
};

$("sendBtn").onclick = async () => {
  const { th_token } = await chrome.storage.local.get("th_token");
  if (!th_token) return say("Faca login primeiro.", true);
  const title = $("title").value.trim();
  const sheet = $("sheet").value.trim();
  if (!title || !sheet) return say("Informe titulo e partitura.", true);

  say("Enviando para o TempoHub Cloud...");
  try {
    const res = await fetch(API + "/admin/songs/add", {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: "Bearer " + th_token },
      body: JSON.stringify({
        title,
        artist: $("artist").value.trim() || "TempoHub Bridge",
        class: $("cls").value,
        bpm: Number($("bpm").value) || 110,
        format: "vp",
        sheet
      })
    }).then((r) => r.json());
    if (res.ok) {
      $("title").value = "";
      $("sheet").value = "";
      say("Publicado! Clique em 'Atualizar' no Auto-Piano do Roblox.");
    } else {
      say(res.error || "Erro ao publicar.", true);
    }
  } catch {
    say("Erro ao enviar para nuvem.", true);
  }
};

syncAuth();
