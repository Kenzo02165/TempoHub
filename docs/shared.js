/* TempoHub v3.0 — Shared Frost Particles, Navigation, Auth Session & AI Concierge */
window.TempoFrost = (() => {
  const API = 'https://tempohub-log.pvkis-pdc.workers.dev';
  const LOADER = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/Loader.lua"))()';
  const LOGO = 'https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/Assets/logo_tempohub.jpg';

  function esc(s) {
    return String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  function toast(msg) {
    let el = document.getElementById('toast');
    if (!el) {
      el = document.createElement('div');
      el.id = 'toast';
      document.body.appendChild(el);
    }
    el.textContent = msg;
    el.classList.add('show');
    clearTimeout(el._t);
    el._t = setTimeout(() => el.classList.remove('show'), 2400);
  }

  function copyText(txt, label = 'Copiado!') {
    navigator.clipboard?.writeText(txt);
    toast(label);
  }

  function getSession() {
    try { return JSON.parse(sessionStorage.getItem('th_session') || 'null'); } catch { return null; }
  }

  function setSession(sess) {
    if (sess) sessionStorage.setItem('th_session', JSON.stringify(sess));
    else sessionStorage.removeItem('th_session');
    syncNavAuth();
  }

  function syncNavAuth() {
    const s = getSession();
    const btn = document.getElementById('navSignBtn');
    if (!btn) return;
    if (s?.token && s?.account) {
      btn.textContent = s.account.username;
      btn.onclick = () => location.href = 'dashboard.html';
    } else {
      btn.textContent = 'Entrar';
      btn.onclick = () => {
        const m = document.getElementById('authModal');
        if (m) m.classList.add('open');
        else location.href = 'dashboard.html';
      };
    }
  }

  // White Frost Ambient Particles + Subtle Proximity Constellation Lines
  let particlesOn = localStorage.getItem('th_fx') !== '0';
  function initParticles() {
    const cv = document.getElementById('fxCanvas');
    if (!cv) return;
    const ctx = cv.getContext('2d');
    let W = 0, H = 0, pts = [], mx = -9999, my = -9999;

    function reset() {
      W = cv.width = window.innerWidth;
      H = cv.height = window.innerHeight;
      const count = Math.min(72, Math.max(32, Math.floor((W * H) / 22000)));
      pts = Array.from({ length: count }, () => ({
        x: Math.random() * W,
        y: Math.random() * H,
        r: Math.random() * 2.4 + 1.0,
        vx: (Math.random() - 0.5) * 0.28,
        vy: -(Math.random() * 0.28 + 0.10),
        a: Math.random() * 0.55 + 0.30,
        hue: Math.random() < 0.35 ? '99, 102, 241' : (Math.random() < 0.65 ? '14, 165, 233' : '255, 255, 255')
      }));
    }
    reset();
    window.addEventListener('resize', reset);
    window.addEventListener('mousemove', e => { mx = e.clientX; my = e.clientY; });

    (function loop() {
      ctx.clearRect(0, 0, W, H);
      if (particlesOn) {
        for (let i = 0; i < pts.length; i++) {
          const p = pts[i];
          p.x += p.vx;
          p.y += p.vy;
          if (p.y < -8) { p.y = H + 8; p.x = Math.random() * W; }
          if (p.x < -8) p.x = W + 8;
          if (p.x > W + 8) p.x = -8;

          const dxm = p.x - mx, dym = p.y - my;
          const dm = Math.hypot(dxm, dym);
          if (dm < 120 && dm > 1) {
            p.x += (dxm / dm) * 0.45;
            p.y += (dym / dm) * 0.45;
          }

          for (let j = i + 1; j < pts.length; j++) {
            const q = pts[j];
            const d = Math.hypot(p.x - q.x, p.y - q.y);
            if (d < 115) {
              ctx.strokeStyle = `rgba(37, 99, 235, ${(1 - d / 115) * 0.085})`;
              ctx.lineWidth = 1;
              ctx.beginPath();
              ctx.moveTo(p.x, p.y);
              ctx.lineTo(q.x, q.y);
              ctx.stroke();
            }
          }

          ctx.fillStyle = p.hue === '255, 255, 255' ? `rgba(255, 255, 255, 0.88)` : `rgba(${p.hue}, ${p.a * 0.55})`;
          ctx.beginPath();
          ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
          ctx.fill();
          if (p.hue === '255, 255, 255') {
            ctx.strokeStyle = 'rgba(15, 23, 42, 0.08)';
            ctx.lineWidth = 0.7;
            ctx.stroke();
          }
        }
      }
      requestAnimationFrame(loop);
    })();
  }

  function renderChrome(activePage = 'home') {
    if (!document.querySelector('.frost-mesh')) {
      document.body.insertAdjacentHTML('afterbegin', '<div class="frost-mesh"></div><div class="frost-grid"></div><canvas id="fxCanvas"></canvas>');
    }
    const navTarget = document.getElementById('siteNav');
    if (navTarget) {
      navTarget.className = 'nav-wrap';
      navTarget.innerHTML = `
        <nav class="nav">
          <a class="brand" href="index.html">
            <img src="${LOGO}" alt="TempoHub" />
            TempoHub <span class="brand-badge">v3.0</span>
          </a>

          <ul class="nav-menu">
            <li class="nav-item">
              <a class="nav-link ${activePage === 'home' ? 'active' : ''}" href="index.html#produto">Produto <span class="nav-chev">▾</span></a>
              <div class="nav-dd">
                <a class="dd-link" href="index.html#showcase-ai"><strong>Velych AI &amp; Autopilot</strong><span>Voz neural PT-BR e controle seguro</span></a>
                <a class="dd-link" href="index.html#showcase-vis"><strong>Visuais &amp; Radar 2D</strong><span>ESP 2D/3D, Esqueleto e Item Puller</span></a>
                <a class="dd-link" href="index.html#jogos"><strong>23+ Jogos Suportados</strong><span>Detecção automática por PlaceId</span></a>
                <a class="dd-link" href="index.html#comparacao"><strong>Comparação de Recursos</strong><span>Standard vs Booster vs VIP vs Owner</span></a>
              </div>
            </li>
            <li class="nav-item">
              <a class="nav-link ${activePage === 'docs' ? 'active' : ''}" href="docs.html">Documentação <span class="nav-chev">▾</span></a>
              <div class="nav-dd">
                <a class="dd-link" href="docs.html#intro"><strong>Visão Geral</strong><span>Arquitetura modular e segurança</span></a>
                <a class="dd-link" href="docs.html#quickstart"><strong>Primeiros Passos</strong><span>Loader, KeyAuth e atalhos</span></a>
                <a class="dd-link" href="docs.html#velych-ai"><strong>Velych AI &amp; Ações</strong><span>Vozes neurais, Autopilot e Executor</span></a>
                <a class="dd-link" href="docs.html#piano"><strong>Auto-Piano 61 Teclas</strong><span>VP Sheet, partituras e Gravador</span></a>
                <a class="dd-link" href="docs.html#api"><strong>API &amp; Changelog</strong><span>Rotas Cloudflare Worker + D1</span></a>
              </div>
            </li>
            <li class="nav-item">
              <a class="nav-link ${activePage === 'instalar' ? 'active' : ''}" href="instalar.html">Instalar <span class="nav-chev">▾</span></a>
              <div class="nav-dd">
                <a class="dd-link" href="instalar.html"><strong>Guia de Executores</strong><span>Solara, Wave, Delta e Codex</span></a>
                <a class="dd-link" href="tema.html"><strong>Estúdio de Temas</strong><span>Crie códigos VELYCH1-...</span></a>
                <a class="dd-link" href="index.html#hubstore"><strong>Hub Store</strong><span>Temas e partituras da comunidade</span></a>
              </div>
            </li>
            <li class="nav-item"><a class="nav-link" href="index.html#planos">Planos</a></li>
            <li class="nav-item">
              <a class="nav-link ${activePage === 'dash' || activePage === 'status' ? 'active' : ''}" href="dashboard.html">Comunidade <span class="nav-chev">▾</span></a>
              <div class="nav-dd">
                <a class="dd-link" href="dashboard.html"><strong>Dashboard na Nuvem</strong><span>Scripts Lua, Chat e Indicações</span></a>
                <a class="dd-link" href="status.html"><strong>Status &amp; Latência</strong><span>Monitor ao vivo Cloudflare + D1</span></a>
                <a class="dd-link" href="https://discord.gg/tfbJDjdHMt" target="_blank" rel="noopener"><strong>Discord Oficial ↗</strong><span>Keys, suporte e atualizações</span></a>
                <a class="dd-link" href="admin.html"><strong>Painel do Dono</strong><span>Acesso administrativo</span></a>
              </div>
            </li>
          </ul>

          <div class="nav-right">
            <button class="chip" id="navCmdBtn" title="Busca rápida (Ctrl+K)" style="padding:6px 10px;">⌘ K</button>
            <button class="btn btn-frost btn-sm" id="navSignBtn">Entrar</button>
            <a class="btn btn-ink btn-sm" href="instalar.html">Usar Agora ↗</a>
            <button class="chip mobile-btn" id="mobileMenuBtn" aria-label="Menu">☰</button>
          </div>
        </nav>
        <div class="mobile-drawer" id="mobileDrawer">
          <a href="index.html">Início &amp; Loja</a>
          <a href="docs.html">Documentação Completa</a>
          <a href="instalar.html">Como Instalar</a>
          <a href="dashboard.html">Dashboard na Nuvem</a>
          <a href="status.html">Status &amp; Latência</a>
          <a href="tema.html">Estúdio de Temas</a>
          <a href="index.html#planos">Planos VIP</a>
          <a href="https://discord.gg/tfbJDjdHMt" target="_blank" rel="noopener">Discord Oficial ↗</a>
        </div>`;
    }

    const footTarget = document.getElementById('siteFooter');
    if (footTarget) {
      footTarget.className = 'footer';
      footTarget.innerHTML = `
        <div class="footer-grid">
          <div>
            <a class="brand" href="index.html" style="padding-left:0;margin-bottom:10px;">
              <img src="${LOGO}" alt="TempoHub" />
              TempoHub
            </a>
            <p style="font-size:13px;color:var(--muted);max-width:250px;">Suíte modular em Obsidian &amp; Frost Glass para Roblox com Auto-Piano 61 teclas, Velych AI neural e nuvem segura.</p>
          </div>
          <div class="footer-col">
            <h5>TempoHub</h5>
            <a href="instalar.html">Instalar</a>
            <a href="index.html#planos">Planos &amp; VIP</a>
            <a href="dashboard.html">Dashboard</a>
            <a href="tema.html">Estúdio de Temas</a>
          </div>
          <div class="footer-col">
            <h5>Produto</h5>
            <a href="index.html#showcase-ai">Velych AI</a>
            <a href="index.html#showcase-vis">Visuais &amp; Radar</a>
            <a href="index.html#showcase-piano">Auto-Piano 61-Key</a>
            <a href="index.html#jogos">23+ Jogos</a>
          </div>
          <div class="footer-col">
            <h5>Documentação</h5>
            <a href="docs.html#intro">Introdução</a>
            <a href="docs.html#quickstart">Primeiros Passos</a>
            <a href="docs.html#staff">Detector de Staff</a>
            <a href="docs.html#api">Worker API</a>
          </div>
          <div class="footer-col">
            <h5>Comunidade</h5>
            <a href="https://discord.gg/tfbJDjdHMt" target="_blank" rel="noopener">Discord Oficial</a>
            <a href="index.html#hubstore">Hub Store</a>
            <a href="index.html#ranking">Ranking Global</a>
            <a href="status.html">Status do Sistema</a>
          </div>
          <div class="footer-col">
            <h5>Sistema</h5>
            <a href="status.html">Ping &amp; Uptime</a>
            <a href="docs.html#seguranca">Segurança TLS</a>
            <a href="admin.html">Painel Admin</a>
            <a href="index.html#sugerir">Reportar Bug</a>
          </div>
        </div>
        <div class="footer-bottom">
          <div>TempoHub v3.0 • Domínio oficial: kenzo02165.github.io/TempoHub • worker: tempohub-log.pvkis-pdc.workers.dev</div>
          <div style="display:flex;gap:8px;align-items:center;">
            <button class="chip" id="fxToggleBtn">${particlesOn ? 'Partículas: ON' : 'Partículas: OFF'}</button>
            <button class="chip" id="langSwitchBtn">PT-BR ▾</button>
          </div>
        </div>`;
    }

    // Global Command Palette (Ctrl+K) across ALL pages
    if (!document.getElementById('globalCmdModal')) {
      document.body.insertAdjacentHTML('beforeend', `
        <div class="modal-bg" id="globalCmdModal">
          <div class="glass modal-card" style="padding:14px;">
            <input id="globalCmdIn" class="in-field" placeholder="Buscar página, documentação, jogo ou ação... (ESC fecha)" />
            <div id="globalCmdList" style="display:flex;flex-direction:column;gap:6px;margin-top:10px;max-height:280px;overflow-y:auto;"></div>
          </div>
        </div>`);
    }
    const gCmdModal = document.getElementById('globalCmdModal');
    const gCmdIn = document.getElementById('globalCmdIn');
    const gCmdList = document.getElementById('globalCmdList');
    const CMDS = [
      { t: 'Início & Loja Oficial', k: 'Página', f: () => location.href = 'index.html' },
      { t: 'Documentação: Visão Geral & Arquitetura', k: 'Docs', f: () => location.href = 'docs.html#intro' },
      { t: 'Documentação: Velych AI, Voz Neural & Autopilot', k: 'Docs', f: () => location.href = 'docs.html#velych-ai' },
      { t: 'Documentação: Auto-Piano 61-Key & Música', k: 'Docs', f: () => location.href = 'docs.html#piano' },
      { t: 'Documentação: Detector de Admin / Staff', k: 'Docs', f: () => location.href = 'docs.html#staff' },
      { t: 'Documentação: Worker API & Segurança TLS', k: 'Docs', f: () => location.href = 'docs.html#api' },
      { t: 'Copiar Loadstring v3.0', k: 'Ação', f: () => copyText(LOADER, 'Loadstring v3.0 copiado!') },
      { t: 'Dashboard Privado na Nuvem', k: 'Conta', f: () => location.href = 'dashboard.html' },
      { t: 'Guia de Instalação (Solara, Wave, Delta, Codex)', k: 'Guia', f: () => location.href = 'instalar.html' },
      { t: 'Status & Latência ao Vivo', k: 'Infra', f: () => location.href = 'status.html' },
      { t: 'Estúdio Visual de Temas (VELYCH1)', k: 'Tema', f: () => location.href = 'tema.html' },
      { t: 'Console Administrativo (Dono)', k: 'Admin', f: () => location.href = 'admin.html' }
    ];
    function renderGlobalCmd() {
      const q = gCmdIn.value.trim().toLowerCase();
      gCmdList.innerHTML = '';
      CMDS.filter(c => !q || c.t.toLowerCase().includes(q) || c.k.toLowerCase().includes(q)).forEach(c => {
        const b = document.createElement('button');
        b.className = 'frost-row'; b.style.cursor = 'pointer'; b.style.width = '100%'; b.style.textAlign = 'left';
        b.innerHTML = `<span><b>${esc(c.t)}</b></span><span class="tag">${esc(c.k)}</span>`;
        b.onclick = () => { gCmdModal.classList.remove('open'); c.f(); };
        gCmdList.appendChild(b);
      });
    }
    function openGlobalCmd() { gCmdModal.classList.add('open'); gCmdIn.value = ''; renderGlobalCmd(); setTimeout(() => gCmdIn.focus(), 20); }
    document.getElementById('navCmdBtn')?.addEventListener('click', openGlobalCmd);
    gCmdIn?.addEventListener('input', renderGlobalCmd);
    gCmdModal?.addEventListener('click', e => { if (e.target === gCmdModal) gCmdModal.classList.remove('open'); });
    window.addEventListener('keydown', e => {
      if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') { e.preventDefault(); openGlobalCmd(); }
      if (e.key === 'Escape') document.querySelectorAll('.modal-bg.open').forEach(m => m.classList.remove('open'));
    });

    const mobBtn = document.getElementById('mobileMenuBtn');
    const mobDrawer = document.getElementById('mobileDrawer');
    if (mobBtn && mobDrawer) mobBtn.onclick = () => mobDrawer.classList.toggle('open');

    const fxBtn = document.getElementById('fxToggleBtn');
    if (fxBtn) {
      fxBtn.onclick = () => {
        particlesOn = !particlesOn;
        localStorage.setItem('th_fx', particlesOn ? '1' : '0');
        fxBtn.textContent = particlesOn ? 'Partículas: ON' : 'Partículas: OFF';
        toast(particlesOn ? 'Partículas ativadas' : 'Partículas desativadas');
      };
    }

    const langBtn = document.getElementById('langSwitchBtn');
    if (langBtn) {
      let curLang = 'PT';
      langBtn.onclick = () => {
        curLang = curLang === 'PT' ? 'EN' : 'PT';
        langBtn.textContent = curLang === 'PT' ? 'PT-BR ▾' : 'EN-US ▾';
        const navLabels = curLang === 'EN'
          ? ['Product', 'Docs', 'Install', 'Pricing', 'Community']
          : ['Produto', 'Documentação', 'Instalar', 'Planos', 'Comunidade'];
        document.querySelectorAll('.nav-menu > .nav-item > .nav-link').forEach((el, i) => {
          const hasChev = el.querySelector('.nav-chev');
          if (navLabels[i]) el.innerHTML = navLabels[i] + (hasChev ? ' <span class="nav-chev">▾</span>' : '');
        });
        const signB = document.getElementById('navSignBtn');
        if (signB && (signB.textContent === 'Entrar' || signB.textContent === 'Sign in')) {
          signB.textContent = curLang === 'EN' ? 'Sign in' : 'Entrar';
        }
        if (typeof window.onTempoLangChange === 'function') window.onTempoLangChange(curLang);
        toast(curLang === 'EN' ? 'Language: EN-US' : 'Idioma: PT-BR');
      };
    }

    initParticles();
    syncNavAuth();
  }

  return { API, LOADER, LOGO, esc, toast, copyText, getSession, setSession, syncNavAuth, renderChrome };
})();
