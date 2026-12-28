-- VELYCH // UI/Pages/PrimaryPages.lua
-- Constroi as categorias: Principal, Jogo Atual, Visuais e Movimento (sem duplicacao de logica).
return function(S)
    local Pages = {}
    local Util = S.Util
    local UI = S.UI
    local visuals = S.Visuals
    local universal = S.Universal
    local profiles = S.Profiles
    local auth = S.Auth
    local stats = S.Stats
    local notify = S.Notify

    -- =========================================================
    -- 1. PRINCIPAL (Visao Geral, Essenciais, Presets, Slots, Conquistas)
    -- =========================================================
    function Pages.buildPrincipal(page)
        local subs = UI.createSubTabs(page, { "Painel Bento", "Essenciais", "Presets & Slots", "Perfil & Historico", "Ascended", "Ascended PRO" })
        local pOver, pEss, pPre, pHist = subs["Painel Bento"], subs["Essenciais"], subs["Presets & Slots"], subs["Perfil & Historico"]
        local pAsc = subs["Ascended"]
        local pAscPro = subs["Ascended PRO"]

        local lvl, curXp, maxXp = stats and stats:getLevel() or 1, 0, 100
        local displayUser = S.GetDisplayUser()

        -- =========================================================
        -- BENTO GRID 3 COLUNAS (ESTILO VELYCH ENTERPRISE)
        -- =========================================================
        local PAL = {
            Card    = Color3.fromRGB(20, 19, 36),
            Input   = Color3.fromRGB(28, 26, 50),
            Border  = Color3.fromRGB(64, 54, 106),
            Accent  = Color3.fromRGB(139, 92, 246),
            Glow    = Color3.fromRGB(192, 132, 252),
            Text    = Color3.fromRGB(244, 245, 255),
            Sub     = Color3.fromRGB(148, 152, 186),
            Online  = Color3.fromRGB(52, 211, 153),
        }

        local gridWrap = Instance.new("Frame")
        gridWrap.Name = "VelychBentoGrid"
        gridWrap.Size = UDim2.new(1, 0, 0, 444)
        gridWrap.BackgroundTransparency = 1
        gridWrap.ZIndex = 8
        gridWrap.Parent = pOver

        local gridLay = Instance.new("UIGridLayout")
        gridLay.CellSize = UDim2.new(0.326, 0, 0, 214)
        gridLay.CellPadding = UDim2.new(0.011, 0, 0, 10)
        gridLay.SortOrder = Enum.SortOrder.LayoutOrder
        gridLay.Parent = gridWrap

        local function mkBentoCard(order, title)
            local card = Instance.new("Frame")
            card.LayoutOrder = order
            card.BackgroundColor3 = PAL.Card
            card.BackgroundTransparency = 0.08
            card.ClipsDescendants = true
            card.ZIndex = 9
            card.Parent = gridWrap
            Util.corner(card, 11)
            Util.stroke(card, PAL.Border, 1.1, 0.25)

            local topBar = Instance.new("Frame")
            topBar.Size = UDim2.new(1, 0, 0, 2)
            topBar.BackgroundColor3 = PAL.Accent
            topBar.BorderSizePixel = 0
            topBar.ZIndex = 10
            topBar.Parent = card

            local hdr = Instance.new("TextLabel")
            hdr.Size = UDim2.new(1, -20, 0, 24)
            hdr.Position = UDim2.new(0, 10, 0, 6)
            hdr.BackgroundTransparency = 1
            hdr.Text = title
            hdr.Font = Enum.Font.GothamBlack
            hdr.TextSize = 12
            hdr.TextColor3 = PAL.Text
            hdr.TextXAlignment = Enum.TextXAlignment.Left
            hdr.ZIndex = 10
            hdr.Parent = card

            local div = Instance.new("Frame")
            div.Size = UDim2.new(1, -20, 0, 1)
            div.Position = UDim2.new(0, 10, 0, 31)
            div.BackgroundColor3 = PAL.Border
            div.BackgroundTransparency = 0.45
            div.BorderSizePixel = 0
            div.ZIndex = 10
            div.Parent = card

            local body = Instance.new("Frame")
            body.Size = UDim2.new(1, -20, 1, -38)
            body.Position = UDim2.new(0, 10, 0, 36)
            body.BackgroundTransparency = 1
            body.ZIndex = 10
            body.Parent = card
            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 6)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            lay.Parent = body
            return body
        end

        local function addMiniToggle(parent, title, sub, initVal, cb)
            local state = (initVal == true)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundTransparency = 1
            row.ZIndex = 11
            row.Parent = parent

            local t1 = Instance.new("TextLabel")
            t1.Size = UDim2.new(1, -44, 0, 14)
            t1.BackgroundTransparency = 1
            t1.Text = title
            t1.Font = Enum.Font.GothamBold
            t1.TextSize = 10
            t1.TextColor3 = PAL.Text
            t1.TextXAlignment = Enum.TextXAlignment.Left
            t1.TextTruncate = Enum.TextTruncate.AtEnd
            t1.ZIndex = 11
            t1.Parent = row

            local t2 = Instance.new("TextLabel")
            t2.Size = UDim2.new(1, -44, 0, 11)
            t2.Position = UDim2.new(0, 0, 0, 14)
            t2.BackgroundTransparency = 1
            t2.Text = sub
            t2.Font = Enum.Font.Gotham
            t2.TextSize = 8
            t2.TextColor3 = PAL.Sub
            t2.TextXAlignment = Enum.TextXAlignment.Left
            t2.TextTruncate = Enum.TextTruncate.AtEnd
            t2.ZIndex = 11
            t2.Parent = row

            local sw = Instance.new("TextButton")
            sw.Size = UDim2.new(0, 34, 0, 18)
            sw.Position = UDim2.new(1, -34, 0.5, -9)
            sw.BackgroundColor3 = state and PAL.Accent or PAL.Input
            sw.Text = ""
            sw.AutoButtonColor = false
            sw.ZIndex = 12
            sw.Parent = row
            Util.corner(sw, 9)
            Util.stroke(sw, state and PAL.Glow or PAL.Border, 1, 0.30)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 12, 0, 12)
            knob.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
            knob.BackgroundColor3 = PAL.Text
            knob.BorderSizePixel = 0
            knob.ZIndex = 13
            knob.Parent = sw
            Util.corner(knob, 6)

            sw.MouseButton1Click:Connect(function()
                state = not state
                Util.tween(sw, 0.14, { BackgroundColor3 = state and PAL.Accent or PAL.Input })
                Util.tween(knob, 0.14, { Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) })
                if cb then pcall(cb, state) end
            end)
        end

        local function addMiniBtn(parent, title, sub, btnTxt, cb)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 28)
            row.BackgroundTransparency = 1
            row.ZIndex = 11
            row.Parent = parent

            local t1 = Instance.new("TextLabel")
            t1.Size = UDim2.new(1, -68, 0, 14)
            t1.BackgroundTransparency = 1
            t1.Text = title
            t1.Font = Enum.Font.GothamBold
            t1.TextSize = 10
            t1.TextColor3 = PAL.Text
            t1.TextXAlignment = Enum.TextXAlignment.Left
            t1.TextTruncate = Enum.TextTruncate.AtEnd
            t1.ZIndex = 11
            t1.Parent = row

            local t2 = Instance.new("TextLabel")
            t2.Size = UDim2.new(1, -68, 0, 11)
            t2.Position = UDim2.new(0, 0, 0, 14)
            t2.BackgroundTransparency = 1
            t2.Text = sub
            t2.Font = Enum.Font.Gotham
            t2.TextSize = 8
            t2.TextColor3 = PAL.Sub
            t2.TextXAlignment = Enum.TextXAlignment.Left
            t2.TextTruncate = Enum.TextTruncate.AtEnd
            t2.ZIndex = 11
            t2.Parent = row

            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, 62, 0, 22)
            b.Position = UDim2.new(1, -62, 0.5, -11)
            b.BackgroundColor3 = PAL.Accent
            b.Text = btnTxt
            b.Font = Enum.Font.GothamBold
            b.TextSize = 9
            b.TextColor3 = PAL.Text
            b.AutoButtonColor = false
            b.ZIndex = 12
            b.Parent = row
            Util.corner(b, 6)
            b.MouseButton1Click:Connect(function()
                if cb then pcall(cb) end
            end)
        end

        -- CARD 1: VISUAIS
        local cVis = mkBentoCard(1, "Visuais")
        addMiniToggle(cVis, "ESP Players", "Mostra jogadores", visuals.cfg.enabled, function(v)
            visuals.cfg.enabled = v
        end)
        addMiniToggle(cVis, "ESP Boxes", "Caixas ao redor", visuals.cfg.box, function(v)
            visuals.cfg.box = v
            if v then visuals.cfg.enabled = true end
        end)
        addMiniToggle(cVis, "ESP Tracers", "Linhas para jogadores", visuals.cfg.tracers, function(v)
            visuals.cfg.tracers = v
            if v then visuals.cfg.enabled = true end
        end)
        addMiniToggle(cVis, "Nome Tags", "Mostra nomes e distancia", visuals.cfg.name, function(v)
            visuals.cfg.name = v
            if v then visuals.cfg.enabled = true end
        end)
        addMiniToggle(cVis, "Highlight Items", "Destaca itens no mapa", visuals.cfg.itemRadar, function(v)
            visuals:setItemRadar(v)
        end)

        -- CARD 2: MOVIMENTO
        local cMov = mkBentoCard(2, "Movimento")
        addMiniToggle(cMov, "Speed Boost", "Velocidade aumentada", universal.lockSpeed, function(v)
            universal.walkSpeed = v and math.max(universal.walkSpeed or 16, 48) or 16
            universal.lockSpeed = v
        end)
        addMiniToggle(cMov, "Fly Livre", "Voe livremente (F7)", universal.fly, function(v)
            universal:setFly(v)
        end)
        addMiniToggle(cMov, "Noclip", "Atravessar paredes", universal.noclip, function(v)
            universal:setNoclip(v)
        end)
        addMiniToggle(cMov, "Auto Sprint", "Stamina infinita", universal.autoSprint, function(v)
            universal:setAutoSprint(v)
        end)
        addMiniToggle(cMov, "Infinite Jump", "Pular no ar", universal.infJump, function(v)
            universal.infJump = v
        end)

        -- CARD 3: MISC & PLAYER
        local cMisc = mkBentoCard(3, "Misc & Player")
        addMiniToggle(cMisc, "Anti AFK", "Evita desconexao", universal.antiAfk, function(v)
            universal.antiAfk = v
        end)
        addMiniToggle(cMisc, "Auto Clicker", "Cliques automaticos (F6)", universal.autoClick, function(v)
            universal:setAutoClick(v)
        end)
        addMiniToggle(cMisc, "China Hat 3D", "Cone luminoso RGB", visuals.cfg.chinaHat, function(v)
            visuals.cfg.chinaHat = v
        end)
        addMiniToggle(cMisc, "Destravar Mouse", "Ponteiro livre 1a pessoa", S.GetUnlockMouse(), function(v)
            S.SetUnlockMouse(v)
        end)
        addMiniToggle(cMisc, "Hit Kill [BETA]", "Envia sinal ao RemoteEvent do jogo", false, function(v)
            local rs = game:GetService("ReplicatedStorage")
            local folder = rs:FindFirstChild("VelychEvents")
            local ev = folder and folder:FindFirstChild("ToggleBetaHitKill")
            if ev and ev:IsA("RemoteEvent") then
                pcall(function() ev:FireServer(v) end)
                notify("Hit Kill [BETA]", v and "Ativado (sinal enviado ao servidor)." or "Desativado.", "ok")
            else
                notify("Hit Kill [BETA]", "Aguardando RemoteEvent 'VelychEvents.ToggleBetaHitKill' no servidor.", "warn")
            end
        end)
        addMiniBtn(cMisc, "Anti Lag", "Otimizar FPS agora", "Aplicar", function()
            universal:applyFpsBoost()
            notify("Anti Lag", "FPS Boost aplicado!", "ok")
        end)

        -- CARD 4: TELEPORTE
        local cTp = mkBentoCard(4, "Teleporte")
        local savedCFrame = nil
        addMiniBtn(cTp, "Salvar Posicao", "Marca sua base atual", "Definir", function()
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                savedCFrame = hrp.CFrame
                notify("Teleporte", "Posicao salva com sucesso!", "ok")
            end
        end)
        addMiniBtn(cTp, "Teleport to Base", "Volta para posicao salva", "Teleportar", function()
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if hrp and savedCFrame then
                hrp.CFrame = savedCFrame
                notify("Teleporte", "Teleportado para a base!", "ok")
            else
                notify("Teleporte", "Salve uma posicao primeiro.", "warn")
            end
        end)
        addMiniBtn(cTp, "Teleporte Completo", "Jogadores e waypoints", "Abrir", function()
            S.SwitchTab("Teleporte")
        end)
        addMiniBtn(cTp, "Modulo do Jogo", tostring(S.Detected.tabName or "Jogo"), "Abrir", function()
            S.SwitchTab(S.Detected.tabName)
        end)

        -- CARD 5: SCRIPTS & IA
        local cScr = mkBentoCard(5, "Scripts & Piano")
        addMiniToggle(cScr, "Dueto Ao Vivo (Piano)", "Acompanha qualquer jogador", false, function(v)
            if S.AutoAccompany then
                S.AutoAccompany:setEnabled(v, notify)
            else
                notify("Dueto Ao Vivo", "Suba Core/AutoAccompany.lua no GitHub!", "warn")
            end
        end)
        addMiniBtn(cScr, "IA Velych", "Assistente inteligente", "Abrir", function()
            if S.VelychAI then S.VelychAI.setPanelOpen(true) end
        end)
        addMiniBtn(cScr, "Midia & Piano", "Auto-Piano 61 teclas", "Abrir", function()
            S.SwitchTab("Midia & Piano")
        end)
        addMiniBtn(cScr, "Desligar Tudo", "Reset geral dos modulos", "Reset", function()
            S.ResetAllModules()
            notify("Reset", "Todos os modulos foram desligados.", "warn")
        end)

        -- CARD 6: CONFIGURACOES RAPIDAS + REMOTO / GHOST 3D / SMARTNAV
        local cCfg = mkBentoCard(6, "Avancado & Remoto")
        addMiniToggle(cCfg, "Controle Remoto (Celular)", "Abre QR Code + conecta em /remote", false, function(v)
            if S.RemoteCtrl then
                S.RemoteCtrl:setEnabled(v)
                if v then
                    local remoteUrl = "https://tempohub-log.pvkis-pdc.workers.dev/remote"
                    if setclipboard then pcall(setclipboard, remoteUrl) end
                    notify("Controle Remoto", "Conectado! Escaneie o QR Code ou acesse /remote.", "ok")
                    -- Popup com QR Code para escanear pelo celular
                    local oldQr = S.ScreenGui:FindFirstChild("Velych_RemoteQR")
                    if oldQr then oldQr:Destroy() end
                    local qrPop = Instance.new("Frame")
                    qrPop.Name = "Velych_RemoteQR"
                    qrPop.Size = UDim2.new(0, 236, 0, 278)
                    qrPop.Position = UDim2.new(0.5, -118, 0.5, -139)
                    qrPop.BackgroundColor3 = Color3.fromRGB(15, 13, 26)
                    qrPop.Active = true
                    qrPop.ZIndex = 90
                    qrPop.Parent = S.ScreenGui
                    Util.corner(qrPop, 14)
                    Util.stroke(qrPop, Color3.fromRGB(168, 85, 247), 1.6, 0.15)
                    Util.makeDraggable(qrPop, qrPop)

                    local qTitle = Instance.new("TextLabel")
                    qTitle.Size = UDim2.new(1, -36, 0, 24)
                    qTitle.Position = UDim2.new(0, 12, 0, 10)
                    qTitle.BackgroundTransparency = 1
                    qTitle.Text = "QR CODE — CELULAR"
                    qTitle.Font = Enum.Font.GothamBlack
                    qTitle.TextSize = 11
                    qTitle.TextColor3 = Color3.fromRGB(244, 245, 255)
                    qTitle.TextXAlignment = Enum.TextXAlignment.Left
                    qTitle.ZIndex = 91
                    qTitle.Parent = qrPop

                    local qClose = Instance.new("TextButton")
                    qClose.Size = UDim2.new(0, 24, 0, 24)
                    qClose.Position = UDim2.new(1, -30, 0, 10)
                    qClose.BackgroundTransparency = 1
                    qClose.Text = "×"
                    qClose.Font = Enum.Font.GothamBold
                    qClose.TextSize = 18
                    qClose.TextColor3 = Color3.fromRGB(160, 164, 196)
                    qClose.ZIndex = 92
                    qClose.Parent = qrPop
                    qClose.MouseButton1Click:Connect(function() qrPop:Destroy() end)

                    local qrImg = Instance.new("ImageLabel")
                    qrImg.Size = UDim2.new(0, 184, 0, 184)
                    qrImg.Position = UDim2.new(0.5, -92, 0, 44)
                    qrImg.BackgroundColor3 = Color3.new(1, 1, 1)
                    qrImg.ZIndex = 91
                    qrImg.Parent = qrPop
                    Util.corner(qrImg, 10)

                    local qSub = Instance.new("TextLabel")
                    qSub.Size = UDim2.new(1, -20, 0, 32)
                    qSub.Position = UDim2.new(0, 10, 1, -38)
                    qSub.BackgroundTransparency = 1
                    qSub.Text = "Aponte a camera do celular\n(Link tambem copiado!)"
                    qSub.Font = Enum.Font.GothamSemibold
                    qSub.TextSize = 9
                    qSub.TextColor3 = Color3.fromRGB(192, 132, 252)
                    qSub.ZIndex = 91
                    qSub.Parent = qrPop

                    task.spawn(function()
                        local qrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=220x220&data=" .. remoteUrl
                        local uri = Util.loadRemoteAsset(qrUrl, "", "")
                        if uri ~= "" and qrImg and qrImg.Parent then
                            qrImg.Image = uri
                        end
                    end)
                else
                    local oldQr = S.ScreenGui:FindFirstChild("Velych_RemoteQR")
                    if oldQr then oldQr:Destroy() end
                    notify("Controle Remoto", "Desconectado.", "ok")
                end
            end
        end)
        addMiniBtn(cCfg, "Ghost 3D: Gravar/Parar", "Grava trajeto 3D holografico", "Gravar", function()
            if not S.Ghost then return end
            if S.Ghost.recording then S.Ghost:stopRecord(notify) else S.Ghost:startRecord(notify) end
        end)
        addMiniBtn(cCfg, "Ghost 3D: Reproduzir", "Holograma roxo + Auto-Replay", "Holograma", function()
            if S.Ghost then S.Ghost:playGhost(notify) end
        end)
        addMiniBtn(cCfg, "SmartNav (Pathfinding)", "Anda sozinho ate jogador perto", "Navegar", function()
            if S.SmartNav then S.SmartNav:goToNearestPlayer(notify) end
        end)
        addMiniBtn(cCfg, "Idioma: PT-BR / EN-US", "Traduz todo o menu na hora", "Trocar", function()
            if not S.I18n then return end
            local nextLang = (S.I18n.Lang == "EN-US") and "PT-BR" or "EN-US"
            S.I18n.setLang(nextLang, S.ScreenGui)
            profiles.data.lang = nextLang
            profiles:save()
            notify("Language / Idioma", nextLang == "EN-US" and "Switched to English (US)!" or "Alterado para Portugues (BR)!", "ok")
        end)

        local setStatusCard = function() end

        -- ESSENCIAIS
        local accEss = UI.addAccordion(pEss, "Controles Essenciais", "Funcoes mais usadas em 1 clique", true)
        local setters = {}

        local _, setEsp = UI.addToggle(accEss, "ESP Master (Box + Nome + Esqueleto)", "Marca todos os jogadores via Drawing API", visuals.cfg.enabled, function(v)
            visuals.cfg.enabled = v
            visuals.cfg.box = v
            visuals.cfg.name = v
            visuals.cfg.skeleton = v
        end)
        setters.esp = setEsp

        local _, setHat = UI.addToggle(accEss, "Chapeu Chines 3D (China Hat)", "Cone luminoso RGB flutuando sobre seu personagem", visuals.cfg.chinaHat, function(v)
            visuals.cfg.chinaHat = v
        end)
        setters.hat = setHat

        local _, setItem = UI.addToggle(accEss, "Radar de Itens / Coletaveis", "Localiza frutas, moedas, chaves e ferramentas no mapa", visuals.cfg.itemRadar, function(v)
            visuals:setItemRadar(v)
        end)
        setters.item = setItem

        local _, setSprint = UI.addToggle(accEss, "Nao Ficar Cansado (Auto-Sprint)", "Mantem velocidade minima e stamina no maximo", universal.autoSprint, function(v)
            universal:setAutoSprint(v)
        end)
        setters.sprint = setSprint

        local _, setClick = UI.addToggle(accEss, "Auto Clicker Universal", "Cliques automaticos (atalho padrao: F6)", universal.autoClick, function(v)
            universal:setAutoClick(v)
        end)
        setters.click = setClick

        local _, setFly = UI.addToggle(accEss, "Fly Livre [VIP]", "Voe livremente em qualquer mapa (atalho: F7)", universal.fly, function(v)
            universal:setFly(v)
        end, { premium = true })
        setters.fly = setFly

        UI.addToggle(accEss, "Destravar Mouse (1a Pessoa)", "Mantem ponteiro livre quando o menu esta aberto", S.GetUnlockMouse(), function(v)
            S.SetUnlockMouse(v)
            notify("Mouse", v and "Destravamento ativo para menus!" or "Modo padrao restaurado.", "ok")
        end)

        UI.addToggle(accEss, "Auto-Reinject ao Trocar de Servidor", "Reexecuta o Hub automaticamente apos teleporte/hop", profiles.data.autoReinject ~= false, function(v)
            profiles.data.autoReinject = v
            universal.autoReinject = v
            profiles:save()
        end)

        UI.addActionCard(accEss, "FPS Boost Instantaneo", "Reduz sombras e particulas pesadas agora", "Aplicar", function()
            universal:applyFpsBoost()
        end)

        UI.addActionCard(accEss, "Desligar Tudo (Reset Geral)", "Desativa ESP, Fly, AutoClick, Radar e Autopilot", "Desligar", function()
            S.ResetAllModules()
            for _, fn in pairs(setters) do fn(false) end
            notify("Reset Geral", "Todos os modulos ativos foram desligados!", "warn")
        end)

        -- PRESETS & SLOTS
        local accPre = UI.addAccordion(pPre, "Presets Inteligentes", "Combos prontos configurados em 1 clique", true)
        UI.addActionCard(accPre, "Preset: Modo Farm", "Liga Anti-AFK + AutoClick + Ultra-FPS", "Ativar", function()
            universal.antiAfk = true
            universal:setAutoClick(true)
            setters.click(true)
            universal:applyUltraFps()
            notify("Preset Farm", "Modo Farm ativado!", "ok")
        end)
        UI.addActionCard(accPre, "Preset: Modo Gravacao / Stream", "Oculta nick e Watermark (Active HUD OFF)", "Ativar", function()
            S.SetStreamerMode(true)
            if S.Watermark then S.Watermark.setVisible(false) end
            if S.ActiveList then S.ActiveList.setVisible(false) end
            setStatusCard(nil, "Modo Streamer Ativo (nick protegido)", "STREAM")
            notify("Streamer", "Identidade ocultada na interface!", "ok")
        end)
        UI.addActionCard(accPre, "Preset: Cacador de Itens", "Liga Radar 2D, Radar de Itens, Alertas e Auto-Coleta", "Ativar", function()
            visuals.cfg.itemAutoCollect = true
            visuals.cfg.itemRareAlert = true
            visuals:setItemRadar(true)
            setters.item(true)
            universal:setInstantInteract(true)
            if S.Radar2D then S.Radar2D.setVisible(true) end
            notify("Cacador", "Radar 2D + Auto-Coleta de itens ativos!", "ok")
        end)

        local accSlots = UI.addAccordion(pPre, "Slots de Configuracao (1 / 2 / 3)", "Salve e carregue combinacoes personalizadas", true)
        for idx = 1, 3 do
            local key = "slot" .. tostring(idx)
            UI.addActionCard(accSlots, "Salvar no Slot " .. idx, "Grava ESP, Speed, Sprint e China Hat", "Salvar", function()
                profiles.data.slots[key] = {
                    esp = visuals.cfg.enabled, chinaHat = visuals.cfg.chinaHat,
                    itemRadar = visuals.cfg.itemRadar, autoSprint = universal.autoSprint,
                    walkSpeed = universal.walkSpeed, lockSpeed = universal.lockSpeed,
                    flySpeed = universal.flySpeed
                }
                profiles:save()
                notify("Slot " .. idx, "Combinacao salva!", "ok")
            end)
            UI.addActionCard(accSlots, "Carregar Slot " .. idx, "Restaura combinacao do Slot " .. idx, "Carregar", function()
                local sl = profiles.data.slots[key]
                if type(sl) ~= "table" then notify("Slot " .. idx, "Slot vazio.", "warn") return end
                visuals.cfg.enabled = (sl.esp == true)
                visuals.cfg.box = visuals.cfg.enabled
                visuals.cfg.name = visuals.cfg.enabled
                visuals.cfg.chinaHat = (sl.chinaHat == true)
                visuals:setItemRadar(sl.itemRadar == true)
                universal:setAutoSprint(sl.autoSprint == true)
                universal.walkSpeed = tonumber(sl.walkSpeed) or 16
                universal.lockSpeed = (sl.lockSpeed == true)
                universal.flySpeed = tonumber(sl.flySpeed) or 60
                setters.esp(visuals.cfg.enabled)
                setters.hat(visuals.cfg.chinaHat)
                setters.item(visuals.cfg.itemRadar)
                setters.sprint(universal.autoSprint)
                notify("Slot " .. idx, "Combinacao carregada!", "ok")
            end)
        end

        -- PERFIL, CONQUISTAS & HISTORICO
        UI.addActionCard(pHist, "Copiar Cartao de Perfil", "Copia resumo de Nivel, XP e conquistas", "Copiar", function()
            if stats and setclipboard then
                pcall(setclipboard, stats:buildShareCard(S.Account, S.Detected))
                notify("Perfil", "Cartao copiado para a area de transferencia!", "ok")
            end
        end)

        UI.addSection(pHist, "Conquistas Desbloqueadas")
        local achGrid = UI.createGrid(pHist, 48)
        local function renderAch()
            for _, c in ipairs(achGrid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            if not stats then return end
            for _, a in ipairs(stats:getAchievementsList()) do
                UI.addGridCard(achGrid, a.name, a.desc, a.done and "OK" or "...", a.done, function()
                    notify(a.name, a.done and "Conquista concluida!" or a.desc, a.done and "ok" or "warn")
                end)
            end
        end
        renderAch()

        UI.addSection(pHist, "Historico Recente de Atividades")
        local actBox = Instance.new("Frame")
        actBox.Size = UDim2.new(1, 0, 0, 0)
        actBox.AutomaticSize = Enum.AutomaticSize.Y
        actBox.BackgroundTransparency = 1
        actBox.ZIndex = 7
        actBox.Parent = pHist
        local actLay = Instance.new("UIListLayout")
        actLay.Padding = UDim.new(0, 4)
        actLay.Parent = actBox

        local function refreshActivity()
            for _, c in ipairs(actBox:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            local list = (stats and stats.notifications) or {}
            if #list == 0 then
                UI.addInfoCard(actBox, "Sem registros recentes", "Suas acoes e alertas aparecem aqui.", nil)
                return
            end
            for i = 1, math.min(6, #list) do
                local n = list[i]
                UI.addInfoCard(actBox, tostring(n.title), tostring(n.msg), tostring(n.time))
            end
        end
        refreshActivity()
        UI.addActionCard(pHist, "Atualizar Historico & Conquistas", "Recarrega XP, nivel e atividades da sessao", "Atualizar", function()
            renderAch()
            refreshActivity()
        end)

        -- =========================================================
        -- ASCENDED (modulos do hub Ascended via Ascended/Bridge.lua)
        -- =========================================================
        local asc = S.Ascended
        if pAsc and asc then
            local cfg = asc.Config

            UI.addSection(pAsc, "Ascended - Visual & Radar")
            UI.addToggle(pAsc, "ESP Master", "Players, boxes, skeleton, health", cfg.ESP.Enabled, function(v)
                cfg.ESP.Enabled = v
            end)
            UI.addToggle(pAsc, "ESP Boxes", "Caixa em volta do alvo", cfg.ESP.Boxes, function(v)
                cfg.ESP.Boxes = v
            end)
            UI.addToggle(pAsc, "ESP Names", "Nome acima da cabeca", cfg.ESP.Names, function(v)
                cfg.ESP.Names = v
            end)
            UI.addToggle(pAsc, "ESP Distancia", "Metros ate o alvo", cfg.ESP.Distance, function(v)
                cfg.ESP.Distance = v
            end)
            UI.addToggle(pAsc, "ESP Barra de Vida", "Vida visual por jogador", cfg.ESP.HealthBar, function(v)
                cfg.ESP.HealthBar = v
            end)
            UI.addToggle(pAsc, "ESP Skeleton", "Esqueleto R6/R15", cfg.ESP.Skeleton, function(v)
                cfg.ESP.Skeleton = v
            end)
            UI.addToggle(pAsc, "ESP Tracers", "Linha ate o alvo", cfg.ESP.Tracers, function(v)
                cfg.ESP.Tracers = v
            end)
            UI.addToggle(pAsc, "ESP Chams", "Highlight atravessando paredes", cfg.ESP.Chams, function(v)
                cfg.ESP.Chams = v
            end)
            UI.addToggle(pAsc, "ESP Team Check", "Ignorar aliados de time", cfg.ESP.TeamCheck, function(v)
                cfg.ESP.TeamCheck = v
            end)
            UI.addSlider(pAsc, "Alcance do ESP", 100, 5000, cfg.ESP.MaxDistance, 100, " m", function(v)
                cfg.ESP.MaxDistance = v
            end)
            UI.addToggle(pAsc, "Radar 2D", "Mini-mapa rotativo com itens", cfg.Radar.Enabled, function(v)
                cfg.Radar.Enabled = v
                pcall(function() asc.Radar2D.SetVisible(v) end)
            end)
            UI.addSlider(pAsc, "Alcance do Radar", 50, 500, cfg.Radar.Range, 10, " m", function(v)
                cfg.Radar.Range = v
            end)
            UI.addToggle(pAsc, "Radar Itens", "Mostrar itens no radar", cfg.Radar.ShowItems, function(v)
                cfg.Radar.ShowItems = v
            end)
            UI.addToggle(pAsc, "Auto Coletar", "Pega itens proximos sozinho", cfg.Radar.AutoCollect, function(v)
                cfg.Radar.AutoCollect = v
            end)
            UI.addSlider(pAsc, "Alcance de Coleta", 5, 50, cfg.Radar.CollectRange, 1, " m", function(v)
                cfg.Radar.CollectRange = v
            end)
            UI.addToggle(pAsc, "Fullbright", "Sem escuridao e sombras", cfg.Visuals.Fullbright, function(v)
                cfg.Visuals.Fullbright = v
            end)
            UI.addSlider(pAsc, "FOV da Camera", 0, 120, cfg.Visuals.FOV or 0, 5, " graus", function(v)
                cfg.Visuals.FOV = v
            end)
            UI.addToggle(pAsc, "China Hat 3D", "Chapeu RGB nos adversarios", cfg.Visuals.ChinaHat, function(v)
                cfg.Visuals.ChinaHat = v
            end)
            UI.addToggle(pAsc, "Loot ESP", "Cofres, moedas e itens brilhando", cfg.ESP.LootESP, function(v)
                cfg.ESP.LootESP = v
            end)
            UI.addToggle(pAsc, "ESP de Balas", "Projeteis e flechas visiveis", cfg.ESP.BulletESP, function(v)
                cfg.ESP.BulletESP = v
            end)

            UI.addSection(pAsc, "Ascended - Movimento")
            UI.addToggle(pAsc, "Free Fly", "WASD + Space/Ctrl", cfg.Movement.Fly, function(v)
                cfg.Movement.Fly = v
                asc.Universal.SetFly(v)
            end)
            UI.addToggle(pAsc, "Noclip", "Atravessar paredes", cfg.Movement.Noclip, function(v)
                cfg.Movement.Noclip = v
                asc.Universal.SetNoclip(v)
            end)
            UI.addSlider(pAsc, "Velocidade do Voo", 10, 300, cfg.Movement.FlySpeed, 5, "", function(v)
                cfg.Movement.FlySpeed = v
            end)
            UI.addToggle(pAsc, "Speed Boost", "WalkSpeed aumentado", cfg.Movement.Speed, function(v)
                cfg.Movement.Speed = v
                asc.Universal.SetSpeed(v)
            end)
            UI.addSlider(pAsc, "WalkSpeed", 16, 200, cfg.Movement.WalkSpeed, 1, "", function(v)
                cfg.Movement.WalkSpeed = v
            end)
            UI.addSlider(pAsc, "Jump Power", 30, 200, cfg.Movement.JumpPower, 5, "", function(v)
                cfg.Movement.JumpPower = v
            end)
            UI.addToggle(pAsc, "Infinite Jump", "Pulo no ar", cfg.Movement.InfiniteJump, function(v)
                cfg.Movement.InfiniteJump = v
                asc.Universal.SetInfiniteJump(v)
            end)
            UI.addToggle(pAsc, "Smart Nav", "Pathfinding com trilha neon", cfg.Nav.SmartNav, function(v)
                cfg.Nav.SmartNav = v
                if v then pcall(function() asc.SmartNav.Start() end)
                else pcall(function() asc.SmartNav.Stop() end) end
            end)
            UI.addToggle(pAsc, "Click TP", "Clique esquerdo teleporta pro ponto", cfg.Movement.ClickTP, function(v)
                cfg.Movement.ClickTP = v
            end)
            UI.addToggle(pAsc, "Blink", "Rajada de teleport pra frente", cfg.Movement.Blink, function(v)
                cfg.Movement.Blink = v
            end)
            UI.addSlider(pAsc, "Distancia do Blink", 5, 50, cfg.Movement.BlinkDist, 5, " m", function(v)
                cfg.Movement.BlinkDist = v
            end)
            UI.addToggle(pAsc, "Auto Sprint", "Corre sozinho (requer Speed ligado)", cfg.Movement.AutoSprint, function(v)
                cfg.Movement.AutoSprint = v
            end)
            UI.addSlider(pAsc, "Velocidade do Sprint", 16, 60, cfg.Movement.SprintMin, 1, "", function(v)
                cfg.Movement.SprintMin = v
            end)
            UI.addToggle(pAsc, "Jetpack", "Segura espaco e sobe na vertical", cfg.Movement.Jetpack, function(v)
                cfg.Movement.Jetpack = v
            end)
            UI.addSlider(pAsc, "Forca do Jetpack", 20, 200, cfg.Movement.JetSpeed, 5, "", function(v)
                cfg.Movement.JetSpeed = v
            end)
            UI.addToggle(pAsc, "Long Jump", "Pulo horizontal gigante", cfg.Movement.LongJump, function(v)
                cfg.Movement.LongJump = v
            end)
            UI.addSlider(pAsc, "Distancia do Long Jump", 10, 60, cfg.Movement.LongJumpDist, 5, " m", function(v)
                cfg.Movement.LongJumpDist = v
            end)
            local tpPlayerIn = UI.addInput(pAsc, "Nome do jogador para teleportar...")
            UI.addActionCard(pAsc, "Teleportar para Jogador", "Digita o nome e aperta o botao", "Teleportar", function()
                local nome = tpPlayerIn.Text
                if nome and nome ~= "" then
                    pcall(function() asc.Universal.TeleportToPlayer(nome) end)
                end
            end)

            UI.addSection(pAsc, "Ascended - Farm & Automacao")
            UI.addToggle(pAsc, "Auto Clicker", "Clique automatico (CPS)", cfg.Farm.AutoClick, function(v)
                cfg.Farm.AutoClick = v
                asc.Universal.SetAutoClick(v)
            end)
            UI.addSlider(pAsc, "CPS", 1, 30, cfg.Farm.CPS, 1, "", function(v)
                cfg.Farm.CPS = v
            end)
            UI.addToggle(pAsc, "Auto Skills 1-4", "Dispara as skills em sequencia", cfg.Farm.AutoSkills, function(v)
                cfg.Farm.AutoSkills = v
                asc.Universal.SetSkills(v)
            end)
            UI.addSlider(pAsc, "Intervalo das Skills", 0.4, 4, cfg.Farm.SkillInterval, 0.1, " s", function(v)
                cfg.Farm.SkillInterval = v
            end)
            UI.addToggle(pAsc, "Auto Interact", "Interage automatico com objetos", cfg.Farm.AutoInteract, function(v)
                cfg.Farm.AutoInteract = v
                asc.Universal.SetInteract(v)
            end)
            UI.addToggle(pAsc, "Instant Interact", "Interacao sem tempo de espera", cfg.Farm.InstantInteract, function(v)
                cfg.Farm.InstantInteract = v
                asc.Universal.SetInstantInteract(v)
            end)
            UI.addToggle(pAsc, "Anti-AFK", "Nao ser kickado por ociosidade", cfg.Farm.AntiAFK, function(v)
                cfg.Farm.AntiAFK = v
                asc.Universal.SetAntiAFK(v)
            end)
            UI.addToggle(pAsc, "FPS Boost", "Grafia no minimo", cfg.Farm.FPSBoost, function(v)
                cfg.Farm.FPSBoost = v
                asc.Universal.SetFPSBoost(v)
            end)

            UI.addSection(pAsc, "Ascended - Combate")
            UI.addToggle(pAsc, "Hit Kill [BETA]", "RemoteEvent ToggleBetaHitKill", cfg.Combat.HitKill, function(v)
                cfg.Combat.HitKill = v
                asc.Universal.SetHitKill(v)
            end)
            UI.addSlider(pAsc, "Alcance do Hit Kill", 5, 150, cfg.Combat.HitKillDistance or 25, 5, " m", function(v)
                cfg.Combat.HitKillDistance = v
            end)
            UI.addToggle(pAsc, "Triggerbot", "Atira quando a mira cruza o inimigo", cfg.Aim.Triggerbot, function(v)
                cfg.Aim.Triggerbot = v
            end)
            UI.addToggle(pAsc, "TP Kill", "Aparece atras, soca e volta", cfg.Combat.TPKill, function(v)
                cfg.Combat.TPKill = v
            end)
            UI.addToggle(pAsc, "Hitbox Expander", "Hitbox gigante nos inimigos", cfg.Combat.HitboxExpander, function(v)
                cfg.Combat.HitboxExpander = v
            end)
            UI.addSlider(pAsc, "Tamanho do Hitbox", 3, 30, cfg.Combat.HitboxSize, 1, " m", function(v)
                cfg.Combat.HitboxSize = v
            end)
            UI.addActionCard(pAsc, "Gravar Movimento", "Ghost recorder a 20 FPS", "Gravar", function()
                pcall(function() asc.GhostRecorder.ToggleRecording() end)
            end)
            UI.addActionCard(pAsc, "Replay Holograma", "Reproduz a gravacao como holograma", "Replay", function()
                pcall(function() asc.GhostRecorder.ToggleReplay() end)
            end)

            UI.addSection(pAsc, "Ascended - Presets & Extras")
            UI.addActionCard(pAsc, "Preset Farm", "CPS 14 + Anti-AFK + FPS Boost", "Ativar", function()
                pcall(function() asc.Universal.ApplyPreset("Farm") end)
            end)
            UI.addActionCard(pAsc, "Preset Hunter", "Radar + auto-coleta + interacao instantanea", "Ativar", function()
                pcall(function() asc.Universal.ApplyPreset("Hunter") end)
            end)
            UI.addActionCard(pAsc, "Preset Clean", "Desliga tudo e limpa a tela", "Limpar", function()
                pcall(function() asc.Universal.ApplyPreset("Clean") end)
            end)
            UI.addToggle(pAsc, "Streamer Mode", "Esconde nome e identificacao", cfg.Visuals.StreamerMode, function(v)
                cfg.Visuals.StreamerMode = v
                asc.Universal.SetStreamerMode(v)
            end)
            UI.addToggle(pAsc, "Unlock Mouse", "Mouse livre com o menu aberto", cfg.Visuals.UnlockMouse, function(v)
                cfg.Visuals.UnlockMouse = v
                asc.Universal.UnlockMouse(v)
            end)
            UI.addActionCard(pAsc, "Salvar Posicao", "Grava onde voce esta agora", "Salvar", function()
                pcall(function() asc.Universal.SavePosition() end)
            end)
            UI.addActionCard(pAsc, "Teleportar Posicao", "Volta para a posicao salva", "Ir", function()
                pcall(function() asc.Universal.TeleportToSaved() end)
            end)
            UI.addActionCard(pAsc, "Teleportar Base", "Volta para o ponto inicial", "Ir", function()
                pcall(function() asc.Universal.TeleportBase() end)
            end)

            UI.addSection(pAsc, "Ascended - Utilidade")
            UI.addActionCard(pAsc, "Server Hop", "Pula pra outro servidor com vaga", "Pular", function()
                pcall(function() asc.Universal.ServerHop() end)
            end)

            local plBox = Instance.new("Frame")
            plBox.Name = "AscPlayerList"
            plBox.Size = UDim2.new(1, 0, 0, 10)
            plBox.AutomaticSize = Enum.AutomaticSize.Y
            plBox.BackgroundTransparency = 1
            plBox.ZIndex = 7
            plBox.Parent = pAsc
            local plLay = Instance.new("UIListLayout")
            plLay.Padding = UDim.new(0, 4)
            plLay.Parent = plBox

            local function refreshPlayers()
                for _, c in ipairs(plBox:GetChildren()) do
                    if c:IsA("GuiObject") then c:Destroy() end
                end
                local lp = game:GetService("Players").LocalPlayer
                for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
                    local sub = (p ~= lp) and "Clica pra teleportar" or "Voce (sem teleport)"
                    UI.addActionCard(plBox, p.Name, sub, "Ir", function()
                        if p ~= lp then
                            pcall(function() asc.Universal.TeleportToPlayer(p.Name) end)
                        end
                    end)
                end
            end
            refreshPlayers()
            UI.addActionCard(pAsc, "Atualizar Lista de Jogadores", "Recarrega quem esta no servidor", "Atualizar", refreshPlayers)
        end

        -- =========================================================
        -- ASCENDED PRO (aimbot, exploits e esp avancado)
        -- =========================================================
        local ascPro = S.Ascended
        if pAscPro and ascPro then
            local cfg = ascPro.Config

            UI.addSection(pAscPro, "Ascended PRO - Aimbot")
            UI.addToggle(pAscPro, "Aimbot", "Trava a camera no alvo mais proximo", cfg.Aim.Enabled, function(v)
                cfg.Aim.Enabled = v
            end)
            UI.addSlider(pAscPro, "FOV do Aimbot", 50, 400, cfg.Aim.FOV, 10, " px", function(v)
                cfg.Aim.FOV = v
            end)
            UI.addSlider(pAscPro, "Suavidade do Aim", 0.05, 1, cfg.Aim.Smooth, 0.05, "", function(v)
                cfg.Aim.Smooth = v
            end)
            UI.addToggle(pAscPro, "Team Check (Aim)", "Ignora aliados de time", cfg.Aim.TeamCheck, function(v)
                cfg.Aim.TeamCheck = v
            end)
            UI.addToggle(pAscPro, "Silent Aim", "Redireciona os raycasts pro alvo", cfg.Aim.SilentAim, function(v)
                cfg.Aim.SilentAim = v
            end)
            UI.addToggle(pAscPro, "Kill Aura", "Olha e soca quem estiver no raio", cfg.KillAura.Enabled, function(v)
                cfg.KillAura.Enabled = v
            end)
            UI.addSlider(pAscPro, "Raio do Kill Aura", 5, 60, cfg.KillAura.Radius, 1, " m", function(v)
                cfg.KillAura.Radius = v
            end)
            UI.addToggle(pAscPro, "Auto Swing", "Soco automatico no alvo", cfg.KillAura.AutoSwing, function(v)
                cfg.KillAura.AutoSwing = v
            end)

            UI.addSection(pAscPro, "Ascended PRO - Movement")
            UI.addToggle(pAscPro, "TP Walk", "Anda em teleportes instantaneos", cfg.Exploit.TPWalk, function(v)
                cfg.Exploit.TPWalk = v
            end)
            UI.addSlider(pAscPro, "Forca do TP Walk", 20, 300, cfg.Exploit.TPWalkSpeed, 5, "", function(v)
                cfg.Exploit.TPWalkSpeed = v
            end)
            UI.addToggle(pAscPro, "Spinbot", "Gira o personagem o tempo todo", cfg.Exploit.Spinbot, function(v)
                cfg.Exploit.Spinbot = v
            end)
            UI.addSlider(pAscPro, "Velocidade do Spin", 30, 720, cfg.Exploit.SpinSpeed, 30, " graus", function(v)
                cfg.Exploit.SpinSpeed = v
            end)
            UI.addToggle(pAscPro, "BHop", "Pulo automatico ao correr", cfg.Exploit.BHop, function(v)
                cfg.Exploit.BHop = v
            end)
            UI.addToggle(pAscPro, "Anti-Knockback", "Anula empurroes e knockback", cfg.Exploit.AntiKnockback, function(v)
                cfg.Exploit.AntiKnockback = v
            end)
            UI.addToggle(pAscPro, "Anti-Void", "Salva antes de cair no vazio", cfg.Exploit.AntiVoid, function(v)
                cfg.Exploit.AntiVoid = v
            end)
            UI.addToggle(pAscPro, "God Mode", "Vida sempre no maximo", cfg.Exploit.GodMode, function(v)
                cfg.Exploit.GodMode = v
            end)
            UI.addToggle(pAscPro, "Low Gravity", "Gravidade fraca pra pular alto", cfg.Exploit.LowGravity, function(v)
                cfg.Exploit.LowGravity = v
            end)
            UI.addSlider(pAscPro, "Gravidade", 10, 196, cfg.Exploit.Gravity, 1, "", function(v)
                cfg.Exploit.Gravity = v
            end)

            UI.addSection(pAscPro, "Ascended PRO - ESP Avancado")
            UI.addToggle(pAscPro, "Setas Fora da Tela", "Aponta inimigos fora da tela", cfg.ESP.ArrowESP, function(v)
                cfg.ESP.ArrowESP = v
            end)
            UI.addToggle(pAscPro, "ESP Rainbow", "Cor do ESP ciclando", cfg.ESP.Rainbow, function(v)
                cfg.ESP.Rainbow = v
            end)
        end
    end

    -- =========================================================
    -- 2. JOGO DETECTADO (Modulo dedicado sem fallback errado)
    -- =========================================================
    function Pages.buildGame(page)
        local okMod, modFn = pcall(S.ImportFn, S.Detected.modulePath)
        if okMod and type(modFn) == "function" then
            pcall(modFn, {
                Util = Util,
                UI = UI,
                Page = page,
                Notify = notify,
                Engine = S.PianoEngine,
                Universal = universal,
                HasPremium = S.HasPremium,
                Detected = S.Detected,
                Cleanup = S.Conns,
                Alive = function() return S.Alive() end
            })
        else
            UI.addInfoCard(page, "Modo Universal Ativo", "Use as abas Visuais, Movimento, Mundo, Teleporte e Midia para este jogo.", "UNIVERSAL")
        end
        if S.Detected.isPiano then
            UI.addSection(page, "Estudio Completo")
            UI.addActionCard(page, "Abrir Midia & Auto-Piano 61-Key", "Partituras, Modo Treino, Gravador e Audius MP3", "Abrir >", function()
                S.SwitchTab("Midia & Piano")
            end)
        end
    end

    -- =========================================================
    -- 3. VISUAIS (ESP, Radar & Itens, Cosmeticos 3D, Camera)
    -- =========================================================
    function Pages.buildVisuals(page)
        local subs = UI.createSubTabs(page, { "ESP Master", "Radar & Itens", "Cosmeticos 3D", "Camera" })
        local vEsp, vItem, vCosm, vCam = subs["ESP Master"], subs["Radar & Itens"], subs["Cosmeticos 3D"], subs["Camera"]

        local accEsp = UI.addAccordion(vEsp, "Elementos do ESP (Drawing API)", "Renderizacao leve e precisa", true)
        UI.addToggle(accEsp, "Ativar ESP Master", "Chave geral do ESP de jogadores", visuals.cfg.enabled, function(v) visuals.cfg.enabled = v end)
        UI.addToggle(accEsp, "Box 2D (Caixa nos Jogadores)", "Caixa ajustada aos membros R15/R6", visuals.cfg.box, function(v) visuals.cfg.box = v end)
        UI.addToggle(accEsp, "Esqueleto (Skeleton ESP)", "Conecta cabeca, tronco, bracos e pernas", visuals.cfg.skeleton, function(v) visuals.cfg.skeleton = v end)
        UI.addToggle(accEsp, "Nome + Distancia em Metros", "Tag com DisplayName e distancia", visuals.cfg.name, function(v) visuals.cfg.name = v end)
        UI.addToggle(accEsp, "Barra de Vida Dinamica", "Indicador lateral de HP", visuals.cfg.health, function(v) visuals.cfg.health = v end)
        UI.addToggle(accEsp, "Linhas Guia (Tracers)", "Tracado do rodape ate o jogador", visuals.cfg.tracer, function(v) visuals.cfg.tracer = v end)
        UI.addToggle(accEsp, "Chams 3D (Contorno/Highlight)", "Brilho visivel atraves das paredes", visuals.cfg.chams, function(v) visuals.cfg.chams = v end)

        local accRad = UI.addAccordion(vEsp, "Radar 2D & Filtros", "Mini-mapa rotativo e alcance", true)
        UI.addToggle(accRad, "Mini-Mapa / Radar 2D Flutuante", "Mostra jogadores e itens em tempo real", false, function(v)
            if S.Radar2D then S.Radar2D.setVisible(v) end
        end)
        UI.addSlider(accRad, "Alcance do Radar 2D", 60, 600, 180, 10, "m", function(v)
            if S.Radar2D then S.Radar2D.setRange(v) end
        end)
        UI.addToggle(accRad, "Ignorar Mesmo Time (Team Check)", "Oculta aliados do ESP", visuals.cfg.teamCheck, function(v) visuals.cfg.teamCheck = v end)
        UI.addToggle(accRad, "ESP Rainbow (Arco-Iris)", "Ciclo continuo de cores neon", visuals.cfg.rainbow, function(v) visuals.cfg.rainbow = v end)
        UI.addSlider(accRad, "Distancia Maxima do ESP", 100, 2500, visuals.cfg.maxDist, 50, "m", function(v) visuals.cfg.maxDist = v end)

        -- RADAR & PUXADOR DE ITENS
        visuals._onRareItem = function(name, idNum, dist)
            notify("Item Detectado #" .. tostring(idNum), tostring(name) .. " (" .. tostring(dist) .. "m)", "warn")
        end
        UI.addToggle(vItem, "Radar de Itens (#ID / AssetId)", "Escaneia workspace e mostra tags mesmo longe", visuals.cfg.itemRadar, function(v) visuals:setItemRadar(v) end)
        UI.addToggle(vItem, "Puxar via Coleta Real (Touch/TP)", "Interage/coleta drops com TouchInterest/Prompt", visuals.cfg.itemRealCollectTp, function(v) visuals.cfg.itemRealCollectTp = v end)
        UI.addToggle(vItem, "Auto-Puxar Itens Proximos", "Puxa automaticamente drops dentro do alcance", visuals.cfg.itemAutoCollect, function(v) visuals.cfg.itemAutoCollect = v end)
        UI.addToggle(vItem, "Alerta Push de Item Novo", "Notifica imediatamente ao detectar item", visuals.cfg.itemRareAlert, function(v) visuals.cfg.itemRareAlert = v end)

        local itemFiltIn = UI.addInput(vItem, "Filtrar radar por nome (ex: fruit, coin, key)...")
        itemFiltIn.FocusLost:Connect(function() visuals.cfg.itemFilter = itemFiltIn.Text end)
        UI.addSlider(vItem, "Alcance do Radar de Itens", 100, 3000, visuals.cfg.itemMaxDist, 50, "m", function(v) visuals.cfg.itemMaxDist = v end)

        UI.addSection(vItem, "Puxar por #ID, AssetId ou Nome")
        local pullQueryIn = UI.addInput(vItem, "Digite #ID (ex: #3), AssetId ou nome...")
        UI.addActionCard(vItem, "Puxar Item Especifico", "Encontra no workspace e traz/coleta para voce", "Puxar >", function()
            local okP, msg = visuals:pullItemByQuery(pullQueryIn.Text)
            notify("Puxador de Itens", tostring(msg), okP and "ok" or "warn")
        end)
        UI.addActionCard(vItem, "Puxar TODOS os Itens do Mapa", "Loop continuo ate puxar tudo ou parar", "Puxar Tudo", function()
            local okS, msg = visuals:startPullAllLoop(function(tot)
                notify("Puxador", "Concluido! Itens alcancados: " .. tostring(tot), "ok")
            end)
            notify("Puxador", tostring(msg), okS and "ok" or "warn")
        end)
        UI.addActionCard(vItem, "Parar Puxador Continuo", "Interrompe a coleta em massa", "Parar", function()
            visuals:stopPullAll()
            notify("Puxador", "Puxador parado!", "warn")
        end)

        local scannedHolder = Instance.new("Frame")
        scannedHolder.Size = UDim2.new(1, 0, 0, 0)
        scannedHolder.AutomaticSize = Enum.AutomaticSize.Y
        scannedHolder.BackgroundTransparency = 1
        scannedHolder.ZIndex = 7
        scannedHolder.Parent = vItem
        local scLay = Instance.new("UIListLayout")
        scLay.Padding = UDim.new(0, 5)
        scLay.Parent = scannedHolder

        local function rebuildItemList()
            for _, ch in ipairs(scannedHolder:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local list = visuals:scanAllWorkspaceItems()
            if #list == 0 then
                notify("Scanner", "Nenhum item correspondente no workspace.", "warn")
                return
            end
            notify("Scanner", "Encontrados " .. tostring(#list) .. " itens!", "ok")
            for i = 1, math.min(25, #list) do
                local it = list[i]
                local idTag = it.assetId and ("#" .. tostring(it.id) .. " | ID:" .. tostring(it.assetId)) or ("#" .. tostring(it.id))
                UI.addActionCard(scannedHolder, "[" .. idTag .. "] " .. it.name, "Distancia: " .. tostring(it.dist) .. "m", "Puxar", function()
                    local okP, msg = visuals:pullItemInstance(it.inst)
                    notify("Puxador", tostring(msg), okP and "ok" or "warn")
                end)
            end
        end
        UI.addActionCard(vItem, "Listar Todos os Itens do Mapa", "Escaneia e mostra itens ordenados por distancia", "Listar >", rebuildItemList)

        -- COSMETICOS 3D
        UI.addToggle(vCosm, "Chapeu Chines 3D (China Hat)", "Cone luminoso sobre a cabeca (local)", visuals.cfg.chinaHat, function(v) visuals.cfg.chinaHat = v end)
        UI.addToggle(vCosm, "Anel Neon nos Pes (Foot Ring)", "Circulo luminoso abaixo do personagem", visuals.cfg.footRing, function(v) visuals.cfg.footRing = v end)
        UI.addToggle(vCosm, "Rastro / Trail no Corpo", "Trilha luminosa ao correr", visuals.cfg.trail, function(v) visuals:setTrail(v) end)
        UI.addToggle(vCosm, "Aura de Particulas Neon", "Particulas orbitando seu personagem", false, function(v) visuals:setAura(v) end)
        UI.addToggle(vCosm, "Headless Visual (Cliente)", "Oculta cabeca visualmente no seu cliente", false, function(v) visuals:setHeadless(v) end)
        UI.addActionCard(vCosm, "Corpo Holograma (ForceField)", "Aplica material ForceField transparente", "Aplicar", function() visuals:setBodyMaterial("ForceField") end)
        UI.addActionCard(vCosm, "Corpo Neon Brilhante", "Material Neon na cor selecionada", "Aplicar", function() visuals:setBodyMaterial("Neon") end)
        UI.addActionCard(vCosm, "Restaurar Material Original", "Volta a aparencia padrao do avatar", "Restaurar", function() visuals:setBodyMaterial("Original") end)
        UI.addToggle(vCosm, "Cores Rainbow nos Cosmeticos", "Transicao suave de cor", visuals.cfg.hatRainbow, function(v) visuals.cfg.hatRainbow = v end)

        local vGrid = UI.createGrid(vCosm, 44)
        for _, colInfo in ipairs({
            { "Roxo Velych", Color3.fromRGB(139, 25, 255) },
            { "Violeta Neon", Color3.fromRGB(182, 106, 255) },
            { "Azul Glacial", Color3.fromRGB(56, 189, 248) },
            { "Esmeralda", Color3.fromRGB(52, 211, 153) },
            { "Ouro Solar", Color3.fromRGB(245, 196, 81) },
            { "Branco Puro", Color3.fromRGB(245, 248, 255) }
        }) do
            UI.addGridCard(vGrid, colInfo[1], "Aplicar cor", "COR", false, function()
                visuals.cfg.hatRainbow = false
                visuals.cfg.rainbow = false
                visuals.cfg.hatColor = colInfo[2]
                visuals.cfg.color = colInfo[2]
                notify("Cor Visuais", colInfo[1] .. " aplicada!", "ok")
            end)
        end

        -- CAMERA
        UI.addToggle(vCam, "Camera Livre (Freecam)", "WASD + Q/E + Shift + Botao Direito do mouse", false, function(v) visuals:setFreecam(v) end)
        UI.addSlider(vCam, "Velocidade da Freecam", 0.5, 5.0, visuals.cfg.freecamSpeed, 0.25, "x", function(v) visuals.cfg.freecamSpeed = v end)
        UI.addToggle(vCam, "Travar Campo de Visao (FOV)", "Mantem FOV personalizado", visuals.cfg.lockFov, function(v) visuals.cfg.lockFov = v end)
        UI.addSlider(vCam, "FOV da Camera", 70, 120, visuals.cfg.fov, 1, "°", function(v) visuals.cfg.fov = v end)
        UI.addToggle(vCam, "Zoom Infinito da Camera", "Afasta a camera sem limite padrao", false, function(v)
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            if lp then lp.CameraMaxZoomDistance = v and 2000 or 128 end
        end)
        UI.addToggle(vCam, "Camera Sem Colisao (No Clip)", "Evita travar em paredes", false, function(v) visuals:setNoCameraClip(v) end)
    end

    -- =========================================================
    -- 4. MOVIMENTO (Velocidade, Voo, Protecoes, FPS, Macros)
    -- =========================================================
    function Pages.buildMovement(page)
        local subs = UI.createSubTabs(page, { "Basico & Farm", "Voo & Click-TP", "Protecoes & FPS", "Macros" })
        local mBasic, mFly, mProt, mMacro = subs["Basico & Farm"], subs["Voo & Click-TP"], subs["Protecoes & FPS"], subs["Macros"]
        local gp = profiles:getGameProfile(game.PlaceId)

        local acc1 = UI.addAccordion(mBasic, "Velocidade, Pulo & Stamina", "Configuracoes salvas automaticamente por jogo", true)
        UI.addToggle(acc1, "Nao Ficar Cansado (Auto-Sprint)", "Mantem velocidade minima e stamina no maximo", universal.autoSprint, function(v) universal:setAutoSprint(v) end)
        UI.addToggle(acc1, "Travar Velocidade (WalkSpeed)", "Impede que o jogo resete sua velocidade", universal.lockSpeed, function(v) universal.lockSpeed = v end)
        UI.addSlider(acc1, "Velocidade (WalkSpeed)", 16, 120, gp.walkSpeed or 16, 1, "", function(v)
            universal.walkSpeed = v
            profiles:setGameSetting(game.PlaceId, "walkSpeed", v)
        end)
        UI.addToggle(acc1, "Travar Pulo (JumpPower)", "Mantem altura de pulo personalizada", universal.lockJump, function(v) universal.lockJump = v end)
        UI.addSlider(acc1, "Altura do Pulo", 50, 200, gp.jumpPower or 50, 2, "", function(v)
            universal.jumpPower = v
            profiles:setGameSetting(game.PlaceId, "jumpPower", v)
        end)
        UI.addToggle(acc1, "Pulo Infinito (Infinite Jump)", "Permite pular novamente no ar", universal.infJump, function(v) universal.infJump = v end)
        UI.addToggle(acc1, "BunnyHop (Auto-Jump)", "Salta em sequencia ao segurar Espaco", universal.bunnyHop, function(v) universal:setBunnyHop(v) end)
        UI.addToggle(acc1, "Auto Clicker (F6)", "Cliques continuos no centro/mouse", universal.autoClick, function(v) universal:setAutoClick(v) end)
        UI.addSlider(acc1, "Velocidade Auto Clicker", 1, 60, gp.autoClickCps or 18, 1, " CPS", function(v)
            universal.autoClickCps = v
            profiles:setGameSetting(game.PlaceId, "autoClickCps", v)
        end)

        local acc2 = UI.addAccordion(mFly, "Voo, Noclip & Gravidade", "Mobilidade avancada", true)
        UI.addToggle(acc2, "Fly Livre [VIP] (F7)", "Controle 3D com WASD + Espaco/Shift", universal.fly, function(v) universal:setFly(v) end, { premium = true })
        UI.addSlider(acc2, "Velocidade do Fly [VIP]", 20, 150, gp.flySpeed or 60, 2, "", function(v)
            universal.flySpeed = v
            profiles:setGameSetting(game.PlaceId, "flySpeed", v)
        end, { premium = true })
        UI.addToggle(acc2, "Noclip [VIP] (F8)", "Atravessa paredes sem colisao", universal.noclip, function(v) universal.noclip = v end, { premium = true })
        UI.addToggle(acc2, "Click-TP (Ctrl + Clique)", "Teleporta exatamente para onde o cursor aponta", universal.clickTp, function(v) universal:setClickTp(v) end)
        UI.addToggle(acc2, "Andar no Ar (AirWalk)", "Cria plataforma invisivel sob seus pes", universal.airWalk, function(v) universal:setAirWalk(v) end)
        UI.addSlider(acc2, "Gravidade do Mundo", 20, 250, 196, 4, "", function(v) universal:setGravity(v) end)
        UI.addActionCard(acc2, "Dash Rapido (Impulso)", "Impulso para frente na direcao da camera", "Dash >", function() universal:doDash() end)
        UI.addActionCard(acc2, "Respawn no Mesmo Lugar", "Reseta o personagem e retorna a sua posicao", "Respawn", function() universal:respawnInPlace() end)

        local acc3 = UI.addAccordion(mProt, "Protecoes, AFK & Desempenho", "Estabilidade e otimizacao de FPS", true)
        UI.addToggle(acc3, "Interacao Instantanea (Sem Segurar E)", "Ativa ProximityPrompts imediatamente", universal.instantInteract, function(v) universal:setInstantInteract(v) end)
        UI.addToggle(acc3, "Anti-Fling (Sem Empurroes)", "Evita arremessos por colisao de outros jogadores", universal.antiFling, function(v) universal:setAntiFling(v) end)
        UI.addToggle(acc3, "Anti-Void (Salva-Queda)", "Retorna a ultima posicao firme ao cair do mapa", universal.antiVoid, function(v) universal:setAntiVoid(v) end)
        UI.addToggle(acc3, "Anti-Sit (Nao Sentar)", "Impede sentar automaticamente em cadeiras/veiculos", universal.antiSit, function(v) universal:setAntiSit(v) end)
        UI.addToggle(acc3, "Auto-Reequipar Ferramenta", "Reequipa o ultimo item caso seja desequipado", universal.autoReequip, function(v) universal:setAutoReequip(v) end)
        UI.addToggle(acc3, "Anti-AFK Inteligente", "Evita desconexao automatica por inatividade", universal.antiAfk, function(v) universal.antiAfk = v end)
        UI.addActionCard(acc3, "FPS Boost Instantaneo", "Reduz sombras e particulas no mapa", "Otimizar", function() universal:applyFpsBoost() end)
        UI.addActionCard(acc3, "Modo Ultra-FPS (Batata)", "Simplifica texturas para desempenho maximo", "Aplicar", function() universal:applyUltraFps() end)
        UI.addSlider(acc3, "Desbloquear FPS (FPS Cap)", 30, 360, 120, 15, " FPS", function(v) universal:setFpsCap(v == 360 and 0 or v) end)
        local setAfkToggle
        _, setAfkToggle = UI.addToggle(acc3, "Modo AFK Render 3D Off", "Desliga renderizacao 3D p/ economizar GPU em farm", false, function(v)
            universal:setAfkEcoMode(v, S.ScreenGui, function()
                if setAfkToggle then setAfkToggle(false) end
            end)
        end)

        -- MACROS
        UI.addActionCard(mMacro, "Gravar / Parar Macro", "Registra teclado e cliques com coordenadas reais", "Gravar", function(_, sub, bdg)
            if not S.Macro.recording then
                S.Macro:startRecording()
                sub.Text = "Gravando! Clique novamente para encerrar."
                bdg.Text = "Parar"
                notify("Macro", "Gravacao iniciada!", "ok")
            else
                local n = S.Macro:stopRecording()
                sub.Text = "Eventos capturados: " .. tostring(n)
                bdg.Text = "Gravar"
                notify("Macro", "Gravacao salva (" .. tostring(n) .. " eventos)!", "ok")
            end
        end)
        UI.addActionCard(mMacro, "Reproduzir / Parar Macro", "Executa sua sequencia gravada", "Tocar", function(_, _, bdg)
            if not S.Macro.playing then
                local okM, errM = S.Macro:startPlayback(function() bdg.Text = "Tocar" end)
                if not okM then notify("Macro", errM, "warn") return end
                bdg.Text = "Parar"
                notify("Macro", "Reproduzindo macro!", "ok")
            else
                S.Macro:stopPlayback()
                bdg.Text = "Tocar"
                notify("Macro", "Macro parada.", "warn")
            end
        end)
        UI.addToggle(mMacro, "Repetir em Loop", "Reinicia automaticamente ao finalizar", S.Macro.loop, function(v) S.Macro.loop = v end)
        UI.addSlider(mMacro, "Velocidade da Macro", 0.5, 3.0, S.Macro.speed, 0.25, "x", function(v) S.Macro.speed = v end)
        UI.addActionCard(mMacro, "Limpar Macro", "Remove os eventos gravados na sessao", "Limpar", function()
            S.Macro:clear()
            notify("Macro", "Limpa!", "ok")
        end)
    end

    return Pages
end