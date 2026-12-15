-- VELYCH // Core/I18n.lua
-- Motor global de traducao PT-BR <-> EN-US (traduz 100% da interface em tempo real, sem perda).
return function()
    local I18n = {}
    I18n.Lang = "PT-BR"

    local EN_EXACT = {
        -- Sidebar & Tabs
        ["Principal"] = "Home",
        ["Painel Bento"] = "Bento Panel",
        ["Essenciais"] = "Essentials",
        ["Presets & Slots"] = "Presets & Slots",
        ["Perfil & Historico"] = "Profile & History",
        ["Visuais"] = "Visuals",
        ["Movimento"] = "Movement",
        ["Player"] = "Player",
        ["Mundo"] = "World",
        ["Teleporte"] = "Teleport",
        ["Midia & Piano"] = "Media & Piano",
        ["Scripts & Social"] = "Scripts & Social",
        ["IA Velych"] = "Velych AI",
        ["Config"] = "Settings",
        ["Configuracoes"] = "Settings",
        ["Configuracoes Rapidas"] = "Quick Settings",
        ["Misc & Player"] = "Misc & Player",
        ["Scripts & IA"] = "Scripts & AI",
        ["Partituras"] = "Sheets",
        ["Custom & Gravador"] = "Custom & Recorder",
        ["Conversa"] = "Chat",
        ["Executor Lua"] = "Lua Executor",
        ["ATALHOS RAPIDOS"] = "QUICK SHORTCUTS",

        -- Bento & Features
        ["Mostra jogadores"] = "Show players",
        ["Caixas ao redor"] = "Boxes around players",
        ["Linhas para jogadores"] = "Lines to players",
        ["Nome Tags"] = "Name Tags",
        ["Mostra nomes e distancia"] = "Show names and distance",
        ["Destaca itens no mapa"] = "Highlight map items",
        ["Velocidade aumentada"] = "Increased speed",
        ["Fly Livre"] = "Free Fly",
        ["Voe livremente (F7)"] = "Fly freely (F7)",
        ["Atravessar paredes"] = "Walk through walls",
        ["Stamina infinita"] = "Infinite stamina",
        ["Pular no ar"] = "Jump in mid-air",
        ["Evita desconexao"] = "Prevent AFK kick",
        ["Cliques automaticos (F6)"] = "Auto clicks (F6)",
        ["Cone luminoso RGB"] = "RGB glowing cone",
        ["Destravar Mouse"] = "Unlock Mouse",
        ["Ponteiro livre 1a pessoa"] = "Free cursor in 1st person",
        ["Otimizar FPS agora"] = "Optimize FPS now",
        ["Salvar Posicao"] = "Save Position",
        ["Marca sua base atual"] = "Mark current base",
        ["Volta para posicao salva"] = "Return to saved position",
        ["Teleporte Completo"] = "Full Teleport",
        ["Jogadores e waypoints"] = "Players and waypoints",
        ["Modulo do Jogo"] = "Game Module",
        ["Assistente inteligente"] = "Smart assistant",
        ["Executar scripts custom"] = "Run custom scripts",
        ["Auto-Piano 61 teclas"] = "61-Key Auto-Piano",
        ["Desligar Tudo"] = "Disable All",
        ["Reset geral dos modulos"] = "Reset all modules",
        ["Reexecuta apos hop"] = "Re-run after server hop",
        ["Modo Streamer"] = "Streamer Mode",
        ["Oculta seu nick"] = "Hide your username",
        ["Modo Farm"] = "Farm Mode",
        ["Temas, teclas e nuvem"] = "Themes, keys & cloud",

        -- Buttons
        ["Abrir"] = "Open",
        ["Aplicar"] = "Apply",
        ["Definir"] = "Set",
        ["Teleportar"] = "Teleport",
        ["Ativar"] = "Enable",
        ["Enviar"] = "Send",
        ["Entrar"] = "Sign In",
        ["ENTRAR NO PAINEL"] = "ENTER PANEL",
        ["Entrar com Discord"] = "Join Discord",
        ["Lembrar-me"] = "Remember me",
        ["Salvar credenciais"] = "Save credentials",
        ["Usuario ou E-mail"] = "Username or Email",
        ["Senha"] = "Password",
        ["Esqueceu a senha?"] = "Forgot password?",
        ["Chave de Acesso / Key"] = "Access Key",
        ["Buscar (Ctrl+K)..."] = "Search (Ctrl+K)...",
        ["Pergunte ou controle seu personagem..."] = "Ask or control your character...",

        -- Piano & Categories
        ["Melancólicas"] = "Melancholic",
        ["Nostálgicas"] = "Nostalgic",
        ["Anime & Jogos"] = "Anime & Games",
        ["Clássicas"] = "Classical",
        ["Pop & Rock"] = "Pop & Rock",
        ["Natal"] = "Christmas",
        ["Pause / Retomar Piano"] = "Pause / Resume Piano",
        ["Parar Piano Agora"] = "Stop Piano Now",
        ["Tocar Aleatoria (Shuffle)"] = "Play Random (Shuffle)",
        ["Recarregar Musicas da Nuvem"] = "Reload Cloud Songs",
        ["Velocidade de Reproducao"] = "Playback Speed",
        ["Transposicao (Semitons)"] = "Transpose (Semitones)",
        ["Humanizador (Toque Natural)"] = "Humanizer (Natural Feel)",
        ["Auto-Sustain (Pedal Space)"] = "Auto-Sustain (Space Pedal)",
        ["Atualizar"] = "Refresh",
        ["Menu carregado com sucesso!"] = "Menu loaded successfully!",
    }

    local EN_PATTERNS = {
        { "Injetado com sucesso", "Injected successfully" },
        { "Conexao Estavel", "Stable Connection" },
        { "Servidor: Online", "Server: Online" },
        { "Latencia:", "Latency:" },
        { "Menu Aberto", "Menu Open" },
        { "Clique p/ Abrir", "Click to Open" },
        { "Plano:", "Plan:" },
        { "Jogo Detectado", "Game Detected" },
        { "Pronto", "Ready" },
        { "Idioma: PT%-BR", "Language: EN-US" },
    }

    function I18n.t(str)
        if type(str) ~= "string" or str == "" then return str end
        if I18n.Lang ~= "EN-US" then return str end
        if EN_EXACT[str] then return EN_EXACT[str] end
        local out = str
        for _, pair in ipairs(EN_PATTERNS) do
            out = out:gsub(pair[1], pair[2])
        end
        return out
    end

    local function applyObj(obj)
        if not obj then return end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local orig = obj:GetAttribute("_OrigPT")
            if not orig then
                orig = obj.Text
                obj:SetAttribute("_OrigPT", orig)
            end
            obj.Text = (I18n.Lang == "EN-US") and I18n.t(orig) or orig
        elseif obj:IsA("TextBox") then
            local origP = obj:GetAttribute("_OrigPT_PH")
            if not origP then
                origP = obj.PlaceholderText
                obj:SetAttribute("_OrigPT_PH", origP)
            end
            obj.PlaceholderText = (I18n.Lang == "EN-US") and I18n.t(origP) or origP
        end
    end

    function I18n.applyToTree(root)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            pcall(applyObj, d)
        end
    end

    function I18n.attach(root)
        if not root then return end
        I18n.applyToTree(root)
        return root.DescendantAdded:Connect(function(d)
            if I18n.Lang == "EN-US" then
                task.defer(function() pcall(applyObj, d) end)
            end
        end)
    end

    function I18n.setLang(lang, root)
        I18n.Lang = (lang == "EN-US") and "EN-US" or "PT-BR"
        if root then I18n.applyToTree(root) end
    end

    return I18n
end
