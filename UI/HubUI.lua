-- VELYCH // UI/HubUI.lua
-- Shell principal modular Glassmorphism: Sidebar agrupada, Topbar + Ctrl+K Search, HUDs, Capsula e IA VELYCH acoplada.
return function(ctx)
    local HubUI = {}

    local Version = tostring(ctx.Version or "4.0")
    local Util = ctx.Util
    local Themes = ctx.Themes
    local Auth = ctx.Auth
    local ProfileMgr = ctx.ProfileMgr
    local GameDetector = ctx.GameDetector
    local Detected = ctx.Detected
    local PianoMod = ctx.PianoMod
    local PianoRecMod = ctx.PianoRecMod
    local SongLibrary = ctx.SongLibrary
    local PlaylistMgr = ctx.PlaylistMgr
    local MusicMod = ctx.MusicMod
    local UniversalMod = ctx.UniversalMod
    local WatermarkMod = ctx.WatermarkMod
    local ToastMod = ctx.ToastMod
    local MiniPlayerMod = ctx.MiniPlayerMod
    local MacroMod = ctx.MacroMod
    local CloudMod = ctx.CloudMod
    local StatsMod = ctx.StatsMod
    local VisualsMod = ctx.VisualsMod
    local ComponentsMod = ctx.ComponentsMod
    local Radar2DMod = ctx.Radar2DMod
    local ActiveListMod = ctx.ActiveListMod
    local AutopilotMod = ctx.AutopilotMod
    local VelychAIMod = ctx.VelychAIMod
    local VelychAIDispatcher = ctx.VelychAIDispatcher
    local FrostTokens = ctx.FrostTokens
    local ParticlePool = ctx.ParticlePool
    local AuthLauncherMod = ctx.AuthLauncher
    local PrimaryPagesMod = ctx.PrimaryPages
    local WorldPagesMod = ctx.WorldPages
    local StudioPagesMod = ctx.StudioPages
    local RemoteConfig = ctx.RemoteConfig or {}

    local function cloneThemeInto(dst, src)
        for k in pairs(dst) do dst[k] = nil end
        for k, v in pairs(src) do dst[k] = v end
        return dst
    end

    local function versionLessThan(curVer, minVer)
        local function parse(s)
            local out = {}
            for num in tostring(s or "0"):gmatch("%d+") do
                table.insert(out, tonumber(num) or 0)
            end
            return out
        end
        local a, b = parse(curVer), parse(minVer)
        for i = 1, math.max(#a, #b) do
            local va, vb = a[i] or 0, b[i] or 0
            if va ~= vb then return va < vb end
        end
        return false
    end

    function HubUI.start()
        local parentGui = Util.getGuiParent()
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "Velych_TempoHub"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.Parent = parentGui

        local auth = Auth.new()
        local profiles = ProfileMgr.new()
        local stats = StatsMod.new()
        local playlists = PlaylistMgr.new()
        local music = MusicMod.new()
        local engine = PianoMod.PianoEngine.new()
        local pianoRec = PianoRecMod.new()
        local macro = MacroMod.new()
        local visuals = VisualsMod.new()
        local universal = UniversalMod.new()

        -- Aplica configuracoes por jogo iniciais sem sobrescrever flags manuais
        local initGp = profiles:getGameProfile(game.PlaceId)
        universal.walkSpeed = tonumber(initGp.walkSpeed) or 16
        universal.jumpPower = tonumber(initGp.jumpPower) or 50
        universal.flySpeed = tonumber(initGp.flySpeed) or 60
        universal.autoClickCps = tonumber(initGp.autoClickCps) or 18
        universal.autoReinject = (profiles.data.autoReinject ~= false)

        -- Injeta musicas remotas marcadas como _remote para nao sujar TempoHub_MusicList.json
        if type(RemoteConfig.extraMusic) == "table" then
            for _, m in ipairs(RemoteConfig.extraMusic) do
                if type(m) == "table" and (m.source or m.id or m.url) and m.title then
                    table.insert(music.tracks, 1, {
                        title = tostring(m.title),
                        artist = tostring(m.artist or "Discord"),
                        category = tostring(m.category or "Discord"),
                        source = tostring(m.source or m.id or m.url),
                        kind = tostring(m.kind or "Discord"),
                        _remote = true
                    })
                end
            end
        end

        local initPreset = (auth.savedTheme and Themes.Presets[auth.savedTheme]) or Themes.getDefault()
        local THEME = cloneThemeInto({}, initPreset)
        local wpName = auth.savedWallpaper or THEME.DefaultWallpaper or "Minimalista"
        local glassDim = math.clamp(tonumber(profiles.data.uiOpacity) or 0.22, 0.08, 0.72)
        local uiScale = math.clamp(tonumber(profiles.data.uiScale) or 1.0, 0.8, 1.2)
        local unlockMouse = (profiles.data.unlockMouse ~= false)
        local streamerMode = (profiles.data.streamerMode == true)
        local staffDetector = (profiles.data.staffDetector == true)
        local staffAutoHop = (profiles.data.staffAutoHop == true)
        local previewFreeMode = false

        local alive = true
        local conns = {}
        local themeHooks = {}
        local S = {
            Version = Version,
            ScreenGui = screenGui,
            Util = Util,
            I18n = ctx.I18n,
            Ghost = ctx.GhostMod and ctx.GhostMod.new() or nil,
            SmartNav = ctx.SmartNavMod and ctx.SmartNavMod.new() or nil,
            RemoteCtrl = nil,
            Themes = Themes,
            GameDetector = GameDetector,
            Detected = Detected,
            ImportFn = ctx.ImportFn,
            Ascended = ctx.Ascended,
            Auth = auth,
            Account = nil,
            Profiles = profiles,
            Stats = stats,
            CloudMod = CloudMod,
            Universal = universal,
            Visuals = visuals,
            Macro = macro,
            Autopilot = nil,
            MusicMod = MusicMod,
            Music = music,
            PianoMod = PianoMod,
            PianoEngine = engine,
            AutoAccompany = ctx.AutoAccompanyMod and ctx.AutoAccompanyMod.new(PianoMod, engine) or nil,
            MusicalAura = ctx.MusicalAuraMod and ctx.MusicalAuraMod.new() or nil,
            Synthesia = ctx.SynthesiaMod and ctx.SynthesiaMod.create(screenGui, engine) or nil,
            PianoRecorder = pianoRec,
            Playlists = playlists,
            SongLibrary = SongLibrary,
            RemoteConfig = RemoteConfig,
            Conns = conns
        }
        S.RemoteCtrl = ctx.RemoteCtrlMod and ctx.RemoteCtrlMod.new(S) or nil

        local toastMgr = ToastMod.create(screenGui, THEME)

        local function playSfx(kind)
            Util.playSfx(kind, profiles.data.uiSfx ~= false)
        end

        local function notify(title, msg, kind)
            if not alive then return end
            if stats then stats:pushNotification(title, msg, kind) end
            playSfx("toast")
            if toastMgr then toastMgr.show(title, msg, kind) end
        end

        universal:setNotify(notify)

        local function hookTheme(fn)
            if type(fn) == "function" then
                table.insert(themeHooks, fn)
            end
        end

        local win, winDrag, sideDrag, poolFx, refreshBg
        local UI, capsuleApi, aiCtrl, watermark, miniPlayer, radar2d, activeList, autopilot
        local toggleMainFn = nil
        local buildCloudPayload = nil

        local function fullCleanup()
            if not alive then return end
            alive = false

            -- Backup opcional assincrono para nao travar Auto-Destruicao
            if profiles.data.autoCloudBackup == true and S.Account and S.Account.hubToken and buildCloudPayload then
                local accSnap = S.Account
                local payloadSnap = buildCloudPayload()
                task.spawn(function()
                    pcall(CloudMod.saveCloudConfig, accSnap, payloadSnap)
                end)
            end

            for _, c in ipairs(conns) do
                pcall(function() c:Disconnect() end)
            end
            conns = {}
            S.Conns = conns

            if UI and UI.cleanup then pcall(UI.cleanup) end
            if winDrag then pcall(winDrag.destroy) end
            if sideDrag then pcall(sideDrag.destroy) end
            if poolFx then pcall(poolFx.destroy) end
            if capsuleApi then pcall(capsuleApi.destroy) end
            if aiCtrl then pcall(aiCtrl.destroy) end
            if watermark then pcall(watermark.destroy) end
            if miniPlayer then pcall(miniPlayer.destroy) end
            if radar2d then pcall(radar2d.destroy) end
            if activeList then pcall(activeList.destroy) end
            if toastMgr then pcall(toastMgr.destroy) end

            if autopilot then pcall(function() autopilot:destroy() end) end
            if universal then pcall(function() universal:destroy() end) end
            if visuals then pcall(function() visuals:destroy() end) end
            if macro then pcall(function() macro:destroy() end) end
            if music then pcall(function() music:stop() end) end
            if engine then pcall(function() engine:stop() end) end
            if pianoRec then pcall(function() pianoRec:stop() end) end

            local env = (getgenv and getgenv()) or _G
            if env.TempoHubCleanup == fullCleanup then
                env.TempoHubCleanup = nil
            end

            if screenGui and screenGui.Parent then
                pcall(function() screenGui:Destroy() end)
            end
        end

        do
            local env = (getgenv and getgenv()) or _G
            env.TempoHubCleanup = fullCleanup
        end

        -- =========================================================
        -- SHELL PRINCIPAL APOS LOGIN + LAUNCHER
        -- =========================================================
        local function launchShell(account, selectedTab, openPiano, capsule)
            if not alive then return end
            capsuleApi = capsule
            S.Account = account

            if not account.isOwner then
                if RemoteConfig.maintenance == true then
                    notify("Manutencao Ativa", tostring(RemoteConfig.maintenanceMessage or "Hub pausado temporariamente."), "err")
                    task.delay(1.8, fullCleanup)
                    return
                end
                if RemoteConfig.minVersion and versionLessThan(Version, RemoteConfig.minVersion) then
                    notify("Atualizacao Obrigatoria", "Versao minima v" .. tostring(RemoteConfig.minVersion) .. " exigida. Reexecute o Loader!", "err")
                    task.delay(2.0, fullCleanup)
                    return
                end
            end

            local function hasPremium()
                if previewFreeMode then return false end
                return true -- TempoHub 100% Gratuito: todos os recursos liberados!
            end

            local function getDisplayUser()
                if streamerMode then return "STREAMER" end
                return (account and account.username) or "Usuario"
            end

            UI = ComponentsMod.create(THEME, hookTheme, hasPremium, notify, playSfx)
            S.UI = UI
            S.Alive = function() return alive and screenGui and screenGui.Parent ~= nil end
            S.HasPremium = hasPremium
            S.GetDisplayUser = getDisplayUser
            S.Notify = notify
            if ctx.Ascended and ctx.Ascended.setNotify then
                pcall(ctx.Ascended.setNotify, notify)
            end
            S.PlaySfx = playSfx
            S.GetTheme = function() return THEME end
            S.HookTheme = hookTheme

            -- Calcula dimensoes responsivas da janela principal (layout amplo estilo Velych Enterprise)
            local w0, h0, vp0 = FrostTokens.computeResponsiveWindowSize(824, 512, uiScale)
            local isMaximized = false

            win = Instance.new("Frame")
            win.Name = "Velych_MainWindow"
            win.Size = UDim2.new(0, w0, 0, h0)
            win.Position = UDim2.new(0.5, -math.floor(w0 * 0.5), 0.5, -math.floor(h0 * 0.5))
            win.BackgroundColor3 = THEME.Bg
            win.BackgroundTransparency = math.clamp(glassDim * 0.35 + 0.04, 0.04, 0.40)
            win.ClipsDescendants = true
            win.Active = true
            win.ZIndex = 4
            win.Parent = screenGui
            Util.corner(win, FrostTokens.Radius.Window)
            local winStroke = Util.stroke(win, THEME.Accent, 1.4, 0.24)

            -- Destrava cursor em jogos 1a pessoa quando aberto
            local modalBtn = Instance.new("TextButton")
            modalBtn.Size = UDim2.new(0, 1, 0, 1)
            modalBtn.BackgroundTransparency = 1
            modalBtn.Text = ""
            modalBtn.Modal = (unlockMouse and win.Visible)
            modalBtn.Parent = win

            local _, bgRef = FrostTokens.buildGlassBackdrop(
                win,
                THEME,
                Themes,
                function() return wpName end,
                function() return glassDim end
            )
            refreshBg = bgRef

            poolFx = ParticlePool.attach(win, {
                Theme = THEME,
                GetMode = function() return profiles.data.bgEffect or THEME.DefaultEffect or "NeonOrbs" end,
                IsEnabled = function() return true end,
                IsAlive = function() return alive and win.Parent ~= nil end,
                Count = 26,
                ZIndex = 22
            })

            -- Hairline superior roxo/violeta VELYCH
            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 2)
            topLine.BackgroundColor3 = THEME.Accent
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 24
            topLine.Parent = win
            local tlGrad = Instance.new("UIGradient")
            tlGrad.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.18, 0),
                NumberSequenceKeypoint.new(0.82, 0),
                NumberSequenceKeypoint.new(1, 1)
            })
            tlGrad.Parent = topLine

            -- =========================================================
            -- SIDEBAR ESQUERDA FIXA (186px)
            -- =========================================================
            local SIDE_W = 186
            local sidebar = Instance.new("Frame")
            sidebar.Size = UDim2.new(0, SIDE_W, 1, 0)
            sidebar.BackgroundColor3 = THEME.Sidebar
            sidebar.BackgroundTransparency = THEME.IsLight and 0.14 or 0.22
            sidebar.BorderSizePixel = 0
            sidebar.ZIndex = 6
            sidebar.Parent = win

            local sideDiv = Instance.new("Frame")
            sideDiv.Size = UDim2.new(0, 1, 1, 0)
            sideDiv.Position = UDim2.new(1, -1, 0, 0)
            sideDiv.BackgroundColor3 = THEME.Border
            sideDiv.BackgroundTransparency = 0.42
            sideDiv.BorderSizePixel = 0
            sideDiv.ZIndex = 7
            sideDiv.Parent = sidebar

            local sideHeader = Instance.new("Frame")
            sideHeader.Size = UDim2.new(1, 0, 0, 56)
            sideHeader.BackgroundTransparency = 1
            sideHeader.Active = true
            sideHeader.ZIndex = 7
            sideHeader.Parent = sidebar

            local logoBadge = FrostTokens.makeLogoBadge(sideHeader, THEME, 32, UDim2.new(0, 12, 0.5, -16))

            local brandLbl = Instance.new("TextLabel")
            brandLbl.Size = UDim2.new(1, -86, 0, 16)
            brandLbl.Position = UDim2.new(0, 52, 0, 11)
            brandLbl.BackgroundTransparency = 1
            brandLbl.Text = FrostTokens.Brand
            brandLbl.Font = Enum.Font.GothamBlack
            brandLbl.TextSize = 14
            brandLbl.TextColor3 = THEME.Text
            brandLbl.TextXAlignment = Enum.TextXAlignment.Left
            brandLbl.ZIndex = 8
            brandLbl.Parent = sideHeader

            local subBrandLbl = Instance.new("TextLabel")
            subBrandLbl.Size = UDim2.new(1, -60, 0, 11)
            subBrandLbl.Position = UDim2.new(0, 52, 0, 29)
            subBrandLbl.BackgroundTransparency = 1
            subBrandLbl.Text = FrostTokens.Subtitle
            subBrandLbl.Font = Enum.Font.GothamBold
            subBrandLbl.TextSize = 8
            subBrandLbl.TextColor3 = THEME.Accent2 or THEME.Accent
            subBrandLbl.TextXAlignment = Enum.TextXAlignment.Left
            subBrandLbl.ZIndex = 8
            subBrandLbl.Parent = sideHeader

            local verPill = Instance.new("TextLabel")
            verPill.Size = UDim2.new(0, 32, 0, 14)
            verPill.Position = UDim2.new(1, -40, 0, 12)
            verPill.BackgroundColor3 = THEME.Accent
            verPill.BackgroundTransparency = 0.80
            verPill.Text = "v" .. Version
            verPill.Font = Enum.Font.GothamBold
            verPill.TextSize = 8
            verPill.TextColor3 = THEME.Accent2 or THEME.Accent
            verPill.ZIndex = 8
            verPill.Parent = sideHeader
            Util.corner(verPill, 5)

            local navScroll = Instance.new("ScrollingFrame")
            navScroll.Size = UDim2.new(1, 0, 1, -114)
            navScroll.Position = UDim2.new(0, 0, 0, 56)
            navScroll.BackgroundTransparency = 1
            navScroll.BorderSizePixel = 0
            navScroll.ScrollBarThickness = 2
            navScroll.ScrollBarImageColor3 = THEME.Accent
            navScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
            navScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            navScroll.ZIndex = 7
            navScroll.Parent = sidebar
            Util.pad(navScroll, 2, 8, 8, 8)
            local navLay = Instance.new("UIListLayout")
            navLay.Padding = UDim.new(0, 3)
            navLay.SortOrder = Enum.SortOrder.LayoutOrder
            navLay.Parent = navScroll

            -- Card inferior de Perfil na Sidebar (com barra XP estilo Velych)
            local profCard = Instance.new("Frame")
            profCard.Size = UDim2.new(1, -16, 0, 52)
            profCard.Position = UDim2.new(0, 8, 1, -60)
            profCard.BackgroundColor3 = THEME.Card
            profCard.BackgroundTransparency = 0.14
            profCard.ZIndex = 8
            profCard.Parent = sidebar
            Util.corner(profCard, 10)
            local profStroke = Util.stroke(profCard, THEME.Border, 1, 0.30)

            local profAv = Instance.new("ImageLabel")
            profAv.Size = UDim2.new(0, 30, 0, 30)
            profAv.Position = UDim2.new(0, 8, 0, 8)
            profAv.BackgroundColor3 = THEME.Input
            profAv.BorderSizePixel = 0
            profAv.ZIndex = 9
            profAv.Parent = profCard
            Util.corner(profAv, 15)
            Util.stroke(profAv, THEME.Accent, 1.2, 0.20)
            task.spawn(function()
                local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                if lp then
                    local okT, uri = pcall(function()
                        return Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                    end)
                    if okT and uri and profAv and profAv.Parent then profAv.Image = uri end
                end
            end)

            local profUserLbl = Instance.new("TextLabel")
            profUserLbl.Size = UDim2.new(1, -48, 0, 14)
            profUserLbl.Position = UDim2.new(0, 44, 0, 7)
            profUserLbl.BackgroundTransparency = 1
            profUserLbl.Text = getDisplayUser()
            profUserLbl.Font = Enum.Font.GothamBlack
            profUserLbl.TextSize = 10
            profUserLbl.TextColor3 = THEME.Text
            profUserLbl.TextXAlignment = Enum.TextXAlignment.Left
            profUserLbl.TextTruncate = Enum.TextTruncate.AtEnd
            profUserLbl.ZIndex = 9
            profUserLbl.Parent = profCard

            local profTierLbl = Instance.new("TextLabel")
            profTierLbl.Size = UDim2.new(1, -48, 0, 11)
            profTierLbl.Position = UDim2.new(0, 44, 0, 22)
            profTierLbl.BackgroundTransparency = 1
            profTierLbl.Text = tostring(account.tier or "Premium") .. " • AGARTHA"
            profTierLbl.Font = Enum.Font.GothamBold
            profTierLbl.TextSize = 8
            profTierLbl.TextColor3 = THEME.Warn or THEME.Accent2
            profTierLbl.TextXAlignment = Enum.TextXAlignment.Left
            profTierLbl.TextTruncate = Enum.TextTruncate.AtEnd
            profTierLbl.ZIndex = 9
            profTierLbl.Parent = profCard

            local xpBg = Instance.new("Frame")
            xpBg.Size = UDim2.new(1, -16, 0, 4)
            xpBg.Position = UDim2.new(0, 8, 1, -9)
            xpBg.BackgroundColor3 = THEME.Input
            xpBg.BorderSizePixel = 0
            xpBg.ZIndex = 9
            xpBg.Parent = profCard
            Util.corner(xpBg, 2)

            local xpFill = Instance.new("Frame")
            xpFill.Size = UDim2.new(0.84, 0, 1, 0)
            xpFill.BackgroundColor3 = THEME.Accent
            xpFill.BorderSizePixel = 0
            xpFill.ZIndex = 10
            xpFill.Parent = xpBg
            Util.corner(xpFill, 2)

            -- =========================================================
            -- TOPBAR + BUSCA RAPIDA (CTRL+K) + CONTROLES
            -- =========================================================
            local TOP_H = 46
            local topbar = Instance.new("Frame")
            topbar.Size = UDim2.new(1, -SIDE_W, 0, TOP_H)
            topbar.Position = UDim2.new(0, SIDE_W, 0, 0)
            topbar.BackgroundTransparency = 1
            topbar.Active = true
            topbar.ZIndex = 7
            topbar.Parent = win

            local topDiv = Instance.new("Frame")
            topDiv.Size = UDim2.new(1, 0, 0, 1)
            topDiv.Position = UDim2.new(0, 0, 1, -1)
            topDiv.BackgroundColor3 = THEME.Border
            topDiv.BackgroundTransparency = 0.45
            topDiv.BorderSizePixel = 0
            topDiv.ZIndex = 7
            topDiv.Parent = topbar

            local topTitleLbl = Instance.new("TextLabel")
            topTitleLbl.Size = UDim2.new(1, -306, 0, 16)
            topTitleLbl.Position = UDim2.new(0, 14, 0, 7)
            topTitleLbl.BackgroundTransparency = 1
            topTitleLbl.Text = "Principal"
            topTitleLbl.Font = Enum.Font.GothamBold
            topTitleLbl.TextSize = 13
            topTitleLbl.TextColor3 = THEME.Text
            topTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
            topTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
            topTitleLbl.ZIndex = 8
            topTitleLbl.Parent = topbar

            local topGameLbl = Instance.new("TextLabel")
            topGameLbl.Size = UDim2.new(1, -306, 0, 11)
            topGameLbl.Position = UDim2.new(0, 14, 0, 26)
            topGameLbl.BackgroundTransparency = 1
            topGameLbl.Text = "Injetado com sucesso • Conexao Estavel"
            topGameLbl.Font = Enum.Font.GothamSemibold
            topGameLbl.TextSize = 9
            topGameLbl.TextColor3 = THEME.Success or Color3.fromRGB(52, 211, 153)
            topGameLbl.TextXAlignment = Enum.TextXAlignment.Left
            topGameLbl.TextTruncate = Enum.TextTruncate.AtEnd
            topGameLbl.ZIndex = 8
            topGameLbl.Parent = topbar
            task.spawn(function()
                while alive and topGameLbl and topGameLbl.Parent do
                    local pingMs = 0
                    pcall(function()
                        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                        if lp and lp.GetNetworkPing then
                            pingMs = math.floor(lp:GetNetworkPing() * 1000 + 0.5)
                        end
                    end)
                    topGameLbl.Text = string.format("Injetado com sucesso • Conexao Estavel (%dms) • %s", pingMs, tostring(Detected.gameName or "Roblox"))
                    task.wait(2)
                end
            end)

            local quickSearch = Instance.new("TextBox")
            quickSearch.Size = UDim2.new(0, 178, 0, 26)
            quickSearch.Position = UDim2.new(1, -284, 0.5, -13)
            quickSearch.BackgroundColor3 = THEME.Input
            quickSearch.BackgroundTransparency = 0.20
            quickSearch.PlaceholderText = "Buscar (Ctrl+K)..."
            quickSearch.Text = ""
            quickSearch.Font = Enum.Font.Gotham
            quickSearch.TextSize = 10
            quickSearch.TextColor3 = THEME.Text
            quickSearch.PlaceholderColor3 = THEME.SubText
            quickSearch.TextXAlignment = Enum.TextXAlignment.Left
            quickSearch.ClearTextOnFocus = false
            quickSearch.ZIndex = 9
            quickSearch.Parent = topbar
            Util.corner(quickSearch, 7)
            local qsStroke = Util.stroke(quickSearch, THEME.Border, 1, 0.42)
            Util.pad(quickSearch, 0, 9, 0, 9)
            quickSearch.Focused:Connect(function() Util.tween(qsStroke, 0.12, { Color = THEME.Accent, Transparency = 0.1 }) end)
            quickSearch.FocusLost:Connect(function() Util.tween(qsStroke, 0.12, { Color = THEME.Border, Transparency = 0.42 }) end)

            local ctrlBtns = {}
            local function mkWinBtn(sym, xOff, cb)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, 26, 0, 24)
                b.Position = UDim2.new(1, xOff, 0.5, -12)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 0.28
                b.Text = sym
                b.Font = Enum.Font.GothamBold
                b.TextSize = 12
                b.TextColor3 = THEME.SubText
                b.AutoButtonColor = false
                b.ZIndex = 9
                b.Parent = topbar
                Util.corner(b, 6)
                b.MouseEnter:Connect(function()
                    Util.tween(b, 0.12, { BackgroundTransparency = 0.08, TextColor3 = THEME.Text })
                end)
                b.MouseLeave:Connect(function()
                    Util.tween(b, 0.12, { BackgroundTransparency = 0.28, TextColor3 = THEME.SubText })
                end)
                b.MouseButton1Click:Connect(function()
                    playSfx("click")
                    cb()
                end)
                table.insert(ctrlBtns, b)
                return b
            end

            local function anchorAI()
                if aiCtrl then
                    aiCtrl.anchorToMenu(win.Position, win.Size, win.Visible)
                end
            end

            local function setMenuOpen(open)
                win.Visible = (open == true)
                modalBtn.Modal = (unlockMouse and win.Visible)
                if capsuleApi then capsuleApi.setOpenState(win.Visible) end
                anchorAI()
            end
            toggleMainFn = function()
                setMenuOpen(not win.Visible)
            end

            mkWinBtn("−", -96, function()
                setMenuOpen(false)
            end)
            mkWinBtn("□", -66, function()
                isMaximized = not isMaximized
                local cam = workspace.CurrentCamera
                local vp = (cam and cam.ViewportSize) or vp0
                if isMaximized then
                    local mw = math.min(920, math.max(560, vp.X - 60))
                    local mh = math.min(620, math.max(420, vp.Y - 76))
                    Util.tween(win, 0.22, {
                        Size = UDim2.new(0, mw, 0, mh),
                        Position = UDim2.new(0.5, -math.floor(mw * 0.5), 0.5, -math.floor(mh * 0.5))
                    }, Enum.EasingStyle.Quint)
                else
                    local rw, rh = FrostTokens.computeResponsiveWindowSize(824, 512, uiScale)
                    Util.tween(win, 0.22, {
                        Size = UDim2.new(0, rw, 0, rh),
                        Position = UDim2.new(0.5, -math.floor(rw * 0.5), 0.5, -math.floor(rh * 0.5))
                    }, Enum.EasingStyle.Quint)
                end
                task.delay(0.24, anchorAI)
            end)
            mkWinBtn("×", -36, function()
                setMenuOpen(false)
                notify("VELYCH", "Menu recolhido para a Capsula! Use Self-Destruct em Atalhos para encerrar.", "ok")
            end)

            winDrag = Util.makeDraggable(topbar, win, anchorAI)
            sideDrag = Util.makeDraggable(sideHeader, win, anchorAI)

            -- =========================================================
            -- AREA DE CONTEUDO + PAGINAS ORGANIZADAS
            -- =========================================================
            local contentArea = Instance.new("Frame")
            contentArea.Size = UDim2.new(1, -SIDE_W, 1, -TOP_H)
            contentArea.Position = UDim2.new(0, SIDE_W, 0, TOP_H)
            contentArea.BackgroundTransparency = 1
            contentArea.ClipsDescendants = true
            contentArea.ZIndex = 6
            contentArea.Parent = win

            local pages = {}
            local navItems = {}
            local activeTab = "Principal"
            local navOrderSeq = 0
            local navHeaders = {}

            local function addNavHeader(label)
                navOrderSeq = navOrderSeq + 1
                local h = Instance.new("TextLabel")
                h.Size = UDim2.new(1, 0, 0, 18)
                h.BackgroundTransparency = 1
                h.LayoutOrder = navOrderSeq
                h.Text = "  " .. string.upper(label)
                h.Font = Enum.Font.GothamBold
                h.TextSize = 8
                h.TextColor3 = THEME.SubText
                h.TextXAlignment = Enum.TextXAlignment.Left
                h.TextYAlignment = Enum.TextYAlignment.Bottom
                h.ZIndex = 8
                h.Parent = navScroll
                table.insert(navHeaders, h)
            end

            local function createCategoryPage(id, label, glyph)
                navOrderSeq = navOrderSeq + 1
                local pg = Instance.new("ScrollingFrame")
                pg.Name = "Page_" .. id
                pg.Size = UDim2.new(1, 0, 1, 0)
                pg.BackgroundTransparency = 1
                pg.BorderSizePixel = 0
                pg.ScrollBarThickness = 3
                pg.ScrollBarImageColor3 = THEME.Accent
                pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
                pg.CanvasSize = UDim2.new(0, 0, 0, 0)
                pg.Visible = false
                pg.ZIndex = 7
                pg.Parent = contentArea
                Util.pad(pg, 8, 12, 16, 12)
                local pLay = Instance.new("UIListLayout")
                pLay.Padding = UDim.new(0, 7)
                pLay.SortOrder = Enum.SortOrder.LayoutOrder
                pLay.Parent = pg
                pages[id] = pg

                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, 0, 0, 30)
                btn.BackgroundColor3 = THEME.Card
                btn.BackgroundTransparency = 1
                btn.LayoutOrder = navOrderSeq
                btn.Text = ""
                btn.AutoButtonColor = false
                btn.ZIndex = 8
                btn.Parent = navScroll
                Util.corner(btn, 7)

                local bar = Instance.new("Frame")
                bar.Size = UDim2.new(0, 3, 0, 16)
                bar.Position = UDim2.new(0, 3, 0.5, -8)
                bar.BackgroundColor3 = THEME.Accent
                bar.BackgroundTransparency = 1
                bar.BorderSizePixel = 0
                bar.ZIndex = 9
                bar.Parent = btn
                Util.corner(bar, 2)

                local icLbl = Instance.new("TextLabel")
                icLbl.Size = UDim2.new(0, 20, 1, 0)
                icLbl.Position = UDim2.new(0, 10, 0, 0)
                icLbl.BackgroundTransparency = 1
                icLbl.Text = glyph or "•"
                icLbl.Font = Enum.Font.GothamBold
                icLbl.TextSize = 11
                icLbl.TextColor3 = THEME.SubText
                icLbl.ZIndex = 9
                icLbl.Parent = btn

                local tLbl = Instance.new("TextLabel")
                tLbl.Size = UDim2.new(1, -36, 1, 0)
                tLbl.Position = UDim2.new(0, 32, 0, 0)
                tLbl.BackgroundTransparency = 1
                tLbl.Text = label
                tLbl.Font = Enum.Font.GothamSemibold
                tLbl.TextSize = 10
                tLbl.TextColor3 = THEME.SubText
                tLbl.TextXAlignment = Enum.TextXAlignment.Left
                tLbl.TextTruncate = Enum.TextTruncate.AtEnd
                tLbl.ZIndex = 9
                tLbl.Parent = btn

                navItems[id] = { btn = btn, bar = bar, ic = icLbl, lbl = tLbl, label = label }

                btn.MouseEnter:Connect(function()
                    if activeTab ~= id then
                        Util.tween(btn, 0.12, { BackgroundTransparency = 0.65 })
                        Util.tween(tLbl, 0.12, { TextColor3 = THEME.Text })
                    end
                end)
                btn.MouseLeave:Connect(function()
                    if activeTab ~= id then
                        Util.tween(btn, 0.12, { BackgroundTransparency = 1 })
                        Util.tween(tLbl, 0.12, { TextColor3 = THEME.SubText })
                    end
                end)
                btn.MouseButton1Click:Connect(function()
                    playSfx("click")
                    S.SwitchTab(id)
                end)
                return pg
            end

            -- Sistema seguro de filtro de busca na aba ativa (sem afetar sub-abas estruturais)
            local searchHidden = {}
            local function restoreSearchFilter()
                for obj in pairs(searchHidden) do
                    if obj and obj.Parent then obj.Visible = true end
                end
                searchHidden = {}
            end

            local function applyQuickFilter(rawQuery)
                restoreSearchFilter()
                local q = tostring(rawQuery or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
                if q == "" then return end
                local curPg = pages[activeTab]
                if not curPg then return end
                for _, desc in ipairs(curPg:GetDescendants()) do
                    if (desc:IsA("TextButton") or desc:IsA("Frame")) and desc.Visible then
                        local isContainer = desc:FindFirstChildOfClass("UIListLayout")
                            or desc:FindFirstChildOfClass("UIGridLayout")
                            or desc:FindFirstChildOfClass("ScrollingFrame")
                        if not isContainer and desc:FindFirstChildOfClass("TextLabel") then
                            local matched = false
                            for _, sub in ipairs(desc:GetDescendants()) do
                                if sub:IsA("TextLabel") and sub.Text:lower():find(q, 1, true) then
                                    matched = true
                                    break
                                end
                            end
                            if not matched then
                                searchHidden[desc] = true
                                desc.Visible = false
                            end
                        end
                    end
                end
            end

            quickSearch:GetPropertyChangedSignal("Text"):Connect(function()
                applyQuickFilter(quickSearch.Text)
            end)

            local function resolveTabId(tabName)
                if pages[tabName] then return tabName end
                if tabName == Detected.tabName or tabName == "Jogo" or tabName == "Jogo Atual" then
                    return "Jogo"
                elseif tabName == "Sobre" or tabName == "Config" then
                    return "Configuracoes"
                elseif tabName == "Midia" then
                    return "Midia & Piano"
                elseif tabName == "Scripts" then
                    return "Scripts & Social"
                elseif tabName == "IA" then
                    return "IA Velych"
                end
                return "Principal"
            end

            function S.SwitchTab(tabName)
                local targetId = resolveTabId(tabName)
                activeTab = targetId
                restoreSearchFilter()
                if quickSearch.Text ~= "" then
                    quickSearch.Text = ""
                end

                for id, pg in pairs(pages) do
                    local isAct = (id == targetId)
                    pg.Visible = isAct
                    if isAct then
                        pg.Position = UDim2.new(0, 10, 0, 0)
                        Util.tween(pg, 0.18, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
                    end
                end

                for id, item in pairs(navItems) do
                    local isAct = (id == targetId)
                    Util.tween(item.btn, 0.14, {
                        BackgroundColor3 = THEME.Accent,
                        BackgroundTransparency = isAct and 0.80 or 1
                    })
                    Util.tween(item.bar, 0.14, {
                        BackgroundColor3 = THEME.Accent2 or THEME.Accent,
                        BackgroundTransparency = isAct and 0 or 1
                    })
                    item.ic.TextColor3 = isAct and (THEME.Accent2 or THEME.Accent) or THEME.SubText
                    item.lbl.TextColor3 = isAct and THEME.Text or THEME.SubText
                    if isAct then
                        topTitleLbl.Text = item.label
                    end
                end
            end

            -- =========================================================
            -- CONTROLES DE TEMA, OPACIDADE, ESCALA, PARTICULAS & ESTADO
            -- =========================================================
            local function refreshShellTheme()
                win.BackgroundColor3 = THEME.Bg
                win.BackgroundTransparency = math.clamp(glassDim * 0.45 + 0.04, 0.06, 0.48)
                winStroke.Color = THEME.Border
                topLine.BackgroundColor3 = THEME.Accent
                sidebar.BackgroundColor3 = THEME.Sidebar
                sidebar.BackgroundTransparency = THEME.IsLight and 0.14 or 0.22
                sideDiv.BackgroundColor3 = THEME.Border
                brandLbl.TextColor3 = THEME.Text
                subBrandLbl.TextColor3 = THEME.Accent2 or THEME.Accent
                verPill.BackgroundColor3 = THEME.Accent
                verPill.TextColor3 = THEME.Accent2 or THEME.Accent
                navScroll.ScrollBarImageColor3 = THEME.Accent
                profCard.BackgroundColor3 = THEME.Card
                profStroke.Color = THEME.Border
                profUserLbl.Text = getDisplayUser()
                profUserLbl.TextColor3 = THEME.Text
                profTierLbl.TextColor3 = THEME.Accent2 or THEME.Accent
                topDiv.BackgroundColor3 = THEME.Border
                topTitleLbl.TextColor3 = THEME.Text
                topGameLbl.TextColor3 = THEME.SubText
                quickSearch.BackgroundColor3 = THEME.Input
                quickSearch.TextColor3 = THEME.Text
                quickSearch.PlaceholderColor3 = THEME.SubText
                qsStroke.Color = THEME.Border
                logoBadge.refreshTheme(THEME)

                for _, h in ipairs(navHeaders) do h.TextColor3 = THEME.SubText end
                for _, b in ipairs(ctrlBtns) do
                    b.BackgroundColor3 = THEME.Card
                    b.TextColor3 = THEME.SubText
                end
                for id, pg in pairs(pages) do
                    pg.ScrollBarImageColor3 = THEME.Accent
                    local item = navItems[id]
                    if item then
                        local isAct = (id == activeTab)
                        item.btn.BackgroundColor3 = THEME.Accent
                        item.btn.BackgroundTransparency = isAct and 0.80 or 1
                        item.bar.BackgroundColor3 = THEME.Accent2 or THEME.Accent
                        item.ic.TextColor3 = isAct and (THEME.Accent2 or THEME.Accent) or THEME.SubText
                        item.lbl.TextColor3 = isAct and THEME.Text or THEME.SubText
                    end
                end

                if refreshBg then refreshBg(THEME) end
                if poolFx then poolFx.refreshTheme(THEME) end
                if toastMgr then toastMgr.refreshTheme(THEME) end
                if capsuleApi then capsuleApi.refreshTheme(THEME) end
                if aiCtrl then aiCtrl.refreshTheme(THEME) end
                if watermark then watermark.refreshTheme(THEME) end
                if miniPlayer then miniPlayer.refreshTheme(THEME) end
                if radar2d then radar2d.refreshTheme(THEME) end
                if activeList then activeList.refreshTheme(THEME) end

                for _, fn in ipairs(themeHooks) do
                    pcall(fn)
                end
            end

            function S.ApplyThemeByName(name, persist)
                local preset = Themes.Presets[name]
                if not preset then return end
                cloneThemeInto(THEME, preset)
                if persist ~= false then
                    auth:saveAppearance(THEME.Name, wpName)
                end
                refreshShellTheme()
            end

            function S.SetGlassOpacity(alpha)
                glassDim = math.clamp(tonumber(alpha) or 0.22, 0.08, 0.72)
                profiles.data.uiOpacity = glassDim
                profiles:save()
                refreshShellTheme()
            end

            function S.SetUiScale(sc)
                uiScale = math.clamp(tonumber(sc) or 1.0, 0.8, 1.2)
                profiles.data.uiScale = uiScale
                profiles:save()
                isMaximized = false
                local nw, nh = FrostTokens.computeResponsiveWindowSize(740, 486, uiScale)
                Util.tween(win, 0.18, {
                    Size = UDim2.new(0, nw, 0, nh),
                    Position = UDim2.new(0.5, -math.floor(nw * 0.5), 0.5, -math.floor(nh * 0.5))
                }, Enum.EasingStyle.Quint)
                task.delay(0.20, anchorAI)
            end

            function S.SetEffect(effName)
                profiles.data.bgEffect = tostring(effName or "NeonOrbs")
                profiles:save()
            end

            function S.GetWallpaper() return wpName end
            function S.SetWallpaper(name)
                wpName = tostring(name or "Minimalista")
                auth:saveAppearance(THEME.Name, wpName)
                if refreshBg then refreshBg(THEME) end
            end

            function S.GetUnlockMouse() return unlockMouse end
            function S.SetUnlockMouse(v)
                unlockMouse = (v == true)
                profiles.data.unlockMouse = unlockMouse
                profiles:save()
                modalBtn.Modal = (unlockMouse and win.Visible)
            end

            function S.GetStreamerMode() return streamerMode end
            function S.SetStreamerMode(v)
                streamerMode = (v == true)
                profiles.data.streamerMode = streamerMode
                profiles:save()
                profUserLbl.Text = getDisplayUser()
                if watermark then watermark.setVisible((profiles.data.watermark ~= false) and not streamerMode) end
                if activeList then activeList.setVisible((profiles.data.activeHud ~= false) and not streamerMode) end
            end

            function S.GetStaffDetector() return staffDetector end
            function S.SetStaffDetector(v)
                staffDetector = (v == true)
                profiles.data.staffDetector = staffDetector
                profiles:save()
            end

            function S.GetStaffAutoHop() return staffAutoHop end
            function S.SetStaffAutoHop(v)
                staffAutoHop = (v == true)
                profiles.data.staffAutoHop = staffAutoHop
                profiles:save()
            end

            function S.GetPreviewFree() return previewFreeMode end
            function S.SetPreviewFree(v)
                previewFreeMode = (v == true)
                profTierLbl.Text = previewFreeMode and "Free (Preview)" or tostring(account.tier or "Free")
            end

            local lastRadioSource = ""
            function S.PlayRadio(radioTbl)
                if type(radioTbl) ~= "table" or not radioTbl.source or radioTbl.source == "" then return end
                local src = tostring(radioTbl.source)
                lastRadioSource = src
                local tr = {
                    title = tostring(radioTbl.title or "Radio TempoHub"),
                    artist = "Transmissao Global",
                    source = src,
                    kind = src:match("^https?://") and "MP3" or "Roblox"
                }
                local okP, errP = music:playTrackObject(tr)
                if okP then
                    notify("Radio VELYCH", "Tocando agora: " .. tr.title, "ok")
                else
                    notify("Radio", tostring(errP), "warn")
                end
            end

            function S.ResetAllModules()
                visuals.cfg.enabled = false
                visuals.cfg.box = false
                visuals.cfg.name = false
                visuals.cfg.skeleton = false
                visuals.cfg.chinaHat = false
                visuals.cfg.footRing = false
                visuals:setTrail(false)
                visuals:setItemRadar(false)
                visuals:stopPullAll()
                visuals:setFreecam(false)
                visuals:setXRay(false)
                if autopilot then autopilot:stop() end
                universal:setAutoClick(false)
                universal:setAutoSprint(false)
                universal:setFly(false)
                universal.noclip = false
                universal.lockSpeed = false
                universal.lockJump = false
                universal.infJump = false
                if radar2d then radar2d.setVisible(false) end
            end

            S.FullCleanup = fullCleanup

            local capturingBind = nil
            local captureBadge = nil
            function S.StartCaptureBind(actionName, badgeLbl)
                capturingBind = actionName
                captureBadge = badgeLbl
                notify("Atalhos", "Pressione a nova tecla para " .. tostring(actionName) .. "...", "ok")
            end

            buildCloudPayload = function()
                return {
                    theme = THEME.Name,
                    wallpaper = wpName,
                    bgEffect = profiles.data.bgEffect,
                    uiOpacity = glassDim,
                    uiScale = uiScale,
                    lang = profiles.data.lang,
                    voiceName = profiles.data.voiceName,
                    welcomeVoice = profiles.data.welcomeVoice,
                    activeHud = profiles.data.activeHud,
                    watermark = profiles.data.watermark,
                    miniPlayer = profiles.data.miniPlayer,
                    uiSfx = profiles.data.uiSfx,
                    autoReinject = profiles.data.autoReinject,
                    savedScripts = profiles.data.savedScripts,
                    games = profiles.data.games,
                    slots = profiles.data.slots
                }
            end
            S.BuildCloudPayload = buildCloudPayload

            function S.ApplyCloudPayload(data)
                if type(data) ~= "table" then return end
                if type(data.savedScripts) == "table" then profiles.data.savedScripts = data.savedScripts end
                if type(data.games) == "table" then profiles.data.games = data.games end
                if type(data.slots) == "table" then profiles.data.slots = data.slots end
                if type(data.lang) == "string" then profiles.data.lang = data.lang end
                if type(data.voiceName) == "string" then profiles.data.voiceName = data.voiceName end
                if data.welcomeVoice ~= nil then profiles.data.welcomeVoice = (data.welcomeVoice == true) end
                if data.activeHud ~= nil then profiles.data.activeHud = (data.activeHud == true) end
                if data.watermark ~= nil then profiles.data.watermark = (data.watermark == true) end
                if data.miniPlayer ~= nil then profiles.data.miniPlayer = (data.miniPlayer == true) end
                if data.uiSfx ~= nil then profiles.data.uiSfx = (data.uiSfx == true) end
                if data.autoReinject ~= nil then profiles.data.autoReinject = (data.autoReinject == true) end
                if tonumber(data.uiOpacity) then
                    glassDim = math.clamp(tonumber(data.uiOpacity), 0.08, 0.72)
                    profiles.data.uiOpacity = glassDim
                end
                if tonumber(data.uiScale) then
                    S.SetUiScale(tonumber(data.uiScale))
                end
                if type(data.bgEffect) == "string" then
                    profiles.data.bgEffect = data.bgEffect
                end
                if type(data.wallpaper) == "string" then
                    wpName = data.wallpaper
                end
                profiles:save()
                if type(data.theme) == "string" and Themes.Presets[data.theme] then
                    S.ApplyThemeByName(data.theme, true)
                else
                    auth:saveAppearance(THEME.Name, wpName)
                    refreshShellTheme()
                end
                if aiCtrl then aiCtrl.refreshSavedScripts() end
            end

            -- =========================================================
            -- HUDS FLUTUANTES + AUTOPILOT + IA VELYCH ACOPLADA A DIREITA
            -- =========================================================
            watermark = WatermarkMod.create(screenGui, THEME, account, universal, S.Alive, S.GetStreamerMode)
            watermark.setVisible((profiles.data.watermark ~= false) and not streamerMode)
            S.Watermark = watermark

            miniPlayer = MiniPlayerMod.create(screenGui, THEME, music)
            miniPlayer.setVisible(profiles.data.miniPlayer ~= false)
            S.MiniPlayer = miniPlayer

            radar2d = Radar2DMod.create(screenGui, THEME, visuals, S.Alive)
            S.Radar2D = radar2d

            activeList = ActiveListMod.create(screenGui, THEME, function()
                local out = {}
                if visuals.cfg.enabled then table.insert(out, "ESP Master") end
                if visuals.cfg.chinaHat then table.insert(out, "China Hat") end
                if visuals.cfg.itemRadar then table.insert(out, "Radar Itens") end
                if universal.fly then table.insert(out, "Fly") end
                if universal.noclip then table.insert(out, "Noclip") end
                if universal.autoClick then table.insert(out, "AutoClick") end
                if universal.autoSprint then table.insert(out, "Auto-Sprint") end
                if universal.antiVoid then table.insert(out, "Anti-Void") end
                return out
            end, S.Alive)
            activeList.setVisible((profiles.data.activeHud ~= false) and not streamerMode)
            S.ActiveList = activeList

            autopilot = AutopilotMod.new(function(statusTxt)
                if aiCtrl then aiCtrl.setAutopilotStatus(statusTxt) end
            end)
            S.Autopilot = autopilot

            local function playSongByName(queryName)
                local q = tostring(queryName or ""):lower()
                if q == "" then return end
                for _, s in ipairs(SongLibrary.Songs) do
                    if s.title:lower():find(q, 1, true) then
                        if S.PlaySongByObj then S.PlaySongByObj(s) end
                        return
                    end
                end
            end

            aiCtrl = VelychAIMod.create({
                ScreenGui = screenGui,
                Theme = THEME,
                Account = account,
                Detected = Detected,
                CloudMod = CloudMod,
                Profiles = profiles,
                Autopilot = autopilot,
                GetContext = function()
                    return VelychAIDispatcher.buildContext({
                        Profiles = profiles,
                        Visuals = visuals,
                        Autopilot = autopilot
                    })
                end,
                OnActions = function(actions)
                    VelychAIDispatcher.handleActions(actions, {
                        Visuals = visuals,
                        Universal = universal,
                        Autopilot = autopilot,
                        Profiles = profiles,
                        Radar2D = radar2d,
                        Notify = notify,
                        HasPremium = hasPremium,
                        SetAfkEco = function(v) universal:setAfkEcoMode(v, screenGui) end,
                        SetEffect = S.SetEffect,
                        ApplyThemeByName = S.ApplyThemeByName,
                        PlaySongByName = playSongByName
                    })
                end,
                Notify = notify
            })
            S.VelychAI = aiCtrl

            -- =========================================================
            -- CONSTRUCAO ORGANIZADA DAS 12 CATEGORIAS NA SIDEBAR
            -- =========================================================
            addNavHeader("Menu")
            local pPrincipal = createCategoryPage("Principal", "Principal", FrostTokens.Glyphs.Principal)
            local pJogo = createCategoryPage("Jogo", Detected.tabName or "Jogo Atual", FrostTokens.Glyphs.Jogo)
            local pVisuais = createCategoryPage("Visuais", "Visuais", FrostTokens.Glyphs.Visuais)
            local pMovimento = createCategoryPage("Movimento", "Movimento", FrostTokens.Glyphs.Movimento)

            addNavHeader("Mundo")
            local pPlayer = createCategoryPage("Player", "Player", FrostTokens.Glyphs.Player)
            local pMundo = createCategoryPage("Mundo", "Mundo", FrostTokens.Glyphs.Mundo)
            local pTele = createCategoryPage("Teleporte", "Teleporte", FrostTokens.Glyphs.Teleporte)

            addNavHeader("Studio")
            local pMidia = createCategoryPage("Midia & Piano", "Midia", FrostTokens.Glyphs.Midia)
            local pScripts = createCategoryPage("Scripts & Social", "Scripts & Social", FrostTokens.Glyphs.Scripts)
            local pIA = createCategoryPage("IA Velych", "IA Velych", FrostTokens.Glyphs.IA)

            addNavHeader("Sistema")
            local pConfig = createCategoryPage("Configuracoes", "Config & Sobre", FrostTokens.Glyphs.Config)
            local pAdmin = account.isOwner and createCategoryPage("Admin", "Painel Dono", FrostTokens.Glyphs.Admin) or nil

            local primary = PrimaryPagesMod(S)
            local world = WorldPagesMod(S)
            local studio = StudioPagesMod(S)

            primary.buildPrincipal(pPrincipal)
            primary.buildGame(pJogo)
            primary.buildVisuals(pVisuais)
            primary.buildMovement(pMovimento)
            world.buildPlayer(pPlayer)
            world.buildWorld(pMundo)
            world.buildTeleport(pTele)
            studio.buildMediaPiano(pMidia)
            studio.buildScriptsSocial(pScripts)
            studio.buildVelychAI(pIA)
            studio.buildConfig(pConfig)
            if pAdmin then studio.buildAdmin(pAdmin) end

            -- =========================================================
            -- ATALHOS GLOBAIS + CTRL+K BUSCA + PANIC HIDE
            -- =========================================================
            local panicHidden = false
            local uis = Util.Services.UserInputService
            if uis then
                table.insert(conns, uis.InputBegan:Connect(function(inp, gp)
                    if not S.Alive() or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end

                    -- Captura de nova tecla de atalho
                    if capturingBind then
                        if inp.KeyCode == Enum.KeyCode.Unknown then return end
                        profiles:setKeybind(capturingBind, inp.KeyCode)
                        local _, keyLabel = profiles:getKeybind(capturingBind)
                        if captureBadge and captureBadge.Parent then
                            captureBadge.Text = tostring(keyLabel)
                        end
                        notify("Atalho Atualizado", tostring(capturingBind) .. " = " .. tostring(keyLabel), "ok")
                        capturingBind = nil
                        captureBadge = nil
                        return
                    end

                    -- Ctrl+K foca busca rapida dentro do menu aberto
                    if inp.KeyCode == Enum.KeyCode.K and win.Visible then
                        local ctrlDown = uis:IsKeyDown(Enum.KeyCode.LeftControl) or uis:IsKeyDown(Enum.KeyCode.RightControl)
                        if ctrlDown then
                            quickSearch:CaptureFocus()
                            return
                        end
                    end

                    if gp then return end
                    local kToggle = profiles:getKeybind("ToggleMenu")
                    local kPanic = profiles:getKeybind("PanicHide")
                    local kDestruct = profiles:getKeybind("SelfDestruct")
                    local kClick = profiles:getKeybind("AutoClick")
                    local kFly = profiles:getKeybind("Fly")
                    local kNoclip = profiles:getKeybind("Noclip")
                    local kEsp = profiles:getKeybind("PlayerEsp")

                    if kDestruct and inp.KeyCode == kDestruct then
                        fullCleanup()
                        return
                    end

                    if kPanic and inp.KeyCode == kPanic then
                        panicHidden = not panicHidden
                        if panicHidden then
                            win.Visible = false
                            modalBtn.Modal = false
                            if capsuleApi then capsuleApi.setVisible(false) end
                            if aiCtrl then aiCtrl.setVisible(false) end
                            if watermark then watermark.setVisible(false) end
                            if miniPlayer then miniPlayer.setVisible(false) end
                            if radar2d then radar2d.setVisible(false) end
                            if activeList then activeList.setVisible(false) end
                        else
                            if capsuleApi then capsuleApi.setVisible(true) end
                            if aiCtrl then aiCtrl.setVisible(true) end
                            if watermark then watermark.setVisible((profiles.data.watermark ~= false) and not streamerMode) end
                            if miniPlayer then miniPlayer.setVisible(profiles.data.miniPlayer ~= false) end
                            if activeList then activeList.setVisible((profiles.data.activeHud ~= false) and not streamerMode) end
                            setMenuOpen(true)
                        end
                        return
                    end

                    if kToggle and inp.KeyCode == kToggle then
                        if panicHidden then
                            panicHidden = false
                            if capsuleApi then capsuleApi.setVisible(true) end
                            if aiCtrl then aiCtrl.setVisible(true) end
                        end
                        setMenuOpen(not win.Visible)
                    elseif kClick and inp.KeyCode == kClick then
                        universal:setAutoClick(not universal.autoClick)
                    elseif kFly and inp.KeyCode == kFly then
                        if hasPremium() then universal:setFly(not universal.fly)
                        else notify("Recurso VIP", "Fly requer plano VIP.", "warn") end
                    elseif kNoclip and inp.KeyCode == kNoclip then
                        if hasPremium() then universal.noclip = not universal.noclip
                        else notify("Recurso VIP", "Noclip requer plano VIP.", "warn") end
                    elseif kEsp and inp.KeyCode == kEsp then
                        local nv = not visuals.cfg.enabled
                        visuals.cfg.enabled = nv
                        visuals.cfg.box = nv
                        visuals.cfg.name = nv
                        visuals.cfg.skeleton = nv
                    end
                end))
            end

            -- =========================================================
            -- WATCHDOG: HEARTBEAT + SESSAO ATIVA + CONFIG REMOTA/RADIO
            -- =========================================================
            task.spawn(function()
                local elapsed = 0
                while S.Alive() do
                    task.wait(15)
                    if not S.Alive() then break end
                    elapsed = elapsed + 15

                    if elapsed % 30 == 0 then
                        pcall(function() auth:sendHeartbeat(account, Detected, Version) end)
                    end

                    if elapsed % 60 == 0 then
                        local okSess, reason = auth:verifyActiveSession(Detected, Version)
                        if not okSess then
                            notify("Sessao Encerrada", tostring(reason or "Acesso revogado no servidor."), "err")
                            task.delay(1.6, fullCleanup)
                            break
                        end
                    end

                    if elapsed % 90 == 0 and ctx.FetchConfig then
                        local okCfg, latest = pcall(ctx.FetchConfig)
                        if okCfg and type(latest) == "table" then
                            S.RemoteConfig = latest
                            RemoteConfig = latest
                            if latest.maintenance == true and not account.isOwner then
                                notify("Manutencao Ativa", tostring(latest.maintenanceMessage or "Hub pausado temporariamente."), "err")
                                task.delay(1.8, fullCleanup)
                                break
                            end
                            if latest.minVersion and versionLessThan(Version, latest.minVersion) and not account.isOwner then
                                notify("Atualizacao Obrigatoria", "Versao minima v" .. tostring(latest.minVersion) .. " exigida. Reexecute o Loader!", "err")
                                task.delay(2.0, fullCleanup)
                                break
                            end
                            if profiles.data.radioSync == true and type(latest.radio) == "table" and latest.radio.source and latest.radio.source ~= "" then
                                if tostring(latest.radio.source) ~= lastRadioSource then
                                    S.PlayRadio(latest.radio)
                                end
                            end
                        end
                    end
                end
            end)

            -- HUD Flutuante: Atalhos Rapidos + FPS/Ping (canto inferior esquerdo, arrastavel)
            local quickHud = Instance.new("Frame")
            quickHud.Name = "Velych_QuickShortcutsHUD"
            quickHud.Size = UDim2.new(0, 172, 0, 86)
            quickHud.Position = UDim2.new(0, 14, 1, -100)
            quickHud.BackgroundColor3 = Color3.fromRGB(13, 12, 24)
            quickHud.BackgroundTransparency = 0.08
            quickHud.Active = true
            quickHud.ZIndex = 60
            quickHud.Parent = screenGui
            Util.corner(quickHud, 10)
            Util.stroke(quickHud, THEME.Accent, 1.2, 0.25)
            Util.makeDraggable(quickHud, quickHud)

            local qhHdr = Instance.new("TextLabel")
            qhHdr.Size = UDim2.new(1, -16, 0, 16)
            qhHdr.Position = UDim2.new(0, 8, 0, 6)
            qhHdr.BackgroundTransparency = 1
            qhHdr.Text = "ATALHOS RAPIDOS"
            qhHdr.Font = Enum.Font.GothamBlack
            qhHdr.TextSize = 9
            qhHdr.TextColor3 = THEME.Accent2 or THEME.Accent
            qhHdr.TextXAlignment = Enum.TextXAlignment.Left
            qhHdr.ZIndex = 61
            qhHdr.Parent = quickHud

            local qhBody = Instance.new("TextLabel")
            qhBody.Size = UDim2.new(1, -16, 0, 40)
            qhBody.Position = UDim2.new(0, 8, 0, 23)
            qhBody.BackgroundTransparency = 1
            qhBody.Text = "Menu: RightShift\nIA Velych: Insert\nFly: F7  •  Click: F6"
            qhBody.Font = Enum.Font.GothamSemibold
            qhBody.TextSize = 9
            qhBody.TextColor3 = THEME.SubText
            qhBody.TextXAlignment = Enum.TextXAlignment.Left
            qhBody.TextYAlignment = Enum.TextYAlignment.Top
            qhBody.ZIndex = 61
            qhBody.Parent = quickHud

            local qhPerf = Instance.new("TextLabel")
            qhPerf.Size = UDim2.new(1, -16, 0, 14)
            qhPerf.Position = UDim2.new(0, 8, 1, -18)
            qhPerf.BackgroundTransparency = 1
            qhPerf.Text = "FPS: 60 • Ping: --ms"
            qhPerf.Font = Enum.Font.GothamBold
            qhPerf.TextSize = 9
            qhPerf.TextColor3 = THEME.Success or Color3.fromRGB(52, 211, 153)
            qhPerf.TextXAlignment = Enum.TextXAlignment.Left
            qhPerf.ZIndex = 61
            qhPerf.Parent = quickHud

            task.spawn(function()
                local rs = game:GetService("RunService")
                local frames, lastT = 0, os.clock()
                local fpsConn = rs.RenderStepped:Connect(function() frames = frames + 1 end)
                table.insert(conns, fpsConn)
                while alive and qhPerf and qhPerf.Parent do
                    task.wait(1.5)
                    local now = os.clock()
                    local fps = math.floor(frames / math.max(0.1, now - lastT) + 0.5)
                    frames, lastT = 0, now
                    local pingMs = 0
                    pcall(function()
                        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                        if lp and lp.GetNetworkPing then pingMs = math.floor(lp:GetNetworkPing() * 1000 + 0.5) end
                    end)
                    qhPerf.Text = string.format("FPS: %d  •  Ping: %dms", fps, pingMs)
                end
            end)

            -- Abre aba escolhida no Launcher + posiciona IA VELYCH ao lado direito
            local startTab = openPiano and "Midia & Piano" or (selectedTab or "Principal")
            S.SwitchTab(startTab)
            setMenuOpen(true)
            notify("Menu carregado com sucesso!", "Velych v" .. Version .. " • Made in Agartha", "ok")
        end

        AuthLauncherMod(ctx).run({
            ScreenGui = screenGui,
            Theme = THEME,
            Profiles = profiles,
            GetWallpaper = function() return wpName end,
            GetGlassDim = function() return glassDim end,
            OnToggleCapsule = function()
                if toggleMainFn then toggleMainFn() end
            end,
            OnComplete = function(account, selectedTab, openPiano, capsule)
                launchShell(account, selectedTab, openPiano, capsule)
            end
        })
    end

    return HubUI
end
