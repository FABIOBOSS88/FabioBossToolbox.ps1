if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$html = @'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Fabio Boss - Utilitários &amp; ISOs Windows</title>
  <style>
    :root {
      --bg-dark: #070913;
      --panel-glass: rgba(13, 17, 34, 0.84);
      --sidebar-glass: rgba(9, 12, 24, 0.92);
      --card-glass: rgba(22, 28, 54, 0.78);
      --card-hover: rgba(36, 46, 88, 0.92);
      --neon-cyan: #00f0ff;
      --neon-purple: #a855f7;
      --neon-pink: #ec4899;
      --neon-green: #10b981;
      --text-main: #f8fafc;
      --text-muted: #94a3b8;
      --border-neon: rgba(0, 240, 255, 0.25);
    }

    * { margin: 0; padding: 0; box-sizing: border-box; font-family: 'Segoe UI', system-ui, -apple-system, sans-serif; user-select: none; }
    body { background-color: var(--bg-dark); min-height: 100vh; display: flex; color: var(--text-main); overflow: hidden; position: relative; }

    .game-bg {
      position: fixed; inset: 0; z-index: 0;
      background:
        radial-gradient(circle at 18% 20%, rgba(168, 85, 247, 0.28) 0%, transparent 45%),
        radial-gradient(circle at 82% 80%, rgba(0, 240, 255, 0.22) 0%, transparent 45%),
        radial-gradient(circle at 50% 50%, #0d1226 0%, #05070e 100%);
      overflow: hidden;
    }

    .game-grid-floor {
      position: absolute; inset: -50%;
      background-image:
        linear-gradient(to right, rgba(0, 240, 255, 0.08) 1px, transparent 1px),
        linear-gradient(to bottom, rgba(168, 85, 247, 0.08) 1px, transparent 1px);
      background-size: 48px 48px;
      transform: perspective(500px) rotateX(55deg);
      animation: gridMove 14s linear infinite;
    }

    @keyframes gridMove {
      0% { transform: perspective(500px) rotateX(55deg) translateY(0); }
      100% { transform: perspective(500px) rotateX(55deg) translateY(48px); }
    }

    .scanlines {
      position: absolute; inset: 0;
      background: repeating-linear-gradient(to bottom, transparent 0px, transparent 3px, rgba(0, 0, 0, 0.18) 4px);
      pointer-events: none;
    }

    .app-window { position: relative; z-index: 1; width: 100%; height: 100vh; display: flex; backdrop-filter: blur(10px); }

    .sidebar {
      width: 255px; background: var(--sidebar-glass); border-right: 1px solid var(--border-neon);
      padding: 20px 14px; display: flex; flex-direction: column; justify-content: space-between;
      box-shadow: 6px 0 30px rgba(0, 0, 0, 0.6);
    }

    .brand { display: flex; align-items: center; gap: 12px; padding: 4px 8px 24px; border-bottom: 1px solid rgba(255, 255, 255, 0.07); margin-bottom: 18px; }
    .brand-icon {
      width: 40px; height: 40px; background: linear-gradient(135deg, var(--neon-cyan), var(--neon-purple));
      border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 20px;
      box-shadow: 0 0 18px rgba(0, 240, 255, 0.45); flex-shrink: 0;
    }
    .brand-text span {
      display: block; font-size: 17px; font-weight: 800; letter-spacing: 0.5px; text-transform: uppercase;
      background: linear-gradient(90deg, #ffffff, var(--neon-cyan)); -webkit-background-clip: text; -webkit-text-fill-color: transparent;
    }
    .brand-text small { font-size: 11px; color: var(--neon-purple); font-weight: 700; letter-spacing: 1px; text-transform: uppercase; }

    .nav-list { list-style: none; display: flex; flex-direction: column; gap: 6px; }
    .nav-item {
      display: flex; align-items: center; gap: 12px; padding: 12px 14px; border-radius: 8px;
      color: var(--text-muted); font-size: 13px; font-weight: 600; text-transform: uppercase;
      letter-spacing: 0.4px; cursor: pointer; border-left: 3px solid transparent; transition: all 0.2s;
    }
    .nav-item:hover { background: rgba(0, 240, 255, 0.08); color: #ffffff; transform: translateX(3px); }
    .nav-item.active {
      background: linear-gradient(90deg, rgba(0, 240, 255, 0.2), rgba(168, 85, 247, 0.15));
      color: #ffffff; border-left: 3px solid var(--neon-cyan); box-shadow: 0 0 20px rgba(0, 240, 255, 0.15);
    }

    .sidebar-footer { background: rgba(0, 240, 255, 0.05); border: 1px solid var(--border-neon); border-radius: 10px; padding: 12px; font-size: 11px; color: var(--text-muted); text-align: center; }
    .sidebar-footer strong { color: var(--neon-cyan); display: block; font-size: 12px; margin-bottom: 2px; letter-spacing: 0.5px; }

    .main-content { flex: 1; display: flex; flex-direction: column; padding: 20px 28px; overflow-y: auto; }
    .main-content::-webkit-scrollbar { width: 6px; }
    .main-content::-webkit-scrollbar-thumb { background: rgba(0, 240, 255, 0.3); border-radius: 4px; }

    .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
    .search-box { display: flex; align-items: center; background: rgba(13, 17, 34, 0.9); border: 1px solid var(--border-neon); border-radius: 10px; padding: 9px 14px; width: 440px; gap: 10px; }
    .search-box input { background: transparent; border: none; outline: none; color: var(--text-main); width: 100%; font-size: 13px; }

    .status-badge {
      font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.6px; padding: 6px 12px;
      border-radius: 6px; background: rgba(0, 240, 255, 0.18); color: #00f0ff; border: 1px solid rgba(0, 240, 255, 0.45);
    }

    .tab-view { display: none; animation: hudFade 0.22s ease; }
    .tab-view.active { display: block; }
    @keyframes hudFade { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: translateY(0); } }

    .page-header { display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 20px; }
    .page-header h1 { font-size: 26px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.6px; }
    .page-header p { color: var(--text-muted); font-size: 13px; margin-top: 3px; }

    .hero-banner {
      background: linear-gradient(125deg, rgba(88, 28, 135, 0.75) 0%, rgba(15, 23, 42, 0.9) 65%, rgba(6, 182, 212, 0.35) 100%);
      border: 1px solid rgba(0, 240, 255, 0.35); border-radius: 14px; padding: 20px 24px; margin-bottom: 20px;
      box-shadow: 0 10px 30px rgba(0, 0, 0, 0.45);
    }
    .hero-top { display: flex; align-items: center; gap: 18px; margin-bottom: 16px; }
    .hero-laptop {
      width: 58px; height: 44px; background: linear-gradient(135deg, var(--neon-cyan), var(--neon-purple));
      border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 22px; color: #05070e;
      box-shadow: 0 0 18px rgba(0, 240, 255, 0.4);
    }
    .hero-divider { width: 1px; height: 40px; background: rgba(255, 255, 255, 0.2); }
    .hero-info h2 { font-size: 19px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.5px; }
    .hero-info p { font-size: 13px; color: #cbd5e1; margin-top: 3px; }
    .hero-actions { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
    .hero-btn {
      background: rgba(9, 12, 24, 0.72); border: 1px solid rgba(0, 240, 255, 0.25); border-radius: 10px;
      padding: 14px 18px; display: flex; align-items: center; justify-content: space-between; color: var(--text-main); cursor: pointer; transition: all 0.2s;
    }
    .hero-btn:hover { background: rgba(0, 240, 255, 0.14); border-color: var(--neon-cyan); transform: translateY(-2px); box-shadow: 0 0 18px rgba(0, 240, 255, 0.2); }
    .hero-btn-left { display: flex; align-items: center; gap: 14px; text-align: left; }
    .icon-box {
      width: 40px; height: 40px; border-radius: 9px; background: rgba(0, 240, 255, 0.12); border: 1px solid rgba(0, 240, 255, 0.25);
      display: flex; align-items: center; justify-content: center; font-size: 18px; flex-shrink: 0;
    }
    .hero-btn-title { font-size: 14px; font-weight: 700; line-height: 1.25; }

    .tools-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }
    .tool-card {
      background: var(--card-glass); border: 1px solid rgba(255, 255, 255, 0.08); border-radius: 12px;
      padding: 16px; display: flex; align-items: center; justify-content: space-between; cursor: pointer; transition: all 0.2s;
    }
    .tool-card:hover { background: var(--card-hover); border-color: var(--neon-cyan); transform: translateY(-2px); box-shadow: 0 6px 20px rgba(0, 240, 255, 0.15); }
    .tool-left { display: flex; align-items: center; gap: 12px; }
    .tool-title { font-size: 14px; font-weight: 700; line-height: 1.3; }

    .btn-primary {
      background: linear-gradient(90deg, #0891b2, #7c3aed); color: white; border: 1px solid rgba(0, 240, 255, 0.4);
      padding: 10px 16px; border-radius: 8px; font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.4px;
      cursor: pointer; transition: all 0.2s; display: inline-flex; align-items: center; gap: 7px;
    }
    .btn-primary:hover { filter: brightness(1.15); box-shadow: 0 0 16px rgba(0, 240, 255, 0.35); }
    .btn-exec {
      background: linear-gradient(90deg, #059669, #10b981); color: white; border: none; padding: 10px 16px;
      border-radius: 8px; font-size: 12px; font-weight: 700; text-transform: uppercase; cursor: pointer; display: inline-flex; align-items: center; gap: 7px;
    }
    .btn-exec:hover { filter: brightness(1.12); }
    .btn-secondary {
      background: rgba(255, 255, 255, 0.08); color: var(--text-main); border: 1px solid rgba(255, 255, 255, 0.14);
      padding: 8px 13px; border-radius: 8px; font-size: 12px; font-weight: 600; cursor: pointer;
    }
    .btn-secondary:hover { background: rgba(255, 255, 255, 0.16); }
    .btn-danger {
      background: rgba(239, 68, 68, 0.18); color: #fca5a5; border: 1px solid rgba(239, 68, 68, 0.35);
      padding: 8px 11px; border-radius: 8px; font-size: 12px; font-weight: 600; cursor: pointer;
    }

    .iso-add-panel { background: var(--card-glass); border: 1px solid var(--border-neon); border-radius: 12px; padding: 16px; margin-bottom: 18px; }
    .iso-form-row { display: grid; grid-template-columns: 1.2fr 2fr auto auto; gap: 10px; align-items: center; }
    .gamer-input { background: rgba(7, 9, 19, 0.85); border: 1px solid rgba(255, 255, 255, 0.15); border-radius: 8px; padding: 10px 12px; color: #ffffff; font-size: 13px; outline: none; width: 100%; }
    .gamer-input:focus { border-color: var(--neon-cyan); }
    .iso-list { display: flex; flex-direction: column; gap: 10px; }
    .iso-item { background: var(--card-glass); border: 1px solid rgba(255, 255, 255, 0.1); border-radius: 12px; padding: 14px 18px; display: flex; align-items: center; justify-content: space-between; gap: 14px; }
    .iso-item-info h4 { font-size: 15px; font-weight: 700; color: #ffffff; }
    .iso-item-info p { font-size: 12px; color: var(--neon-cyan); font-family: Consolas, monospace; margin-top: 3px; word-break: break-all; }
    .iso-item-actions { display: flex; gap: 8px; flex-shrink: 0; }

    .tweak-list { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
    .tweak-item, .action-card { background: var(--card-glass); border: 1px solid rgba(255, 255, 255, 0.08); border-radius: 12px; padding: 14px 16px; display: flex; align-items: center; justify-content: space-between; gap: 12px; }
    .tweak-info h4, .action-card h4 { font-size: 14px; font-weight: 700; margin-bottom: 3px; }
    .tweak-info p, .action-card p { font-size: 12px; color: var(--text-muted); }
    .action-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
    .action-card-left { display: flex; align-items: center; gap: 12px; }

    .switch { position: relative; display: inline-block; width: 44px; height: 24px; flex-shrink: 0; }
    .switch input { opacity: 0; width: 0; height: 0; }
    .slider { position: absolute; cursor: pointer; inset: 0; background-color: #1e293b; transition: .3s; border-radius: 24px; }
    .slider:before { position: absolute; content: ""; height: 18px; width: 18px; left: 3px; bottom: 3px; background-color: white; transition: .3s; border-radius: 50%; }
    input:checked + .slider { background-color: var(--neon-cyan); }
    input:checked + .slider:before { transform: translateX(20px); background-color: #05070e; }

    .apps-categories { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14px; }
    .app-cat-card { background: var(--card-glass); border: 1px solid rgba(255, 255, 255, 0.08); border-radius: 12px; padding: 14px; }
    .app-cat-card h3 { font-size: 12px; text-transform: uppercase; letter-spacing: 0.6px; color: var(--neon-cyan); margin-bottom: 10px; padding-bottom: 6px; border-bottom: 1px solid rgba(255, 255, 255, 0.08); }
    .app-checkbox { display: flex; align-items: center; gap: 10px; padding: 6px; border-radius: 6px; cursor: pointer; font-size: 13px; }
    .app-checkbox:hover { background: rgba(0, 240, 255, 0.08); }
    .app-checkbox input { accent-color: var(--neon-cyan); width: 16px; height: 16px; }
  </style>
</head>
<body>

  <div class="game-bg">
    <div class="game-grid-floor"></div>
    <div class="scanlines"></div>
  </div>

  <div class="app-window">
    <aside class="sidebar">
      <div>
        <div class="brand">
          <div class="brand-icon">🎮</div>
          <div class="brand-text">
            <span>Fabio Boss</span>
            <small>Gamer &amp; Tech Edition</small>
          </div>
        </div>
        <ul class="nav-list">
          <li class="nav-item active" data-tab="visao-geral" onclick="switchTab('visao-geral')">🏠 Lobby / Início</li>
          <li class="nav-item" data-tab="sistemas" onclick="switchTab('sistemas')">💿 Minhas ISOs Windows</li>
          <li class="nav-item" data-tab="ajustes" onclick="switchTab('ajustes')">⚡ Otimização &amp; FPS</li>
          <li class="nav-item" data-tab="aplicativos" onclick="switchTab('aplicativos')">⊞ Instalar Programas</li>
          <li class="nav-item" data-tab="ferramentas" onclick="switchTab('ferramentas')">🔧 Reparo &amp; Limpeza</li>
          <li class="nav-item" data-tab="gerenciamento" onclick="switchTab('gerenciamento')">📚 Drivers &amp; Sistema</li>
        </ul>
      </div>
      <div class="sidebar-footer">
        <strong>Fabio Boss Toolbox</strong>
        Windows 10 &amp; 11 (x64)
      </div>
    </aside>

    <main class="main-content">
      <div class="top-bar">
        <div class="search-box">
          <span>🔍</span>
          <input type="text" id="searchInput" placeholder="Buscar ISOs, ajustes de FPS, programas ou ferramentas..." onkeyup="handleSearch()">
        </div>
        <div class="status-badge">● MODO DESKTOP ADMIN ATIVO</div>
      </div>

      <div id="tab-visao-geral" class="tab-view active">
        <div class="page-header">
          <div>
            <h1>Seu Windows, em um só lugar</h1>
            <p>Painel de controle gamer e técnico &bull; Fabio Boss</p>
          </div>
        </div>

        <section class="hero-banner">
          <div class="hero-top">
            <div class="hero-laptop">💿</div>
            <div class="hero-divider"></div>
            <div class="hero-info">
              <h2>Instalação Direta de Windows (Sem Site da Microsoft)</h2>
              <p>Selecione suas ISOs da sua pasta local, monte a imagem e rode o setup.exe direto</p>
            </div>
          </div>
          <div class="hero-actions">
            <button class="hero-btn" onclick="switchTab('sistemas')">
              <div class="hero-btn-left">
                <div class="icon-box">➕</div>
                <div class="hero-btn-title">Selecionar e Instalar<br>Minha ISO (.ISO)</div>
              </div>
              <span>›</span>
            </button>
            <button class="hero-btn" onclick="switchTab('sistemas')">
              <div class="hero-btn-left">
                <div class="icon-box">🔌</div>
                <div class="hero-btn-title">Gravar ISO no Pendrive<br>(Rufus / Ventoy)</div>
              </div>
              <span>›</span>
            </button>
          </div>
        </section>

        <section class="tools-grid">
          <div class="tool-card searchable" data-search="ajustes desempenho fps otimizacao" onclick="switchTab('ajustes')">
            <div class="tool-left"><div class="icon-box">⚡</div><div class="tool-title">Otimização &amp;<br>Desempenho FPS</div></div><span>›</span>
          </div>
          <div class="tool-card searchable" data-search="limpeza bloatware temp cache" onclick="switchTab('ferramentas')">
            <div class="tool-left"><div class="icon-box">🧹</div><div class="tool-title">Limpeza &amp;<br>Remover Bloatware</div></div><span>›</span>
          </div>
          <div class="tool-card searchable" data-search="drivers backup placa video" onclick="switchTab('gerenciamento')">
            <div class="tool-left"><div class="icon-box">📑</div><div class="tool-title">Backup &amp; Gestão<br>de Drivers</div></div><span>›</span>
          </div>
          <div class="tool-card searchable" data-search="microsoft office word excel" onclick="switchTab('aplicativos')">
            <div class="tool-left"><div class="icon-box">📄</div><div class="tool-title">Instalar<br>Microsoft Office</div></div><span>›</span>
          </div>
          <div class="tool-card searchable" data-search="traduzir windows idioma portugues" onclick="runPs('Traduzir Windows para PT-BR', 'Install-Language pt-BR -CopyToSettings; Set-WinSystemLocale -SystemLocale pt-BR; Set-WinUILanguageOverride -Language pt-BR')">
            <div class="tool-left"><div class="icon-box">🌐</div><div class="tool-title">Traduzir<br>o Windows</div></div><span>›</span>
          </div>
          <div class="tool-card searchable" data-search="instalar aplicativos programas winget" onclick="switchTab('aplicativos')">
            <div class="tool-left"><div class="icon-box">⬇️</div><div class="tool-title">Pacote de<br>Aplicativos</div></div><span>›</span>
          </div>
        </section>
      </div>

      <div id="tab-sistemas" class="tab-view">
        <div class="page-header">
          <div>
            <h1>Minhas ISOs &amp; Instalação Direta</h1>
            <p>Clique em "Procurar ISO" para selecionar o arquivo da sua pasta e iniciar a instalação</p>
          </div>
        </div>

        <div class="iso-add-panel">
          <div style="font-size:13px; font-weight:700; color:var(--neon-cyan); margin-bottom:10px; text-transform:uppercase;">
            ➕ Selecionar Instalador Windows (.ISO) da Minha Pasta
          </div>
          <div class="iso-form-row">
            <input type="text" id="isoNameInput" class="gamer-input" placeholder="Nome (preenchido automático ao escolher)">
            <input type="text" id="isoPathInput" class="gamer-input" placeholder="Caminho da ISO (clique em Procurar ISO)">
            <button class="btn-secondary" onclick="browseIsoFile()">📂 Procurar ISO</button>
            <button class="btn-primary" onclick="addIsoToList()">💾 Salvar na Lista</button>
          </div>
        </div>

        <div class="iso-list" id="isoListContainer"></div>

        <div style="margin-top:20px;">
          <div style="font-size:13px; font-weight:700; color:var(--text-muted); margin-bottom:10px; text-transform:uppercase;">Utilitários de Pendrive Bootável</div>
          <div class="action-grid">
            <div class="action-card">
              <div class="action-card-left"><div class="icon-box">🔌</div><div><h4>Instalar / Abrir Rufus</h4><p>Instala o Rufus via Winget para gravar ISOs no pendrive.</p></div></div>
              <button class="btn-primary" onclick="runPs('Instalar Rufus', 'winget install --id Rufus.Rufus -e --accept-package-agreements --accept-source-agreements')">Executar</button>
            </div>
            <div class="action-card">
              <div class="action-card-left"><div class="icon-box">📀</div><div><h4>Instalar / Abrir Ventoy</h4><p>Prepara um pendrive multiboot para várias ISOs juntas.</p></div></div>
              <button class="btn-primary" onclick="runPs('Instalar Ventoy', 'winget install --id Ventoy.Ventoy -e --accept-package-agreements --accept-source-agreements')">Executar</button>
            </div>
          </div>
        </div>
      </div>

      <div id="tab-ajustes" class="tab-view">
        <div class="page-header">
          <div>
            <h1>Otimização &amp; Desempenho FPS</h1>
            <p>Ative os ajustes desejados para reduzir latência e liberar memória RAM</p>
          </div>
          <button class="btn-primary" onclick="applyTweaks()">⚡ Aplicar Ajustes Marcados</button>
        </div>

        <div class="tweak-list">
          <div class="tweak-item searchable" data-search="telemetria privacidade">
            <div class="tweak-info"><h4>Desativar Telemetria do Windows</h4><p>Bloqueia coleta de diagnóstico em segundo plano.</p></div>
            <label class="switch"><input type="checkbox" class="tweak-check" checked data-cmd="Stop-Service DiagTrack -Force -ErrorAction SilentlyContinue; Set-Service DiagTrack -StartupType Disabled -ErrorAction SilentlyContinue; reg add 'HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection' /v AllowTelemetry /t REG_DWORD /d 0 /f"><span class="slider"></span></label>
          </div>
          <div class="tweak-item searchable" data-search="plano energia desempenho maximo fps">
            <div class="tweak-info"><h4>Ativar Plano de Desempenho Máximo</h4><p>Libera o perfil Ultimate Performance para resposta máxima da CPU.</p></div>
            <label class="switch"><input type="checkbox" class="tweak-check" checked data-cmd="powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61"><span class="slider"></span></label>
          </div>
          <div class="tweak-item searchable" data-search="xbox game bar dvr jogos fps">
            <div class="tweak-info"><h4>Desativar Xbox Game Bar e DVR</h4><p>Evita gravações em segundo plano que derrubam FPS.</p></div>
            <label class="switch"><input type="checkbox" class="tweak-check" checked data-cmd="reg add 'HKCU\System\GameConfigStore' /v GameDVR_Enabled /t REG_DWORD /d 0 /f"><span class="slider"></span></label>
          </div>
          <div class="tweak-item searchable" data-search="menu contexto classico windows 11">
            <div class="tweak-info"><h4>Menu de Contexto Clássico (Win 11)</h4><p>Restaura o menu completo do botão direito do mouse.</p></div>
            <label class="switch"><input type="checkbox" class="tweak-check" data-cmd="reg add 'HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' /f /ve"><span class="slider"></span></label>
          </div>
          <div class="tweak-item searchable" data-search="hibernacao espaco ssd">
            <div class="tweak-info"><h4>Desativar Hibernação (Liberar SSD)</h4><p>Remove o arquivo hiberfil.sys e libera gigabytes no disco C:.</p></div>
            <label class="switch"><input type="checkbox" class="tweak-check" data-cmd="powercfg -h off"><span class="slider"></span></label>
          </div>
          <div class="tweak-item searchable" data-search="aplicativos segundo plano ram">
            <div class="tweak-info"><h4>Bloquear Apps em Segundo Plano</h4><p>Impede que apps da Microsoft Store consumam memória RAM oculta.</p></div>
            <label class="switch"><input type="checkbox" class="tweak-check" checked data-cmd="reg add 'HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' /v GlobalUserDisabled /t REG_DWORD /d 1 /f"><span class="slider"></span></label>
          </div>
        </div>
      </div>

      <div id="tab-aplicativos" class="tab-view">
        <div class="page-header">
          <div>
            <h1>Instalar Programas (Winget)</h1>
            <p>Marque os aplicativos e instale tudo silenciosamente com um clique</p>
          </div>
          <div style="display:flex; gap:10px;">
            <button class="btn-secondary" onclick="clearApps()">Limpar</button>
            <button class="btn-primary" id="installAppsBtn" onclick="installApps()">⬇️ Instalar (0)</button>
          </div>
        </div>

        <div class="apps-categories">
          <div class="app-cat-card">
            <h3>🌐 Navegadores</h3>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Google.Chrome" onchange="updateAppCount()"> Google Chrome</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Mozilla.Firefox" onchange="updateAppCount()"> Mozilla Firefox</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Brave.Brave" onchange="updateAppCount()"> Brave Browser</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Opera.OperaGX" onchange="updateAppCount()"> Opera GX</label>
          </div>
          <div class="app-cat-card">
            <h3>🎮 Jogos &amp; Runtimes</h3>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Valve.Steam" onchange="updateAppCount()"> Steam</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="EpicGames.EpicGamesLauncher" onchange="updateAppCount()"> Epic Games Launcher</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Microsoft.VCRedist.2015+.x64" onchange="updateAppCount()"> Visual C++ Redistributable</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Microsoft.DirectX" onchange="updateAppCount()"> DirectX Runtime</label>
          </div>
          <div class="app-cat-card">
            <h3>🛠 Utilitários</h3>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="7zip.7zip" onchange="updateAppCount()"> 7-Zip</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="RARLab.WinRAR" onchange="updateAppCount()"> WinRAR</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Discord.Discord" onchange="updateAppCount()"> Discord</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="VideoLAN.VLC" onchange="updateAppCount()"> VLC Media Player</label>
          </div>
          <div class="app-cat-card">
            <h3>📄 Office &amp; PDF</h3>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Microsoft.Office" onchange="updateAppCount()"> Microsoft 365 / Office</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="TheDocumentFoundation.LibreOffice" onchange="updateAppCount()"> LibreOffice</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Adobe.Acrobat.Reader.64-bit" onchange="updateAppCount()"> Adobe Acrobat Reader</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="Notepad++.Notepad++" onchange="updateAppCount()"> Notepad++</label>
          </div>
          <div class="app-cat-card">
            <h3>💻 Diagnóstico Hardware</h3>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="CPUID.CPU-Z" onchange="updateAppCount()"> CPU-Z</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="TechPowerUp.GPU-Z" onchange="updateAppCount()"> GPU-Z</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="CrystalDewWorld.CrystalDiskInfo" onchange="updateAppCount()"> CrystalDiskInfo</label>
            <label class="app-checkbox"><input type="checkbox" class="app-check" value="OBSProject.OBSStudio" onchange="updateAppCount()"> OBS Studio</label>
          </div>
        </div>
      </div>

      <div id="tab-ferramentas" class="tab-view">
        <div class="page-header">
          <div>
            <h1>Reparo &amp; Limpeza Profunda</h1>
            <p>Manutenção rápida do sistema operacional e conexão de rede</p>
          </div>
        </div>
        <div class="action-grid">
          <div class="action-card searchable" data-search="limpeza arquivos temporarios temp">
            <div class="action-card-left"><div class="icon-box">🧹</div><div><h4>Limpeza de Arquivos Temporários</h4><p>Remove arquivos de Temp, %Temp% e Prefetch.</p></div></div>
            <button class="btn-primary" onclick="runPs('Limpeza Temporários', 'Remove-Item -Path $env:TEMP\\* -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item -Path C:\\Windows\\Temp\\* -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item -Path C:\\Windows\\Prefetch\\* -Recurse -Force -ErrorAction SilentlyContinue; Write-Host Limpeza Concluida! -ForegroundColor Green')">Executar</button>
          </div>
          <div class="action-card searchable" data-search="reparar sistema sfc dism">
            <div class="action-card-left"><div class="icon-box">🩺</div><div><h4>Reparar Sistema (SFC + DISM)</h4><p>Corrige arquivos corrompidos do Windows.</p></div></div>
            <button class="btn-primary" onclick="runPs('Reparar Sistema', 'sfc /scannow; DISM /Online /Cleanup-Image /RestoreHealth')">Executar</button>
          </div>
          <div class="action-card searchable" data-search="resetar rede dns ping">
            <div class="action-card-left"><div class="icon-box">🌐</div><div><h4>Resetar Rede e DNS (Melhorar Ping)</h4><p>Limpa cache DNS e reinicia Winsock/IP.</p></div></div>
            <button class="btn-primary" onclick="runPs('Resetar Rede e DNS', 'ipconfig /flushdns; netsh winsock reset; netsh int ip reset')">Executar</button>
          </div>
          <div class="action-card searchable" data-search="remover bloatware apps">
            <div class="action-card-left"><div class="icon-box">🗑</div><div><h4>Remover Bloatware Padrão</h4><p>Desinstala apps pré-instalados desnecessários.</p></div></div>
            <button class="btn-primary" onclick="runPs('Remover Bloatware', 'Get-AppxPackage *3dbuilder* | Remove-AppxPackage; Get-AppxPackage *bing* | Remove-AppxPackage; Get-AppxPackage *zune* | Remove-AppxPackage; Write-Host Bloatware Removido! -ForegroundColor Green')">Executar</button>
          </div>
        </div>
      </div>

      <div id="tab-gerenciamento" class="tab-view">
        <div class="page-header">
          <div>
            <h1>Drivers &amp; Ferramentas do Sistema</h1>
            <p>Gerenciamento de hardware e backup antes de formatar</p>
          </div>
        </div>
        <div class="action-grid">
          <div class="action-card searchable" data-search="backup drivers">
            <div class="action-card-left"><div class="icon-box">📦</div><div><h4>Backup Completo de Drivers</h4><p>Salva todos os drivers instalados em C:\DriversBackup.</p></div></div>
            <button class="btn-primary" onclick="runPs('Backup de Drivers', 'New-Item -ItemType Directory -Force -Path C:\\DriversBackup | Out-Null; dism /online /export-driver /destination:C:\\DriversBackup')">Executar</button>
          </div>
          <div class="action-card searchable" data-search="gerenciador dispositivos">
            <div class="action-card-left"><div class="icon-box">🔌</div><div><h4>Gerenciador de Dispositivos</h4><p>Abre o painel de drivers e hardware.</p></div></div>
            <button class="btn-secondary" onclick="runPs('Gerenciador de Dispositivos', 'Start-Process devmgmt.msc')">Abrir</button>
          </div>
        </div>
      </div>
    </main>
  </div>

  <script>
    let savedIsos = JSON.parse(localStorage.getItem('fabio_boss_isos') || '[]');

    function switchTab(tabId) {
      document.querySelectorAll('.tab-view').forEach(t => t.classList.remove('active'));
      document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
      document.getElementById('tab-' + tabId).classList.add('active');
      document.querySelector(`.nav-item[data-tab="${tabId}"]`).classList.add('active');
    }

    function runPs(title, psCommand) {
      window.chrome.webview.postMessage(JSON.stringify({ type: 'run_ps', title: title, cmd: psCommand }));
    }

    function browseIsoFile() {
      window.chrome.webview.postMessage(JSON.stringify({ type: 'browse_iso' }));
    }

    function addIsoToList() {
      const nameInput = document.getElementById('isoNameInput');
      const pathInput = document.getElementById('isoPathInput');
      const path = pathInput.value.trim();
      if (!path) { alert('Clique em "Procurar ISO" para escolher um arquivo .iso da sua pasta primeiro.'); return; }
      const name = nameInput.value.trim() || path.split('\\').pop().replace(/\.iso$/i, '');
      savedIsos.push({ name: name, path: path });
      localStorage.setItem('fabio_boss_isos', JSON.stringify(savedIsos));
      nameInput.value = '';
      pathInput.value = '';
      renderIsoList();
    }

    function removeIso(index) {
      savedIsos.splice(index, 1);
      localStorage.setItem('fabio_boss_isos', JSON.stringify(savedIsos));
      renderIsoList();
    }

    function installIso(path) {
      const ps = `$iso = Mount-DiskImage -ImagePath '${path}' -PassThru; $drive = ($iso | Get-Volume).DriveLetter; Write-Host "Iniciando Setup da unidade \${drive}:..." -ForegroundColor Cyan; Start-Process "\${drive}:\\setup.exe"`;
      runPs('Instalar Windows ISO', ps);
    }

    function renderIsoList() {
      const container = document.getElementById('isoListContainer');
      if (savedIsos.length === 0) {
        container.innerHTML = '<div style="text-align:center; padding:24px; color:#94a3b8; background:rgba(22,28,54,0.4); border-radius:12px; border:1px dashed rgba(0,240,255,0.2);">Nenhuma ISO cadastrada ainda. Clique em <b>"📂 Procurar ISO"</b> acima para selecionar da sua pasta.</div>';
        return;
      }
      container.innerHTML = savedIsos.map((iso, i) => `
        <div class="iso-item">
          <div class="iso-item-info">
            <h4>💿 ${iso.name}</h4>
            <p>${iso.path}</p>
          </div>
          <div class="iso-item-actions">
            <button class="btn-exec" onclick="installIso('${iso.path.replace(/\\/g, '\\\\')}')">▶ Instalar Agora</button>
            <button class="btn-danger" onclick="removeIso(${i})">🗑</button>
          </div>
        </div>
      `).join('');
    }

    function applyTweaks() {
      const cmds = Array.from(document.querySelectorAll('.tweak-check:checked')).map(c => c.dataset.cmd);
      if (cmds.length === 0) { alert('Marque pelo menos um ajuste.'); return; }
      runPs('Otimização & FPS', cmds.join('; ') + '; Write-Host "Ajustes de FPS aplicados com sucesso!" -ForegroundColor Green');
    }

    function updateAppCount() {
      const count = document.querySelectorAll('.app-check:checked').length;
      document.getElementById('installAppsBtn').textContent = `⬇️ Instalar (${count})`;
    }

    function clearApps() {
      document.querySelectorAll('.app-check').forEach(c => c.checked = false);
      updateAppCount();
    }

    function installApps() {
      const apps = Array.from(document.querySelectorAll('.app-check:checked')).map(c => c.value);
      if (apps.length === 0) { alert('Selecione pelo menos um programa.'); return; }
      const cmds = apps.map(id => `winget install --id ${id} -e --accept-package-agreements --accept-source-agreements`).join('; ');
      runPs('Instalar Programas', cmds);
    }

    function handleSearch() {
      const q = document.getElementById('searchInput').value.toLowerCase();
      document.querySelectorAll('.searchable').forEach(el => {
        const text = (el.innerText + ' ' + (el.dataset.search || '')).toLowerCase();
        el.style.display = text.includes(q) ? '' : 'none';
      });
    }

    renderIsoList();
  </script>
</body>
</html>
'@

$form = New-Object System.Windows.Forms.Form
$form.Text = "Fabio Boss Toolbox - Gamer & Tech Edition"
$form.Size = New-Object System.Drawing.Size(1320, 780)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(7, 9, 19)

$edgePath = "${env:ProgramFiles(x86)}\Microsoft\EdgeWebView\Application"
$dll = Get-ChildItem -Path $edgePath -Filter "Microsoft.Web.WebView2.WinForms.dll" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if ($dll) {
    Add-Type -Path $dll.FullName
    $webview = New-Object Microsoft.Web.WebView2.WinForms.WebView2
    $webview.Dock = "Fill"
    $form.Controls.Add($webview)

    $webview.add_CoreWebView2InitializationCompleted({
        $webview.NavigateToString($html)

        $webview.add_WebMessageReceived({
            param($sender, $args)
            $msg = $args.TryGetWebMessageAsString() | ConvertFrom-Json

            if ($msg.type -eq "browse_iso") {
                $dialog = New-Object System.Windows.Forms.OpenFileDialog
                $dialog.Filter = "Arquivos ISO (*.iso)|*.iso"
                $dialog.Title = "Selecione a imagem ISO do Windows da sua pasta"
                if ($dialog.ShowDialog() -eq "OK") {
                    $escapedPath = $dialog.FileName.Replace("\", "\\")
                    $fileName = [System.IO.Path]::GetFileNameWithoutExtension($dialog.FileName).Replace("'", "\'")
                    $webview.ExecuteScriptAsync("document.getElementById('isoPathInput').value = '$escapedPath'; if(!document.getElementById('isoNameInput').value){ document.getElementById('isoNameInput').value = '$fileName'; }")
                }
            }
            elseif ($msg.type -eq "run_ps") {
                $encodedCmd = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($msg.cmd))
                Start-Process powershell.exe -ArgumentList "-NoExit -ExecutionPolicy Bypass -EncodedCommand $encodedCmd" -Verb RunAs
            }
        })
    })

    $webview.EnsureCoreWebView2Async($null)
} else {
    [System.Windows.Forms.MessageBox]::Show("Edge WebView2 não encontrado. Instale o WebView2 Runtime da Microsoft.", "Aviso")
}

[void]$form.ShowDialog()
