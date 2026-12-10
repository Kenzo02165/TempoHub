return function(ctx)
    local HubVersion = ctx.Version or "3.2"
    local Util = ctx.Util
    local BaseUrl = ctx.BaseUrl
    local Themes = ctx.Themes
    local Auth = ctx.Auth
    local ProfileMgrMod = ctx.ProfileMgr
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
    local RemoteConfig = ctx.RemoteConfig or {}
    local FetchConfig = ctx.FetchConfig
    local ImportFn = ctx.ImportFn

    local HubUI = {}

    local function createScreen()
        local sg = Instance.new("ScreenGui")
        sg.Name = "TempoHub_Velych_V3"
        sg.ResetOnSpawn = false
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        sg.Parent = Util.getGuiParent()
        return sg
    end

    local function makeDraggable(handle, target)
        local dragging, dragStart, startPos
        handle.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = inp.Position
                startPos = target.Position
            end
        end)
        Util.Services.UserInputService.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local d = inp.Position - dragStart
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
        Util.Services.UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    local function resolveWallpaperUri(wpName)
        local fallback = (game.PlaceId and game.PlaceId > 0) and ("rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=512&h=512") or ""
        for _, wp in ipairs(Themes.Wallpapers) do
            if wp.name == wpName then
                if wp.path == "NONE" then return "" end
                if wp.path == nil then return fallback end
                return Util.loadRemoteAsset(wp.path, BaseUrl, fallback)
            end
        end
        return fallback
    end

    local function buildGlassBackdrop(parent, THEME, getWpName, getGlassDim)
        local layer = Instance.new("Frame")
        layer.Size = UDim2.new(1, 0, 1, 0)
        layer.BackgroundColor3 = THEME.Bg
        layer.BackgroundTransparency = 0
        layer.ClipsDescendants = true
        layer.ZIndex = 1
        layer.Parent = parent

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Crop
        img.ImageTransparency = 0
        img.ZIndex = 1
        img.Parent = layer

        local dim = Instance.new("Frame")
        dim.Size = UDim2.new(1, 0, 1, 0)
        dim.BackgroundColor3 = THEME.Bg
        dim.BackgroundTransparency = getGlassDim()
        dim.BorderSizePixel = 0
        dim.ZIndex = 2
        dim.Parent = layer

        local function refresh()
            layer.BackgroundColor3 = THEME.Bg
            dim.BackgroundColor3 = THEME.Bg
            dim.BackgroundTransparency = getGlassDim()
            local wp = getWpName()
            task.spawn(function()
                local uri = resolveWallpaperUri(wp)
                if img and img.Parent then
                    img.Image = uri
                    img.Visible = (uri ~= "")
                end
            end)
        end

        refresh()
        return layer, refresh
    end

    local function attachSnow(parent, isOnFn, isAliveFn, getModeFn)
        local layer = Instance.new("Frame")
        layer.Size = UDim2.new(1, 0, 1, 0)
        layer.BackgroundTransparency = 1
        layer.ClipsDescendants = true
        layer.ZIndex = 25
        layer.Parent = parent

        task.spawn(function()
            while isAliveFn() do
                local mode = getModeFn and getModeFn() or (isOnFn() and "Neve" or "Nenhum")
                layer.Visible = (mode ~= "Nenhum") and isOnFn()
                if layer.Visible and parent.Visible then
                    local f = Instance.new("Frame")
                    local sz = math.random(2, 5)
                    local sx = math.random(4, 96) / 100
                    f.Size = UDim2.new(0, sz, 0, sz)
                    f.BorderSizePixel = 0
                    f.ZIndex = 25
                    f.Parent = layer
                    Util.corner(f, sz)

                    if mode == "Brasas" then
                        f.Position = UDim2.new(sx, 0, 1, 8)
                        f.BackgroundColor3 = (math.random(1, 2) == 1) and Color3.fromRGB(255, 118, 52) or Color3.fromRGB(255, 195, 74)
                        f.BackgroundTransparency = math.random(10, 35) / 100
                        local dur = math.random(24, 46) / 10
                        Util.tween(f, dur, {
                            Position = UDim2.new(sx, math.random(-55, 55), 0, -12),
                            BackgroundTransparency = 1
                        }, Enum.EasingStyle.Sine)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    elseif mode == "Fogos" then
                        local sy = math.random(12, 75) / 100
                        local palette = {
                            Color3.fromRGB(255, 210, 72), Color3.fromRGB(245, 88, 178),
                            Color3.fromRGB(78, 218, 158), Color3.fromRGB(92, 182, 255)
                        }
                        f.Size = UDim2.new(0, math.random(3, 5), 0, math.random(3, 5))
                        f.Position = UDim2.new(sx, 0, sy, 0)
                        f.BackgroundColor3 = palette[math.random(1, #palette)]
                        f.BackgroundTransparency = 0.08
                        local ang = math.rad(math.random(0, 359))
                        local dist = math.random(28, 72)
                        local dur = math.random(8, 15) / 10
                        Util.tween(f, dur, {
                            Position = UDim2.new(sx, math.floor(math.cos(ang) * dist), sy, math.floor(math.sin(ang) * dist)),
                            BackgroundTransparency = 1
                        }, Enum.EasingStyle.Quad)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    elseif mode == "Estrelas" then
                        local sy = math.random(6, 94) / 100
                        f.Size = UDim2.new(0, math.random(2, 3), 0, math.random(2, 3))
                        f.Position = UDim2.new(sx, 0, sy, 0)
                        f.BackgroundColor3 = (math.random(1, 3) == 1) and Color3.fromRGB(130, 195, 255) or Color3.fromRGB(245, 248, 255)
                        f.BackgroundTransparency = 0.9
                        local dur = math.random(14, 28) / 10
                        Util.tween(f, dur * 0.5, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Sine)
                        task.delay(dur * 0.5, function()
                            if f and f.Parent then Util.tween(f, dur * 0.5, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine) end
                        end)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    else
                        -- Neve padrao
                        f.Position = UDim2.new(sx, 0, 0, -8)
                        f.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
                        f.BackgroundTransparency = math.random(20, 50) / 100
                        local dur = math.random(30, 55) / 10
                        Util.tween(f, dur, {
                            Position = UDim2.new(sx, math.random(-40, 40), 1, 12),
                            BackgroundTransparency = 1
                        }, Enum.EasingStyle.Linear)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    end
                end
                task.wait(0.16)
            end
        end)
        return layer
    end

    function HubUI.start()
        local screenGui = createScreen()
        local auth = Auth.new()
        local music = MusicMod.new()
        if type(RemoteConfig.extraMusic) == "table" then
            for _, m in ipairs(RemoteConfig.extraMusic) do
                if type(m) == "table" and m.title and m.source then
                    table.insert(music.tracks, 1, {
                        title = tostring(m.title),
                        source = tostring(m.source),
                        kind = tostring(m.kind or "Remoto")
                    })
                end
            end
        end

        local themeName = (auth.savedTheme and Themes.Presets[auth.savedTheme]) and auth.savedTheme or Themes.getDefault().Name
        local THEME = {}
        for k, v in pairs(Themes.Presets[themeName]) do THEME[k] = v end
        local currentWallpaper = auth.savedWallpaper or THEME.DefaultWallpaper or "Christmas Snow"
        local glassDim = 0.50
        local snowEnabled = (THEME.Snow == true)

        local stats = StatsMod and StatsMod.new() or nil
        -- Toasts + Central de Notificacoes
        local toastMgr = ToastMod and ToastMod.create(screenGui, THEME) or nil
        local function notify(title, msg, kind)
            if stats then stats:pushNotification(title, msg, kind) end
            if toastMgr then
                toastMgr.show(title, msg, kind, 3.6)
            end
        end

        local function makeLogoBadge(parent, sz, pos)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(0, sz, 0, sz)
            box.Position = pos
            box.BackgroundColor3 = THEME.Card
            box.ClipsDescendants = true
            box.ZIndex = 9
            box.Parent = parent
            Util.corner(box, math.floor(sz * 0.26))
            Util.stroke(box, THEME.Accent, 1.3)

            local fallbackTxt = Instance.new("TextLabel")
            fallbackTxt.Size = UDim2.new(1, 0, 1, 0)
            fallbackTxt.BackgroundTransparency = 1
            fallbackTxt.Text = "TH"
            fallbackTxt.Font = Enum.Font.GothamBlack
            fallbackTxt.TextSize = math.max(9, math.floor(sz * 0.42))
            fallbackTxt.TextColor3 = THEME.Accent
            fallbackTxt.ZIndex = 9
            fallbackTxt.Parent = box

            local img = Instance.new("ImageLabel")
            img.Size = UDim2.new(1, 0, 1, 0)
            img.BackgroundTransparency = 1
            img.ScaleType = Enum.ScaleType.Crop
            img.ZIndex = 10
            img.Parent = box
            Util.corner(img, math.floor(sz * 0.26))

            task.spawn(function()
                local uri = Util.loadRemoteAsset("Assets/logo_tempohub.jpg", BaseUrl, "")
                if uri ~= "" and img and img.Parent then
                    img.Image = uri
                    fallbackTxt.Visible = false
                end
            end)
            return box
        end

        local showLauncherStage -- Stage 2
        local launchMainMenu    -- Stage 3

        -- =================================================================
        -- ETAPA 1: LOGIN / REGISTRO (VIDRO TRANSLUCIDO + WALLPAPER + BORDAS)
        -- =================================================================
        local function showAuthStage()
            local alive = true
            local win = Instance.new("Frame")
            win.Size = UDim2.new(0, 410, 0, 400)
            win.Position = UDim2.new(0.5, -205, 0.5, -200)
            win.BackgroundColor3 = THEME.Bg
            win.ClipsDescendants = true
            win.Active = true
            win.Parent = screenGui
            Util.corner(win, 10)
            Util.stroke(win, THEME.Border, 1.8)
            makeDraggable(win, win)

            local topBar = Instance.new("Frame")
            topBar.Size = UDim2.new(1, 0, 0, 2)
            topBar.BackgroundColor3 = THEME.Accent
            topBar.BorderSizePixel = 0
            topBar.ZIndex = 12
            topBar.Parent = win

            buildGlassBackdrop(win, THEME, function() return currentWallpaper end, function() return 0.34 end)
            attachSnow(win, function() return snowEnabled end, function() return alive and win.Parent ~= nil end)

            local panel = Instance.new("Frame")
            panel.Size = UDim2.new(1, -28, 1, -28)
            panel.Position = UDim2.new(0, 14, 0, 14)
            panel.BackgroundColor3 = THEME.Sidebar
            panel.BackgroundTransparency = 0.24
            panel.ZIndex = 5
            panel.Parent = win
            Util.corner(panel, 8)
            Util.stroke(panel, THEME.Border, 1.2)

            local closeB = Instance.new("TextButton")
            closeB.Size = UDim2.new(0, 26, 0, 26)
            closeB.Position = UDim2.new(1, -34, 0, 8)
            closeB.BackgroundTransparency = 1
            closeB.Text = "×"
            closeB.Font = Enum.Font.Gotham
            closeB.TextSize = 18
            closeB.TextColor3 = THEME.SubText
            closeB.ZIndex = 8
            closeB.Parent = panel
            closeB.MouseButton1Click:Connect(function()
                alive = false
                music:destroy()
                screenGui:Destroy()
            end)

            local logo = Instance.new("TextLabel")
            logo.Size = UDim2.new(1, -50, 0, 24)
            logo.Position = UDim2.new(0, 18, 0, 16)
            logo.BackgroundTransparency = 1
            logo.Text = "VELYCH  //  TEMPOHUB"
            logo.Font = Enum.Font.GothamBold
            logo.TextSize = 15
            logo.TextColor3 = THEME.Text
            logo.TextXAlignment = Enum.TextXAlignment.Left
            logo.ZIndex = 7
            logo.Parent = panel

            local sub = Instance.new("TextLabel")
            sub.Size = UDim2.new(1, -36, 0, 16)
            sub.Position = UDim2.new(0, 18, 0, 39)
            sub.BackgroundTransparency = 1
            sub.Text = "Jogo: " .. Detected.gameName .. "  •  KeyAuth Online"
            sub.Font = Enum.Font.Gotham
            sub.TextSize = 10
            sub.TextColor3 = THEME.SubText
            sub.TextXAlignment = Enum.TextXAlignment.Left
            sub.TextTruncate = Enum.TextTruncate.AtEnd
            sub.ZIndex = 7
            sub.Parent = panel

            local seg = Instance.new("Frame")
            seg.Size = UDim2.new(1, -36, 0, 32)
            seg.Position = UDim2.new(0, 18, 0, 66)
            seg.BackgroundColor3 = THEME.Input
            seg.BackgroundTransparency = 0.2
            seg.ZIndex = 7
            seg.Parent = panel
            Util.corner(seg, 6)
            Util.stroke(seg, THEME.Border, 1)

            local segPill = Instance.new("Frame")
            segPill.Size = UDim2.new(0.5, -4, 1, -6)
            segPill.Position = UDim2.new(0, 3, 0, 3)
            segPill.BackgroundColor3 = THEME.Card
            segPill.ZIndex = 8
            segPill.Parent = seg
            Util.corner(segPill, 4)

            local tabLogin = Instance.new("TextButton")
            tabLogin.Size = UDim2.new(0.5, 0, 1, 0)
            tabLogin.BackgroundTransparency = 1
            tabLogin.Text = "Entrar"
            tabLogin.Font = Enum.Font.GothamSemibold
            tabLogin.TextSize = 11
            tabLogin.TextColor3 = THEME.Text
            tabLogin.ZIndex = 9
            tabLogin.Parent = seg

            local tabReg = Instance.new("TextButton")
            tabReg.Size = UDim2.new(0.5, 0, 1, 0)
            tabReg.Position = UDim2.new(0.5, 0, 0, 0)
            tabReg.BackgroundTransparency = 1
            tabReg.Text = "Registrar (1º Acesso)"
            tabReg.Font = Enum.Font.GothamSemibold
            tabReg.TextSize = 11
            tabReg.TextColor3 = THEME.SubText
            tabReg.ZIndex = 9
            tabReg.Parent = seg

            local function makeBox(ph, y)
                local b = Instance.new("TextBox")
                b.Size = UDim2.new(1, -36, 0, 36)
                b.Position = UDim2.new(0, 18, 0, y)
                b.BackgroundColor3 = THEME.Input
                b.BackgroundTransparency = 0.16
                b.PlaceholderText = ph
                b.Text = ""
                b.Font = Enum.Font.Gotham
                b.TextSize = 12
                b.TextColor3 = THEME.Text
                b.PlaceholderColor3 = THEME.SubText
                b.ClearTextOnFocus = false
                b.ZIndex = 7
                b.Parent = panel
                Util.corner(b, 6)
                local st = Util.stroke(b, THEME.Border, 1.2)
                Util.pad(b, 0, 10, 0, 10)
                b.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent }) end)
                b.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = THEME.Border }) end)
                return b
            end

            local userIn = makeBox("Usuario", 112)
            if auth.lastUser ~= "" then userIn.Text = auth.lastUser end
            local passIn = makeBox("Senha", 156)
            local keyIn = makeBox("Key de Ativacao (KeyAuth)", 200)

            local statusLbl = Instance.new("TextLabel")
            statusLbl.Size = UDim2.new(1, -36, 0, 18)
            statusLbl.Position = UDim2.new(0, 18, 0, 244)
            statusLbl.BackgroundTransparency = 1
            statusLbl.Text = ""
            statusLbl.Font = Enum.Font.GothamMedium
            statusLbl.TextSize = 11
            statusLbl.TextColor3 = THEME.Danger
            statusLbl.TextXAlignment = Enum.TextXAlignment.Left
            statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
            statusLbl.ZIndex = 7
            statusLbl.Parent = panel

            local notice = Instance.new("TextLabel")
            notice.Size = UDim2.new(1, -36, 0, 24)
            notice.Position = UDim2.new(0, 18, 1, -82)
            notice.BackgroundTransparency = 1
            notice.Text = "Ao entrar, usuario, jogo e HWID sao registrados para seguranca da licenca."
            notice.Font = Enum.Font.Gotham
            notice.TextSize = 9
            notice.TextColor3 = THEME.SubText
            notice.TextWrapped = true
            notice.TextXAlignment = Enum.TextXAlignment.Left
            notice.ZIndex = 7
            notice.Parent = panel

            local submitB = Instance.new("TextButton")
            submitB.Size = UDim2.new(1, -36, 0, 38)
            submitB.Position = UDim2.new(0, 18, 1, -50)
            submitB.BackgroundColor3 = THEME.Accent
            submitB.Text = "Entrar"
            submitB.Font = Enum.Font.GothamBold
            submitB.TextSize = 12
            submitB.TextColor3 = Color3.fromRGB(14, 16, 20)
            submitB.ZIndex = 7
            submitB.Parent = panel
            Util.corner(submitB, 6)

            local mode = auth:hasRegisteredAccount() and "login" or "register"
            local function setMode(m)
                mode = m
                statusLbl.Text = ""
                if mode == "login" then
                    Util.tween(segPill, 0.2, { Position = UDim2.new(0, 3, 0, 3) })
                    tabLogin.TextColor3 = THEME.Text
                    tabReg.TextColor3 = THEME.SubText
                    keyIn.Visible = false
                    submitB.Text = "Avancar para o Launcher"
                    Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 18, 0, 202) })
                else
                    Util.tween(segPill, 0.2, { Position = UDim2.new(0.5, 1, 0, 3) })
                    tabLogin.TextColor3 = THEME.SubText
                    tabReg.TextColor3 = THEME.Text
                    keyIn.Visible = true
                    submitB.Text = "Registrar e Abrir Launcher"
                    Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 18, 0, 244) })
                end
            end

            tabLogin.MouseButton1Click:Connect(function() setMode("login") end)
            tabReg.MouseButton1Click:Connect(function() setMode("register") end)
            setMode(mode)

            local busy = false
            submitB.MouseButton1Click:Connect(function()
                if busy then return end
                busy = true
                statusLbl.TextColor3 = THEME.Accent
                statusLbl.Text = "Validando licenca..."
                submitB.Text = "Autenticando..."

                task.spawn(function()
                    local ok, res
                    if mode == "login" then
                        ok, res = auth:login(userIn.Text, passIn.Text, Detected)
                    else
                        ok, res = auth:register(userIn.Text, passIn.Text, keyIn.Text, Detected)
                    end

                    if ok then
                        if RemoteConfig.maintenance == true and not res.isOwner then
                            busy = false
                            submitB.Text = (mode == "login") and "Avancar para o Launcher" or "Registrar e Abrir Launcher"
                            statusLbl.TextColor3 = THEME.Warn
                            statusLbl.Text = tostring(RemoteConfig.maintenanceMessage or "Hub em manutencao para atualizacao.")
                            return
                        end
                        local isBanned, banReason = auth:checkRemoteBan(RemoteConfig, res)
                        if isBanned then
                            busy = false
                            submitB.Text = (mode == "login") and "Avancar para o Launcher" or "Registrar e Abrir Launcher"
                            statusLbl.TextColor3 = THEME.Danger
                            statusLbl.Text = "Bloqueado: " .. tostring(banReason)
                            return
                        end
                        if type(RemoteConfig.minVersion) == "string" and RemoteConfig.minVersion ~= "" and not res.isOwner then
                            if tonumber(HubVersion) and tonumber(RemoteConfig.minVersion) and tonumber(HubVersion) < tonumber(RemoteConfig.minVersion) then
                                busy = false
                                submitB.Text = (mode == "login") and "Avancar para o Launcher" or "Registrar e Abrir Launcher"
                                statusLbl.TextColor3 = THEME.Warn
                                statusLbl.Text = tostring(RemoteConfig.updateMessage or ("Atualize para v" .. RemoteConfig.minVersion))
                                return
                            end
                        end
                        alive = false
                        passIn.Text = ""
                        keyIn.Text = ""
                        statusLbl.TextColor3 = THEME.Success
                        statusLbl.Text = "Acesso liberado!"
                        Util.tween(win, 0.22, { Size = UDim2.new(0, 360, 0, 340), BackgroundTransparency = 1 })
                        task.delay(0.22, function()
                            if win and win.Parent then win:Destroy() end
                            showLauncherStage(res)
                        end)
                    else
                        busy = false
                        submitB.Text = (mode == "login") and "Avancar para o Launcher" or "Registrar e Abrir Launcher"
                        statusLbl.TextColor3 = THEME.Danger
                        statusLbl.Text = tostring(res)
                        local orig = win.Position
                        Util.tween(win, 0.05, { Position = orig + UDim2.new(0, -6, 0, 0) })
                        task.delay(0.05, function() Util.tween(win, 0.05, { Position = orig + UDim2.new(0, 6, 0, 0) }) end)
                        task.delay(0.10, function() Util.tween(win, 0.06, { Position = orig }) end)
                    end
                end)
            end)
        end

        -- =================================================================
        -- ETAPA 2: LAUNCHER / INJETOR (PRE-CARREGA 95% -> BOTAO INJETAR)
        -- =================================================================
        showLauncherStage = function(account)
            local alive = true
            local selectedScriptTab = Detected.isPiano and "Piano" or Detected.tabName
            local openPianoOnInject = Detected.isPiano

            local win = Instance.new("Frame")
            win.Size = UDim2.new(0, 680, 0, 440)
            win.Position = UDim2.new(0.5, -340, 0.5, -220)
            win.BackgroundColor3 = THEME.Bg
            win.ClipsDescendants = true
            win.Active = true
            win.Parent = screenGui
            Util.corner(win, 10)
            Util.stroke(win, THEME.Border, 1.8)
            makeDraggable(win, win)

            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 2)
            topLine.BackgroundColor3 = THEME.Accent
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 12
            topLine.Parent = win

            local _, refreshWp = buildGlassBackdrop(win, THEME, function() return currentWallpaper end, function() return glassDim end)
            attachSnow(win, function() return snowEnabled end, function() return alive and win.Parent ~= nil end)

            -- Topbar Launcher
            local tb = Instance.new("Frame")
            tb.Size = UDim2.new(1, 0, 0, 42)
            tb.BackgroundColor3 = THEME.Sidebar
            tb.BackgroundTransparency = 0.25
            tb.BorderSizePixel = 0
            tb.ZIndex = 6
            tb.Parent = win
            Util.stroke(tb, THEME.Border, 1)

            local tTitle = Instance.new("TextLabel")
            tTitle.Size = UDim2.new(1, -180, 1, 0)
            tTitle.Position = UDim2.new(0, 16, 0, 0)
            tTitle.BackgroundTransparency = 1
            tTitle.Text = "VELYCH LAUNCHER  •  " .. account.username .. " [" .. account.tier .. "]"
            tTitle.Font = Enum.Font.GothamBold
            tTitle.TextSize = 12
            tTitle.TextColor3 = THEME.Text
            tTitle.TextXAlignment = Enum.TextXAlignment.Left
            tTitle.ZIndex = 7
            tTitle.Parent = tb

            local closeL = Instance.new("TextButton")
            closeL.Size = UDim2.new(0, 32, 0, 28)
            closeL.Position = UDim2.new(1, -38, 0.5, -14)
            closeL.BackgroundTransparency = 1
            closeL.Text = "×"
            closeL.Font = Enum.Font.Gotham
            closeL.TextSize = 17
            closeL.TextColor3 = THEME.SubText
            closeL.ZIndex = 7
            closeL.Parent = tb
            closeL.MouseButton1Click:Connect(function()
                alive = false
                music:destroy()
                screenGui:Destroy()
            end)

            -- Navegação lateral do Launcher
            local rail = Instance.new("Frame")
            rail.Size = UDim2.new(0, 152, 1, -114)
            rail.Position = UDim2.new(0, 12, 0, 52)
            rail.BackgroundColor3 = THEME.Sidebar
            rail.BackgroundTransparency = 0.28
            rail.ZIndex = 6
            rail.Parent = win
            Util.corner(rail, 8)
            Util.stroke(rail, THEME.Border, 1.2)
            Util.pad(rail, 8, 8, 8, 8)

            local railLay = Instance.new("UIListLayout")
            railLay.Padding = UDim.new(0, 5)
            railLay.Parent = rail

            local bodyBox = Instance.new("ScrollingFrame")
            bodyBox.Size = UDim2.new(1, -184, 1, -114)
            bodyBox.Position = UDim2.new(0, 172, 0, 52)
            bodyBox.BackgroundColor3 = THEME.Sidebar
            bodyBox.BackgroundTransparency = 0.28
            bodyBox.ScrollBarThickness = 3
            bodyBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
            bodyBox.CanvasSize = UDim2.new(0, 0, 0, 0)
            bodyBox.ZIndex = 6
            bodyBox.Parent = win
            Util.corner(bodyBox, 8)
            Util.stroke(bodyBox, THEME.Border, 1.2)
            Util.pad(bodyBox, 12, 12, 12, 12)
            local bLay = Instance.new("UIListLayout")
            bLay.Padding = UDim.new(0, 8)
            bLay.Parent = bodyBox

            local function clearBody()
                for _, c in ipairs(bodyBox:GetChildren()) do
                    if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
                end
            end

            local function makeLauncherCard(title, subTxt, badgeTxt, active, onClick)
                local c = Instance.new("TextButton")
                c.Size = UDim2.new(1, 0, 0, 54)
                c.BackgroundColor3 = THEME.Card
                c.BackgroundTransparency = active and 0.12 or 0.26
                c.Text = ""
                c.AutoButtonColor = false
                c.ZIndex = 7
                c.Parent = bodyBox
                Util.corner(c, 6)
                local st = Util.stroke(c, active and THEME.Accent or THEME.Border, active and 1.4 or 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -110, 0, 18)
                t.Position = UDim2.new(0, 12, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = title
                t.Font = Enum.Font.GothamBold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = c

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -110, 0, 16)
                s.Position = UDim2.new(0, 12, 0, 28)
                s.BackgroundTransparency = 1
                s.Text = subTxt
                s.Font = Enum.Font.Gotham
                s.TextSize = 10
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.TextTruncate = Enum.TextTruncate.AtEnd
                s.ZIndex = 7
                s.Parent = c

                local bdg = Instance.new("TextLabel")
                bdg.Size = UDim2.new(0, 88, 0, 22)
                bdg.Position = UDim2.new(1, -98, 0.5, -11)
                bdg.BackgroundColor3 = THEME.Input
                bdg.BackgroundTransparency = 0.2
                bdg.Text = badgeTxt
                bdg.Font = Enum.Font.GothamBold
                bdg.TextSize = 10
                bdg.TextColor3 = active and THEME.Accent or THEME.SubText
                bdg.ZIndex = 7
                bdg.Parent = c
                Util.corner(bdg, 5)
                Util.stroke(bdg, active and THEME.Accent or THEME.Border, 1)

                c.MouseEnter:Connect(function() Util.tween(st, 0.12, { Color = THEME.Accent }) end)
                c.MouseLeave:Connect(function() if not active then Util.tween(st, 0.12, { Color = THEME.Border }) end end)
                c.MouseButton1Click:Connect(function() if onClick then onClick() end end)
                return c
            end

            local currentCat = "Scripts"
            local renderLauncherBody -- forward

            local function addRailBtn(label, iconAsset)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 34)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 0.85
                b.Text = ""
                b.AutoButtonColor = false
                b.ZIndex = 7
                b.Parent = rail
                Util.corner(b, 6)

                local ic = Instance.new("ImageLabel")
                ic.Size = UDim2.new(0, 15, 0, 15)
                ic.Position = UDim2.new(0, 10, 0.5, -7)
                ic.BackgroundTransparency = 1
                ic.Image = iconAsset
                ic.ImageColor3 = Color3.new(1, 1, 1)
                ic.ImageTransparency = 0.3
                ic.ZIndex = 7
                ic.Parent = b

                local lb = Instance.new("TextLabel")
                lb.Size = UDim2.new(1, -36, 1, 0)
                lb.Position = UDim2.new(0, 32, 0, 0)
                lb.BackgroundTransparency = 1
                lb.Text = label
                lb.Font = Enum.Font.GothamSemibold
                lb.TextSize = 11
                lb.TextColor3 = THEME.Text
                lb.TextXAlignment = Enum.TextXAlignment.Left
                lb.ZIndex = 7
                lb.Parent = b

                b.MouseButton1Click:Connect(function()
                    currentCat = label
                    renderLauncherBody()
                end)
            end

            addRailBtn("Scripts", Util.Icons.Gamepad)
            addRailBtn("Novidades", Util.Icons.Crown)
            addRailBtn("Em Breve", Util.Icons.Shield)
            addRailBtn("Wallpapers", Util.Icons.Settings)
            addRailBtn("Perfil", Util.Icons.User)

            renderLauncherBody = function()
                clearBody()
                if currentCat == "Scripts" then
                    makeLauncherCard("Script Detectado: " .. Detected.tabName, "Otimizado para " .. Detected.gameName .. " (PlaceId " .. tostring(Detected.placeId) .. ")", "SELECIONADO", selectedScriptTab == Detected.tabName and not openPianoOnInject, function()
                        selectedScriptTab = Detected.tabName
                        openPianoOnInject = Detected.isPiano
                        renderLauncherBody()
                    end)
                    makeLauncherCard("Piano Concerto 61-Key", "Auto-Piano com Natal, Desenhos, Melancolicas, Anime e VP Sheets", "MUSICA", openPianoOnInject, function()
                        selectedScriptTab = "Piano"
                        openPianoOnInject = true
                        renderLauncherBody()
                    end)
                    makeLauncherCard("Universal Suite", "Auto Clicker (F6), Fly, ESP, WalkSpeed, Noclip, FPS Boost e Server Hop", "UNIVERSAL", selectedScriptTab == "Universal" and not openPianoOnInject, function()
                        selectedScriptTab = "Universal"
                        openPianoOnInject = false
                        renderLauncherBody()
                    end)
                    makeLauncherCard("Portal de Servidores", "Troque para Doors, MM2, Blox Fruits, Brookhaven, Blade Ball e mais", "PORTAL", selectedScriptTab == "Portal" and not openPianoOnInject, function()
                        selectedScriptTab = "Portal"
                        openPianoOnInject = false
                        renderLauncherBody()
                    end)
                elseif currentCat == "Novidades" then
                    local logs = (type(RemoteConfig.changelog) == "table" and #RemoteConfig.changelog > 0) and RemoteConfig.changelog or {
                        "v3.3 • Wallpapers corrigidos, Brasas/Estrelas, Aba Servidor, Macros, Radio Discord e UI SFX",
                        "v3.2 • Busca Online Audius MP3, Mini-Player, Modo Streamer e Teclado Visual Piano"
                    }
                    for i, note in ipairs(logs) do
                        makeLauncherCard("Atualizacao #" .. tostring(i), tostring(note), "NOVO", i == 1)
                    end
                elseif currentCat == "Em Breve" then
                    makeLauncherCard("Fisch • Auto-Cast & Sell", "Pesca automatica, radar de peixes raros e teleporte de ilhas", "EM BREVE", false)
                    makeLauncherCard("99 Nights in the Forest", "ESP de entidades, itens de sobrevivencia e fogueira", "EM BREVE", false)
                    makeLauncherCard("Cloud Configs", "Salve e carregue suas configuracoes na nuvem por jogo", "EM BREVE", false)
                    makeLauncherCard("Macro & Keybind Studio", "Grave sequencias personalizadas de teclas e atalhos", "EM BREVE", false)
                elseif currentCat == "Wallpapers" then
                    for _, wp in ipairs(Themes.Wallpapers) do
                        makeLauncherCard(wp.name, wp.desc, (currentWallpaper == wp.name) and "ATIVO" or "USAR", currentWallpaper == wp.name, function()
                            currentWallpaper = wp.name
                            auth.savedWallpaper = wp.name
                            auth:save()
                            refreshWp()
                            renderLauncherBody()
                        end)
                    end
                elseif currentCat == "Perfil" then
                    local lp = Util.Services.Players.LocalPlayer
                    makeLauncherCard(account.username .. " • " .. account.tier, "Roblox: " .. lp.Name .. " (ID " .. tostring(lp.UserId) .. ")", "ATIVO", true)
                    makeLauncherCard("Validade da Licenca", Util.formatRemaining(account.expiresAt), "KEYAUTH", false)
                    makeLauncherCard("HWID Vinculado", Util.getHwid(), "GUARD", false)
                end
            end

            renderLauncherBody()

            -- Barra Inferior de Pré-Injeção (0% -> 95% -> Clique INJETAR -> 100%)
            local foot = Instance.new("Frame")
            foot.Size = UDim2.new(1, -24, 0, 48)
            foot.Position = UDim2.new(0, 12, 1, -56)
            foot.BackgroundColor3 = THEME.Sidebar
            foot.BackgroundTransparency = 0.2
            foot.ZIndex = 6
            foot.Parent = win
            Util.corner(foot, 8)
            Util.stroke(foot, THEME.Border, 1.2)

            local pctLbl = Instance.new("TextLabel")
            pctLbl.Size = UDim2.new(1, -180, 0, 18)
            pctLbl.Position = UDim2.new(0, 12, 0, 6)
            pctLbl.BackgroundTransparency = 1
            pctLbl.Text = "Pre-carregando modulos... 0%"
            pctLbl.Font = Enum.Font.GothamMedium
            pctLbl.TextSize = 11
            pctLbl.TextColor3 = THEME.Text
            pctLbl.TextXAlignment = Enum.TextXAlignment.Left
            pctLbl.ZIndex = 7
            pctLbl.Parent = foot

            local barBg = Instance.new("Frame")
            barBg.Size = UDim2.new(1, -180, 0, 8)
            barBg.Position = UDim2.new(0, 12, 0, 29)
            barBg.BackgroundColor3 = THEME.Input
            barBg.ZIndex = 7
            barBg.Parent = foot
            Util.corner(barBg, 4)

            local barFill = Instance.new("Frame")
            barFill.Size = UDim2.new(0, 0, 1, 0)
            barFill.BackgroundColor3 = THEME.Accent
            barFill.BorderSizePixel = 0
            barFill.ZIndex = 8
            barFill.Parent = barBg
            Util.corner(barFill, 4)

            local injectBtn = Instance.new("TextButton")
            injectBtn.Size = UDim2.new(0, 152, 0, 34)
            injectBtn.Position = UDim2.new(1, -160, 0.5, -17)
            injectBtn.BackgroundColor3 = THEME.Card
            injectBtn.Text = "Aguarde..."
            injectBtn.Font = Enum.Font.GothamBold
            injectBtn.TextSize = 12
            injectBtn.TextColor3 = THEME.SubText
            injectBtn.ZIndex = 7
            injectBtn.Parent = foot
            Util.corner(injectBtn, 6)
            Util.stroke(injectBtn, THEME.Border, 1)

            local readyToInject = false
            task.spawn(function()
                local steps = {
                    { 25, "Verificando jogo: " .. Detected.tabName .. "..." },
                    { 58, "Preparando modulos e interface..." },
                    { 84, "Sincronizando perfil KeyAuth..." },
                    { 95, "95% pronto — Clique em INJETAR para finalizar" }
                }
                for _, st in ipairs(steps) do
                    if not alive then return end
                    pctLbl.Text = st[2]
                    Util.tween(barFill, 0.35, { Size = UDim2.new(st[1] / 100, 0, 1, 0) })
                    task.wait(0.32)
                end
                if not alive then return end
                readyToInject = true
                injectBtn.BackgroundColor3 = THEME.Accent
                injectBtn.TextColor3 = Color3.fromRGB(14, 16, 20)
                injectBtn.Text = "INJETAR (100%)"
            end)

            local injected = false
            injectBtn.MouseButton1Click:Connect(function()
                if not readyToInject or injected then return end
                injected = true
                injectBtn.Text = "Injetando..."
                pctLbl.Text = "Injetando 100% em " .. Detected.gameName .. "..."
                Util.tween(barFill, 0.32, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = THEME.Success })
                task.delay(0.38, function()
                    alive = false
                    Util.tween(win, 0.2, { Size = UDim2.new(0, 620, 0, 380), BackgroundTransparency = 1 })
                    task.delay(0.2, function()
                        if win and win.Parent then win:Destroy() end
                        -- Tela de Boas-Vindas (Splash animado)
                        local splash = Instance.new("Frame")
                        splash.Size = UDim2.new(0, 340, 0, 112)
                        splash.Position = UDim2.new(0.5, -170, 0.5, -56)
                        splash.BackgroundColor3 = THEME.Bg
                        splash.BackgroundTransparency = 0.08
                        splash.ZIndex = 95
                        splash.Parent = screenGui
                        Util.corner(splash, 12)
                        Util.stroke(splash, THEME.Accent, 1.6)

                        local sTitle = Instance.new("TextLabel")
                        sTitle.Size = UDim2.new(1, -24, 0, 26)
                        sTitle.Position = UDim2.new(0, 12, 0, 18)
                        sTitle.BackgroundTransparency = 1
                        sTitle.Text = "Bem-vindo, " .. tostring(account.username) .. "!"
                        sTitle.Font = Enum.Font.GothamBold
                        sTitle.TextSize = 16
                        sTitle.TextColor3 = THEME.Text
                        sTitle.ZIndex = 96
                        sTitle.Parent = splash

                        local lvl = stats and select(1, stats:getLevel()) or 1
                        local sSub = Instance.new("TextLabel")
                        sSub.Size = UDim2.new(1, -24, 0, 20)
                        sSub.Position = UDim2.new(0, 12, 0, 48)
                        sSub.BackgroundTransparency = 1
                        sSub.Text = "Nivel " .. tostring(lvl) .. "  •  " .. Detected.gameName
                        sSub.Font = Enum.Font.GothamMedium
                        sSub.TextSize = 12
                        sSub.TextColor3 = THEME.Accent
                        sSub.ZIndex = 96
                        sSub.Parent = splash

                        local sBar = Instance.new("Frame")
                        sBar.Size = UDim2.new(0, 0, 0, 3)
                        sBar.Position = UDim2.new(0, 18, 1, -18)
                        sBar.BackgroundColor3 = THEME.Accent
                        sBar.BorderSizePixel = 0
                        sBar.ZIndex = 96
                        sBar.Parent = splash
                        Util.corner(sBar, 2)
                        Util.tween(sBar, 0.85, { Size = UDim2.new(1, -36, 0, 3) })

                        task.delay(0.95, function()
                            if splash and splash.Parent then splash:Destroy() end
                            launchMainMenu(account, selectedScriptTab, openPianoOnInject)
                        end)
                    end)
                end)
            end)
        end

        -- =================================================================
        -- ETAPA 3: MENU IN-GAME REMODELADO (GLASS + BORDAS + MUSICA + EM BREVE)
        -- =================================================================
        launchMainMenu = function(account, initialTab, forcePiano)
            local engine = PianoMod.PianoEngine.new()
            local pianoRec = PianoRecMod and PianoRecMod.new() or nil
            local visuals = VisualsMod and VisualsMod.new() or nil
            local playlists = PlaylistMgr.new()
            local universal = UniversalMod.new()
            local macro = MacroMod and MacroMod.new() or nil
            universal:setNotify(notify)
            if stats then
                stats:recordLogin(function(ach)
                    notify("Conquista Desbloqueada!", ach.name .. " • " .. ach.desc, "ok")
                end)
            end

            local profiles = ProfileMgrMod.new()
            local gameProf = profiles:getGameProfile(game.PlaceId)
            universal.walkSpeed = gameProf.walkSpeed or 16
            universal.jumpPower = gameProf.jumpPower or 50
            universal.flySpeed = gameProf.flySpeed or 60
            universal.autoClickCps = gameProf.autoClickCps or 18
            local bgEffect = profiles.data.bgEffect or (snowEnabled and "Neve" or "Nenhum")

            local gameCleanup = {}
            local hubAlive = true
            local pianoVisible = forcePiano or Detected.isPiano
            local previewFreeMode = false

            local watermark = WatermarkMod.create(screenGui, THEME, account, universal, function() return hubAlive end, function() return profiles.data.streamerMode == true end)
            watermark.setVisible(profiles.data.watermark ~= false)

            local miniPlayer = MiniPlayerMod and MiniPlayerMod.create(screenGui, THEME, music) or nil
            if miniPlayer then
                miniPlayer.setVisible(profiles.data.miniPlayer ~= false)
            end

            local function hasPremium()
                if previewFreeMode then return false end
                return (account.isOwner == true) or (account.isPremium == true)
            end

            local NORMAL_SIZE = UDim2.new(0, 790, 0, 515)
            local EXPANDED_SIZE = UDim2.new(0, 930, 0, 595)
            local isExpanded, isMinimized = false, false

            local main = Instance.new("Frame")
            main.Size = UDim2.new(0, 730, 0, 470)
            main.Position = UDim2.new(0.5, -395, 0.5, -258)
            main.BackgroundColor3 = THEME.Bg
            main.ClipsDescendants = true
            main.Active = true
            main.Parent = screenGui
            Util.corner(main, 10)
            local mainStroke = Util.stroke(main, THEME.Border, 1.8)
            local mainTopAccent = Instance.new("Frame")
            mainTopAccent.Size = UDim2.new(1, 0, 0, 2)
            mainTopAccent.BackgroundColor3 = THEME.Accent
            mainTopAccent.BorderSizePixel = 0
            mainTopAccent.ZIndex = 16
            mainTopAccent.Parent = main
            Util.tween(main, 0.25, { Size = NORMAL_SIZE })

            local _, refreshWallpaper = buildGlassBackdrop(main, THEME, function() return currentWallpaper end, function() return glassDim end)
            attachSnow(main, function() return (bgEffect ~= "Nenhum") and not isMinimized end, function() return hubAlive end, function() return bgEffect end)

            -- Topbar translúcida com borda
            local topbar = Instance.new("Frame")
            topbar.Size = UDim2.new(1, 0, 0, 40)
            topbar.BackgroundColor3 = THEME.Sidebar
            topbar.BackgroundTransparency = 0.25
            topbar.BorderSizePixel = 0
            topbar.ZIndex = 6
            topbar.Parent = main
            makeDraggable(topbar, main)

            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 1)
            topLine.Position = UDim2.new(0, 0, 1, -1)
            topLine.BackgroundColor3 = THEME.Border
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 7
            topLine.Parent = topbar

            makeLogoBadge(topbar, 24, UDim2.new(0, 10, 0.5, -12))

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -346, 1, 0)
            titleLbl.Position = UDim2.new(0, 42, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.RichText = true
            titleLbl.Text = string.format("VELYCH // TEMPOHUB v%s  <font color='#9BA2B4'>•  %s</font>", HubVersion, Detected.gameName)
            titleLbl.Font = Enum.Font.GothamBold
            titleLbl.TextSize = 12
            titleLbl.TextColor3 = THEME.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
            titleLbl.ZIndex = 7
            titleLbl.Parent = topbar

            -- Busca Rapida no Topbar
            local quickSearch = Instance.new("TextBox")
            quickSearch.Size = UDim2.new(0, 170, 0, 24)
            quickSearch.Position = UDim2.new(1, -284, 0.5, -12)
            quickSearch.BackgroundColor3 = THEME.Input
            quickSearch.BackgroundTransparency = 0.2
            quickSearch.PlaceholderText = "Buscar aba..."
            quickSearch.Text = ""
            quickSearch.Font = Enum.Font.Gotham
            quickSearch.TextSize = 10
            quickSearch.TextColor3 = THEME.Text
            quickSearch.PlaceholderColor3 = THEME.SubText
            quickSearch.ClearTextOnFocus = false
            quickSearch.ZIndex = 8
            quickSearch.Parent = topbar
            Util.corner(quickSearch, 6)
            Util.stroke(quickSearch, THEME.Border, 1)
            Util.pad(quickSearch, 0, 8, 0, 8)

            local function makeWinBtn(txt, rightOff, isClose)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, 32, 0, 28)
                b.Position = UDim2.new(1, rightOff, 0.5, -14)
                b.BackgroundColor3 = isClose and THEME.Danger or THEME.Card
                b.BackgroundTransparency = 1
                b.Text = txt
                b.Font = Enum.Font.Gotham
                b.TextSize = 14
                b.TextColor3 = THEME.SubText
                b.ZIndex = 7
                b.Parent = topbar
                Util.corner(b, 5)
                b.MouseEnter:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = isClose and 0.15 or 0.4, TextColor3 = THEME.Text }) end)
                b.MouseLeave:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = 1, TextColor3 = THEME.SubText }) end)
                return b
            end

            local btnMin = makeWinBtn("—", -106, false)
            local btnMax = makeWinBtn("□", -72, false)
            local btnClose = makeWinBtn("×", -38, true)

            -- Body
            local body = Instance.new("Frame")
            body.Size = pianoVisible and UDim2.new(1, 0, 1, -96) or UDim2.new(1, 0, 1, -40)
            body.Position = UDim2.new(0, 0, 0, 40)
            body.BackgroundTransparency = 1
            body.ZIndex = 5
            body.Parent = main

            -- Sidebar Vidro + Mini Perfil no rodapé
            local sidebarWrap = Instance.new("Frame")
            sidebarWrap.Size = UDim2.new(0, 178, 1, 0)
            sidebarWrap.BackgroundColor3 = THEME.Sidebar
            sidebarWrap.BackgroundTransparency = 0.45
            sidebarWrap.BorderSizePixel = 0
            sidebarWrap.ZIndex = 6
            sidebarWrap.Parent = body

            local sideDiv = Instance.new("Frame")
            sideDiv.Size = UDim2.new(0, 1, 1, 0)
            sideDiv.Position = UDim2.new(1, -1, 0, 0)
            sideDiv.BackgroundColor3 = THEME.Border
            sideDiv.BorderSizePixel = 0
            sideDiv.ZIndex = 7
            sideDiv.Parent = sidebarWrap

            local sidebar = Instance.new("ScrollingFrame")
            sidebar.Size = UDim2.new(1, 0, 1, -58)
            sidebar.BackgroundTransparency = 1
            sidebar.BorderSizePixel = 0
            sidebar.ScrollBarThickness = 2
            sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
            sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
            sidebar.ZIndex = 7
            sidebar.Parent = sidebarWrap
            Util.pad(sidebar, 10, 8, 8, 8)

            local sideList = Instance.new("Frame")
            sideList.Size = UDim2.new(1, 0, 0, 0)
            sideList.AutomaticSize = Enum.AutomaticSize.Y
            sideList.BackgroundTransparency = 1
            sideList.ZIndex = 7
            sideList.Parent = sidebar
            local sLay = Instance.new("UIListLayout")
            sLay.Padding = UDim.new(0, 3)
            sLay.Parent = sideList

            local activePill = Instance.new("Frame")
            activePill.Size = UDim2.new(0, 3, 0, 16)
            activePill.Position = UDim2.new(0, 2, 0, 8)
            activePill.BackgroundColor3 = THEME.Accent
            activePill.BorderSizePixel = 0
            activePill.ZIndex = 10
            activePill.Parent = sidebar
            Util.corner(activePill, 2)

            -- Mini Perfil fixo no rodapé da Sidebar
            do
                local lp = Util.Services.Players.LocalPlayer
                local mini = Instance.new("Frame")
                mini.Size = UDim2.new(1, -14, 0, 46)
                mini.Position = UDim2.new(0, 7, 1, -52)
                mini.BackgroundColor3 = THEME.Card
                mini.BackgroundTransparency = 0.24
                mini.ZIndex = 7
                mini.Parent = sidebarWrap
                Util.corner(mini, 6)
                Util.stroke(mini, THEME.Border, 1)

                local av = Instance.new("ImageLabel")
                av.Size = UDim2.new(0, 30, 0, 30)
                av.Position = UDim2.new(0, 7, 0.5, -15)
                av.BackgroundColor3 = THEME.Input
                av.ZIndex = 8
                av.Parent = mini
                Util.corner(av, 15)
                Util.stroke(av, THEME.Accent, 1)
                task.spawn(function()
                    pcall(function()
                        av.Image = Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                    end)
                end)

                local un = Instance.new("TextLabel")
                un.Size = UDim2.new(1, -46, 0, 15)
                un.Position = UDim2.new(0, 43, 0, 7)
                un.BackgroundTransparency = 1
                un.Text = account.username
                un.Font = Enum.Font.GothamBold
                un.TextSize = 11
                un.TextColor3 = THEME.Text
                un.TextXAlignment = Enum.TextXAlignment.Left
                un.TextTruncate = Enum.TextTruncate.AtEnd
                un.ZIndex = 8
                un.Parent = mini

                local tr = Instance.new("TextLabel")
                tr.Size = UDim2.new(1, -46, 0, 13)
                tr.Position = UDim2.new(0, 43, 0, 23)
                tr.BackgroundTransparency = 1
                tr.Text = account.tier
                tr.Font = Enum.Font.GothamSemibold
                tr.TextSize = 9
                tr.TextColor3 = THEME.Accent
                tr.TextXAlignment = Enum.TextXAlignment.Left
                tr.ZIndex = 8
                tr.Parent = mini
            end

            -- Conteúdo Principal
            local contentArea = Instance.new("Frame")
            contentArea.Size = UDim2.new(1, -178, 1, 0)
            contentArea.Position = UDim2.new(0, 178, 0, 0)
            contentArea.BackgroundTransparency = 1
            contentArea.ClipsDescendants = true
            contentArea.ZIndex = 6
            contentArea.Parent = body

            -- Dock Piano (Oculto quando fora de modo Piano)
            local dock = Instance.new("Frame")
            dock.Size = UDim2.new(1, 0, 0, 56)
            dock.Position = UDim2.new(0, 0, 1, -56)
            dock.BackgroundColor3 = THEME.Sidebar
            dock.BackgroundTransparency = 0.2
            dock.BorderSizePixel = 0
            dock.Visible = pianoVisible
            dock.ZIndex = 7
            dock.Parent = main
            Util.stroke(dock, THEME.Border, 1)

            local nowTitle = Instance.new("TextLabel")
            nowTitle.Size = UDim2.new(0, 230, 0, 16)
            nowTitle.Position = UDim2.new(0, 14, 0, 8)
            nowTitle.BackgroundTransparency = 1
            nowTitle.Text = "Piano Pronto"
            nowTitle.Font = Enum.Font.GothamBold
            nowTitle.TextSize = 11
            nowTitle.TextColor3 = THEME.Text
            nowTitle.TextXAlignment = Enum.TextXAlignment.Left
            nowTitle.TextTruncate = Enum.TextTruncate.AtEnd
            nowTitle.ZIndex = 8
            nowTitle.Parent = dock

            local nowSub = Instance.new("TextLabel")
            nowSub.Size = UDim2.new(0, 230, 0, 14)
            nowSub.Position = UDim2.new(0, 14, 0, 24)
            nowSub.BackgroundTransparency = 1
            nowSub.Text = "Escolha uma musica"
            nowSub.Font = Enum.Font.Gotham
            nowSub.TextSize = 10
            nowSub.TextColor3 = THEME.SubText
            nowSub.TextXAlignment = Enum.TextXAlignment.Left
            nowSub.ZIndex = 8
            nowSub.Parent = dock

            local function makeDockB(txt, xOff, w, acc)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, w, 0, 26)
                b.Position = UDim2.new(0.5, xOff, 0, 9)
                b.BackgroundColor3 = acc and THEME.Accent or THEME.Card
                b.BackgroundTransparency = acc and 0 or 0.2
                b.Text = txt
                b.Font = Enum.Font.GothamBold
                b.TextSize = 11
                b.TextColor3 = acc and Color3.fromRGB(14, 16, 20) or THEME.Text
                b.ZIndex = 8
                b.Parent = dock
                Util.corner(b, 5)
                return b
            end

            local dPrev = makeDockB("|<", -68, 28, false)
            local dPlay = makeDockB("Play", -36, 46, true)
            local dStop = makeDockB("Stop", 14, 40, false)
            local dNext = makeDockB(">|", 58, 28, false)
            local dLoop = makeDockB("Loop: Off", 90, 64, false)

            local timeLbl = Instance.new("TextLabel")
            timeLbl.Size = UDim2.new(0, 88, 0, 14)
            timeLbl.Position = UDim2.new(1, -100, 0, 15)
            timeLbl.BackgroundTransparency = 1
            timeLbl.Text = "0:00 / 0:00"
            timeLbl.Font = Enum.Font.GothamMedium
            timeLbl.TextSize = 10
            timeLbl.TextColor3 = THEME.SubText
            timeLbl.TextXAlignment = Enum.TextXAlignment.Right
            timeLbl.ZIndex = 8
            timeLbl.Parent = dock

            local progBg = Instance.new("TextButton")
            progBg.Size = UDim2.new(1, -24, 0, 4)
            progBg.Position = UDim2.new(0, 12, 1, -9)
            progBg.BackgroundColor3 = THEME.Input
            progBg.Text = ""
            progBg.AutoButtonColor = false
            progBg.ZIndex = 8
            progBg.Parent = dock
            Util.corner(progBg, 2)

            local progFill = Instance.new("Frame")
            progFill.Size = UDim2.new(0, 0, 1, 0)
            progFill.BackgroundColor3 = THEME.Accent
            progFill.BorderSizePixel = 0
            progFill.ZIndex = 8
            progFill.Parent = progBg
            Util.corner(progFill, 2)

            -- Hooks de tema
            local themeHooks = {}
            local function hookTheme(fn) table.insert(themeHooks, fn) end
            hookTheme(function()
                main.BackgroundColor3 = THEME.Bg
                mainStroke.Color = THEME.Border
                mainTopAccent.BackgroundColor3 = THEME.Accent
                topbar.BackgroundColor3 = THEME.Sidebar
                topLine.BackgroundColor3 = THEME.Border
                sidebarWrap.BackgroundColor3 = THEME.Sidebar
                sideDiv.BackgroundColor3 = THEME.Border
                dock.BackgroundColor3 = THEME.Sidebar
                activePill.BackgroundColor3 = THEME.Accent
                progFill.BackgroundColor3 = THEME.Accent
                dPlay.BackgroundColor3 = THEME.Accent
                if watermark then watermark.refreshTheme(THEME) end
                refreshWallpaper()
            end)

            -- Páginas & Navegação
            local pages, navButtons, pianoTabs = {}, {}, {}
            local currentTab = nil

            local function createPage(name, headerTitle)
                local p = Instance.new("ScrollingFrame")
                p.Size = UDim2.new(1, 0, 1, 0)
                p.BackgroundTransparency = 1
                p.BorderSizePixel = 0
                p.ScrollBarThickness = 3
                p.ScrollBarImageColor3 = THEME.Border
                p.AutomaticCanvasSize = Enum.AutomaticSize.Y
                p.CanvasSize = UDim2.new(0, 0, 0, 0)
                p.Visible = false
                p.ZIndex = 7
                p.Parent = contentArea
                Util.pad(p, 14, 16, 14, 16)

                local lay = Instance.new("UIListLayout")
                lay.Padding = UDim.new(0, 6)
                lay.Parent = p

                local hdr = Instance.new("TextLabel")
                hdr.Size = UDim2.new(1, 0, 0, 26)
                hdr.BackgroundTransparency = 1
                hdr.Text = (headerTitle or name):upper()
                hdr.Font = Enum.Font.GothamBold
                hdr.TextSize = 14
                hdr.TextColor3 = THEME.Text
                hdr.TextXAlignment = Enum.TextXAlignment.Left
                hdr.ZIndex = 7
                hdr.Parent = p

                pages[name] = p
                return p
            end

            local function switchTab(name)
                if not pages[name] then return end
                currentTab = name
                for k, page in pairs(pages) do
                    if k == name then
                        page.Visible = true
                        page.Position = UDim2.new(0, 10, 0, 0)
                        Util.tween(page, 0.18, { Position = UDim2.new(0, 0, 0, 0) })
                    else
                        page.Visible = false
                    end
                end
                for k, btn in pairs(navButtons) do
                    local active = (k == name)
                    Util.tween(btn.frame, 0.14, { BackgroundTransparency = active and 0.25 or 1 })
                    btn.label.TextColor3 = active and THEME.Text or THEME.SubText
                    if btn.icon:IsA("ImageLabel") then
                        Util.tween(btn.icon, 0.14, { ImageTransparency = active and 0.02 or 0.34 })
                    end
                    if active and btn.frame.Visible then
                        task.defer(function()
                            if btn.frame.Parent then
                                local relY = btn.frame.AbsolutePosition.Y - sideList.AbsolutePosition.Y + 8
                                Util.tween(activePill, 0.2, { Position = UDim2.new(0, 2, 0, math.max(8, relY)) })
                            end
                        end)
                    end
                end
            end

            local function addNav(name, iconAsset, dotColor, isPianoTab)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 32)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 1
                b.Text = ""
                b.AutoButtonColor = false
                b.Visible = (not isPianoTab) or pianoVisible
                b.ZIndex = 8
                b.Parent = sideList
                Util.corner(b, 5)

                local ic
                if type(iconAsset) == "string" and iconAsset:sub(1, 13) == "rbxassetid://" then
                    ic = Instance.new("ImageLabel")
                    ic.Size = UDim2.new(0, 15, 0, 15)
                    ic.Position = UDim2.new(0, 11, 0.5, -7)
                    ic.BackgroundTransparency = 1
                    ic.Image = iconAsset
                    ic.ImageColor3 = Color3.new(1, 1, 1)
                    ic.ImageTransparency = 0.34
                    ic.ZIndex = 8
                    ic.Parent = b
                else
                    ic = Instance.new("TextLabel")
                    ic.Size = UDim2.new(0, 18, 1, 0)
                    ic.Position = UDim2.new(0, 10, 0, 0)
                    ic.BackgroundTransparency = 1
                    ic.Text = iconAsset
                    ic.Font = Enum.Font.GothamBold
                    ic.TextSize = 12
                    ic.TextColor3 = THEME.SubText
                    ic.ZIndex = 8
                    ic.Parent = b
                end

                local lb = Instance.new("TextLabel")
                lb.Size = UDim2.new(1, -40, 1, 0)
                lb.Position = UDim2.new(0, 34, 0, 0)
                lb.BackgroundTransparency = 1
                lb.Text = name
                lb.Font = Enum.Font.GothamMedium
                lb.TextSize = 11
                lb.TextColor3 = THEME.SubText
                lb.TextXAlignment = Enum.TextXAlignment.Left
                lb.TextTruncate = Enum.TextTruncate.AtEnd
                lb.ZIndex = 8
                lb.Parent = b

                if dotColor then
                    local dot = Instance.new("Frame")
                    dot.Size = UDim2.new(0, 5, 0, 5)
                    dot.Position = UDim2.new(1, -11, 0.5, -2)
                    dot.BackgroundColor3 = dotColor
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 8
                    dot.Parent = b
                    Util.corner(dot, 3)
                end

                b.MouseButton1Click:Connect(function() switchTab(name) end)
                navButtons[name] = { frame = b, icon = ic, label = lb }
                if isPianoTab then pianoTabs[name] = b end
            end

            local function setPianoVisible(show)
                pianoVisible = show
                for _, bf in pairs(pianoTabs) do bf.Visible = show end
                dock.Visible = show
                body.Size = show and UDim2.new(1, 0, 1, -96) or UDim2.new(1, 0, 1, -40)
                if not show and pianoTabs[currentTab] then switchTab("Portal") end
            end

            -- Componentes Compactos Translúcidos (Sem visual inchado de IA!)
            local UIBuilder = {}

            function UIBuilder.addToggle(parent, title, subtitle, defaultVal, callback, opts)
                local isPrem = opts and opts.premium
                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 38)
                row.BackgroundColor3 = THEME.Card
                row.BackgroundTransparency = 0.38
                row.Text = ""
                row.AutoButtonColor = false
                row.ZIndex = 7
                row.Parent = parent
                Util.corner(row, 6)
                local st = Util.stroke(row, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -66, 0, 16)
                t.Position = UDim2.new(0, 12, 0, 5)
                t.BackgroundTransparency = 1
                t.Text = isPrem and (title .. "  [VIP]") or title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 11
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = row

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -66, 0, 13)
                s.Position = UDim2.new(0, 12, 0, 20)
                s.BackgroundTransparency = 1
                s.Text = subtitle
                s.Font = Enum.Font.Gotham
                s.TextSize = 10
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.TextTruncate = Enum.TextTruncate.AtEnd
                s.ZIndex = 7
                s.Parent = row

                local state = defaultVal and true or false
                local track = Instance.new("Frame")
                track.Size = UDim2.new(0, 34, 0, 18)
                track.Position = UDim2.new(1, -46, 0.5, -9)
                track.BackgroundColor3 = state and THEME.Accent or THEME.Input
                track.ZIndex = 7
                track.Parent = row
                Util.corner(track, 9)
                Util.stroke(track, THEME.Border, 1)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 12, 0, 12)
                knob.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
                knob.BackgroundColor3 = state and Color3.fromRGB(14, 16, 20) or THEME.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 7
                knob.Parent = track
                Util.corner(knob, 6)

                row.MouseEnter:Connect(function() Util.tween(st, 0.12, { Color = THEME.Accent }) end)
                row.MouseLeave:Connect(function() Util.tween(st, 0.12, { Color = THEME.Border }) end)
                row.MouseButton1Click:Connect(function()
                    if isPrem and not hasPremium() then
                        notify("Premium", "Recurso exclusivo VIP / Dono.", "warn")
                        return
                    end
                    state = not state
                    Util.tween(track, 0.16, { BackgroundColor3 = state and THEME.Accent or THEME.Input })
                    Util.tween(knob, 0.16, {
                        Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
                        BackgroundColor3 = state and Color3.fromRGB(14, 16, 20) or THEME.Text
                    })
                    if callback then callback(state) end
                end)

                hookTheme(function()
                    row.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                    track.BackgroundColor3 = state and THEME.Accent or THEME.Input
                end)
            end

            function UIBuilder.addSlider(parent, title, minVal, maxVal, defaultVal, step, suffix, callback, opts)
                local isPrem = opts and opts.premium
                local box = Instance.new("Frame")
                box.Size = UDim2.new(1, 0, 0, 46)
                box.BackgroundColor3 = THEME.Card
                box.BackgroundTransparency = 0.38
                box.ZIndex = 7
                box.Parent = parent
                Util.corner(box, 6)
                local st = Util.stroke(box, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -85, 0, 16)
                t.Position = UDim2.new(0, 12, 0, 6)
                t.BackgroundTransparency = 1
                t.Text = isPrem and (title .. "  [VIP]") or title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 11
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = box

                local valL = Instance.new("TextLabel")
                valL.Size = UDim2.new(0, 70, 0, 16)
                valL.Position = UDim2.new(1, -82, 0, 6)
                valL.BackgroundTransparency = 1
                valL.Text = tostring(defaultVal) .. (suffix or "")
                valL.Font = Enum.Font.GothamBold
                valL.TextSize = 11
                valL.TextColor3 = THEME.Accent
                valL.TextXAlignment = Enum.TextXAlignment.Right
                valL.ZIndex = 7
                valL.Parent = box

                local track = Instance.new("TextButton")
                track.Size = UDim2.new(1, -24, 0, 5)
                track.Position = UDim2.new(0, 12, 0, 30)
                track.BackgroundColor3 = THEME.Input
                track.Text = ""
                track.AutoButtonColor = false
                track.ZIndex = 7
                track.Parent = box
                Util.corner(track, 3)

                local initR = (defaultVal - minVal) / (maxVal - minVal)
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(initR, 0, 1, 0)
                fill.BackgroundColor3 = THEME.Accent
                fill.BorderSizePixel = 0
                fill.ZIndex = 7
                fill.Parent = track
                Util.corner(fill, 3)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 12, 0, 12)
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Position = UDim2.new(initR, 0, 0.5, 0)
                knob.BackgroundColor3 = THEME.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 7
                knob.Parent = track
                Util.corner(knob, 6)

                local dragging = false
                local function upd(x)
                    local aw = track.AbsoluteSize.X
                    if aw <= 0 then return end
                    local r = math.clamp((x - track.AbsolutePosition.X) / aw, 0, 1)
                    local sn = math.clamp(math.floor(((minVal + r * (maxVal - minVal)) / step) + 0.5) * step, minVal, maxVal)
                    sn = math.floor(sn * 100 + 0.5) / 100
                    local fr = (sn - minVal) / (maxVal - minVal)
                    fill.Size = UDim2.new(fr, 0, 1, 0)
                    knob.Position = UDim2.new(fr, 0, 0.5, 0)
                    valL.Text = tostring(sn) .. (suffix or "")
                    if callback then callback(sn) end
                end

                track.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        if isPrem and not hasPremium() then notify("Premium", "Exclusivo VIP / Dono.", "warn") return end
                        dragging = true
                        upd(inp.Position.X)
                    end
                end)
                Util.Services.UserInputService.InputChanged:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then upd(inp.Position.X) end
                end)
                Util.Services.UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
                end)

                hookTheme(function()
                    box.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                    fill.BackgroundColor3 = THEME.Accent
                    valL.TextColor3 = THEME.Accent
                end)
            end

            function UIBuilder.addActionCard(parent, title, subtitle, actionText, callback, opts)
                local isPrem = opts and opts.premium
                local c = Instance.new("TextButton")
                c.Size = UDim2.new(1, 0, 0, 40)
                c.BackgroundColor3 = THEME.Card
                c.BackgroundTransparency = 0.38
                c.Text = ""
                c.AutoButtonColor = false
                c.ZIndex = 7
                c.Parent = parent
                Util.corner(c, 6)
                local st = Util.stroke(c, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -96, 0, 16)
                t.Position = UDim2.new(0, 12, 0, 5)
                t.BackgroundTransparency = 1
                t.Text = isPrem and (title .. "  [VIP]") or title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 11
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = c

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -96, 0, 13)
                s.Position = UDim2.new(0, 12, 0, 21)
                s.BackgroundTransparency = 1
                s.Text = subtitle
                s.Font = Enum.Font.Gotham
                s.TextSize = 10
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.TextTruncate = Enum.TextTruncate.AtEnd
                s.ZIndex = 7
                s.Parent = c

                local ch = Instance.new("TextLabel")
                ch.Size = UDim2.new(0, 78, 0, 20)
                ch.Position = UDim2.new(1, -88, 0.5, -10)
                ch.BackgroundTransparency = 1
                ch.Text = actionText or ">"
                ch.Font = Enum.Font.GothamBold
                ch.TextSize = 11
                ch.TextColor3 = THEME.SubText
                ch.TextXAlignment = Enum.TextXAlignment.Right
                ch.ZIndex = 7
                ch.Parent = c

                c.MouseEnter:Connect(function()
                    Util.tween(st, 0.12, { Color = THEME.Accent })
                    Util.tween(ch, 0.12, { TextColor3 = THEME.Accent })
                end)
                c.MouseLeave:Connect(function()
                    Util.tween(st, 0.12, { Color = THEME.Border })
                    Util.tween(ch, 0.12, { TextColor3 = THEME.SubText })
                end)
                c.MouseButton1Click:Connect(function()
                    if isPrem and not hasPremium() then notify("Premium", "Exclusivo VIP / Dono.", "warn") return end
                    if callback then callback() end
                end)

                hookTheme(function()
                    c.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                end)
            end

            -- Páginas
            local pageGame = createPage(Detected.tabName, Detected.tabName)
            local pageVisuals = createPage("Visuais", "Visuais & Cosmeticos 3D")
            local pageUniversal = createPage("Universal", "Universal")
            local pageServer = createPage("Servidor", "Servidor & Jogadores")
            local pageChat = createPage("Chat", "Chat Privado & Enquetes")
            local pageMacros = createPage("Macros", "Gravador de Macros")
            local pageWaypoints = createPage("Waypoints", "Waypoints (" .. Detected.tabName .. ")")
            local pagePortal = createPage("Portal", "Portal de Jogos")
            local pageMusic = createPage("Musica", "Player de Musica")
            local pageSoon = createPage("Em Breve", "Proximos Lancamentos")
            local pageProfile = createPage("Perfil", "Seu Perfil")
            local pageSettings = createPage("Wallpapers", "Wallpapers, Temas & Atalhos")
            local pageAdmin = account.isOwner and createPage("Admin", "Painel do Dono") or nil

            -- Páginas Piano
            local pageMain = createPage("Piano", "Piano Studio")
            local pageNatal = createPage("Natal", "Especial de Natal")
            local pageDesenhos = createPage("Desenhos", "Desenhos")
            local pageSad = createPage("Melancólicas", "Melancólicas")
            local pageAnime = createPage("Anime & Jogos", "Anime & Jogos")
            local pageClassic = createPage("Clássicas", "Clássicas")
            local pageLists = createPage("Listas", "Listas")
            local pageCustom = createPage("Custom", "Custom")

            addNav(Detected.tabName, Util.Icons.Gamepad, THEME.Success, false)
            addNav("Visuais", Util.Icons.Crown, THEME.Accent, false)
            addNav("Universal", Util.Icons.Shield, nil, false)
            addNav("Servidor", Util.Icons.User, THEME.Accent, false)
            addNav("Chat", Util.Icons.Globe, THEME.Success, false)
            addNav("Macros", Util.Icons.Gamepad, nil, false)
            addNav("Waypoints", Util.Icons.Globe, nil, false)
            addNav("Portal", Util.Icons.Globe, THEME.Accent, false)
            addNav("Musica", Util.Icons.Music, nil, false)
            addNav("Piano", Util.Icons.Music, nil, true)
            addNav("Natal", "❄", THEME.Warn, true)
            addNav("Desenhos", Util.Icons.Music, nil, true)
            addNav("Melancólicas", Util.Icons.Music, nil, true)
            addNav("Anime & Jogos", Util.Icons.Music, nil, true)
            addNav("Clássicas", Util.Icons.Music, nil, true)
            addNav("Listas", "≡", nil, true)
            addNav("Custom", "+", nil, true)
            addNav("Em Breve", "★", THEME.Warn, false)
            addNav("Perfil", Util.Icons.User, nil, false)
            addNav("Wallpapers", Util.Icons.Settings, nil, false)
            if account.isOwner then
                addNav("Admin", Util.Icons.Crown, THEME.Warn, false)
            end

            -- Filtro da Busca Rapida no Topbar
            quickSearch:GetPropertyChangedSignal("Text"):Connect(function()
                local q = quickSearch.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
                for tabName, nav in pairs(navButtons) do
                    local isP = (pianoTabs[tabName] ~= nil)
                    if q == "" then
                        nav.frame.Visible = (not isP) or pianoVisible
                    else
                        nav.frame.Visible = (tabName:lower():find(q, 1, true) ~= nil) and ((not isP) or pianoVisible)
                    end
                end
            end)
            quickSearch.FocusLost:Connect(function(enterPressed)
                if enterPressed then
                    local q = quickSearch.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
                    if q ~= "" then
                        for tabName, nav in pairs(navButtons) do
                            if nav.frame.Visible and tabName:lower():find(q, 1, true) then
                                switchTab(tabName)
                                break
                            end
                        end
                    end
                end
            end)

            -- ABA JOGO DETECTADO
            do
                if Detected.modulePath then
                    local okMod, modFn = pcall(ImportFn, Detected.modulePath)
                    if okMod and type(modFn) == "function" then
                        modFn({
                            Util = Util,
                            UI = UIBuilder,
                            Page = pageGame,
                            Notify = notify,
                            Engine = engine,
                            Universal = universal,
                            HasPremium = hasPremium,
                            Cleanup = gameCleanup,
                            Alive = function() return hubAlive end
                        })
                    end
                else
                    UIBuilder.addActionCard(pageGame, Detected.gameName, "Use Universal ou Portal de Jogos", "Portal >", function() switchTab("Portal") end)
                end
            end

            -- ABA VISUAIS (ESP DE ALTA PRECISAO + COSMETICOS 3D + CAMERA)
            if visuals then
                do
                    local function addSecHeader(txt)
                        local h = Instance.new("TextLabel")
                        h.Size = UDim2.new(1, 0, 0, 22)
                        h.BackgroundTransparency = 1
                        h.Text = txt
                        h.Font = Enum.Font.GothamBold
                        h.TextSize = 11
                        h.TextColor3 = THEME.Accent
                        h.TextXAlignment = Enum.TextXAlignment.Left
                        h.ZIndex = 7
                        h.Parent = pageVisuals
                    end

                    addSecHeader("— ESP DE ALTA PRECISAO (R15 & R6) —")
                    UIBuilder.addToggle(pageVisuals, "Ativar ESP Master", "Liga/desliga todos os elementos de ESP abaixo", false, function(v)
                        visuals.cfg.enabled = v
                        Util.playSfx("toggle", profiles.data.uiSfx)
                    end)
                    UIBuilder.addToggle(pageVisuals, "Box 2D Precisa", "Caixa projetada nos 8 cantos do personagem com borda", false, function(v) visuals.cfg.box = v end)
                    UIBuilder.addToggle(pageVisuals, "Esqueleto (Skeleton)", "Linhas anatomicas precisas ligando todas as articulacoes", false, function(v) visuals.cfg.skeleton = v end)
                    UIBuilder.addToggle(pageVisuals, "Nome + Distancia", "Exibe nome e distancia em metros acima da cabeca", false, function(v) visuals.cfg.name = v end)
                    UIBuilder.addToggle(pageVisuals, "Barra de Vida (Health Bar)", "Barra vertical dinamica (verde -> amarelo -> vermelho)", false, function(v) visuals.cfg.health = v end)
                    UIBuilder.addToggle(pageVisuals, "Tracers (Linhas)", "Linhas da base da tela ate cada jogador", false, function(v) visuals.cfg.tracer = v end)
                    UIBuilder.addToggle(pageVisuals, "Chams (Brilho 3D)", "Highlight preenchido + contorno colorido no corpo", false, function(v) visuals.cfg.chams = v end)
                    UIBuilder.addToggle(pageVisuals, "Team Check (Ignorar Aliados)", "Oculta jogadores do mesmo time", false, function(v) visuals.cfg.teamCheck = v end)
                    UIBuilder.addToggle(pageVisuals, "Modo Rainbow RGB (ESP)", "Alterna suavemente todas as cores do ESP", false, function(v) visuals.cfg.rainbow = v end)
                    UIBuilder.addSlider(pageVisuals, "Distancia Maxima do ESP", 100, 2500, 1200, 50, "m", function(v) visuals.cfg.maxDist = v end)

                    addSecHeader("— COSMETICOS 3D (SEU PERSONAGEM) —")
                    UIBuilder.addToggle(pageVisuals, "Chapeu Chines 3D (China Hat)", "Cone luminoso girando suavemente acima da sua cabeca", false, function(v)
                        visuals.cfg.chinaHat = v
                        Util.playSfx("toggle", profiles.data.uiSfx)
                    end)
                    UIBuilder.addToggle(pageVisuals, "Anel Neon 3D nos Pes", "Circulo luminoso pulsante girando no chao", false, function(v)
                        visuals.cfg.footRing = v
                        Util.playSfx("toggle", profiles.data.uiSfx)
                    end)
                    UIBuilder.addToggle(pageVisuals, "Rastro Luminoso (Trail)", "Deixa um rastro neon ao andar e correr", false, function(v)
                        visuals:setTrail(v)
                    end)
                    UIBuilder.addToggle(pageVisuals, "Rainbow RGB nos Cosmeticos 3D", "Chapeu Chines, Anel e Rastro em RGB suave", true, function(v)
                        visuals.cfg.hatRainbow = v
                    end)

                    -- Paleta de cor dos Visuais & Chapeu
                    local vColRow = Instance.new("Frame")
                    vColRow.Size = UDim2.new(1, 0, 0, 30)
                    vColRow.BackgroundTransparency = 1
                    vColRow.ZIndex = 7
                    vColRow.Parent = pageVisuals
                    local vLay = Instance.new("UIListLayout")
                    vLay.FillDirection = Enum.FillDirection.Horizontal
                    vLay.Padding = UDim.new(0, 6)
                    vLay.Parent = vColRow
                    for _, item in ipairs({
                        { n = "Vermelho", c = Color3.fromRGB(235, 76, 86) },
                        { n = "Ciano", c = Color3.fromRGB(72, 205, 255) },
                        { n = "Verde", c = Color3.fromRGB(78, 225, 138) },
                        { n = "Ouro", c = Color3.fromRGB(250, 206, 72) },
                        { n = "Roxo", c = Color3.fromRGB(178, 108, 255) },
                        { n = "Branco", c = Color3.fromRGB(245, 248, 255) }
                    }) do
                        local cb = Instance.new("TextButton")
                        cb.Size = UDim2.new(0, 86, 1, 0)
                        cb.BackgroundColor3 = item.c
                        cb.BackgroundTransparency = 0.2
                        cb.Text = item.n
                        cb.Font = Enum.Font.GothamBold
                        cb.TextSize = 10
                        cb.TextColor3 = Color3.fromRGB(14, 16, 20)
                        cb.ZIndex = 8
                        cb.Parent = vColRow
                        Util.corner(cb, 6)
                        cb.MouseButton1Click:Connect(function()
                            visuals.cfg.color = item.c
                            visuals.cfg.hatColor = item.c
                            visuals.cfg.rainbow = false
                            visuals.cfg.hatRainbow = false
                            notify("Visuais", "Cor definida: " .. item.n, "ok")
                        end)
                    end

                    addSecHeader("— CAMERA & AMBIENTE —")
                    UIBuilder.addToggle(pageVisuals, "Travar FOV da Camera", "Mantem o campo de visao escolhido", false, function(v) visuals.cfg.lockFov = v end)
                    UIBuilder.addSlider(pageVisuals, "Campo de Visao (FOV)", 70, 120, 70, 2, "°", function(v)
                        visuals.cfg.fov = v
                        if visuals.cfg.lockFov and workspace.CurrentCamera then
                            workspace.CurrentCamera.FieldOfView = v
                        end
                    end)
                    UIBuilder.addSlider(pageVisuals, "Horario do Dia (Ceu)", 0, 24, 14, 1, "h", function(v)
                        visuals:setClockTime(v)
                    end)
                    UIBuilder.addToggle(pageVisuals, "Remover Neblina (No Fog)", "Deixa o horizonte totalmente limpo", false, function(v)
                        visuals:setNoFog(v)
                    end)
                end
            end

            -- ABA UNIVERSAL (Salva automaticamente no perfil do jogo!)
            do
                UIBuilder.addToggle(pageUniversal, "Auto Clicker Universal", "Atalho personalizavel em Wallpapers/Atalhos", false, function(v) universal:setAutoClick(v) end)
                UIBuilder.addSlider(pageUniversal, "Velocidade Auto Click", 1, 60, universal.autoClickCps, 1, " CPS", function(v)
                    universal.autoClickCps = v
                    profiles:setGameSetting(game.PlaceId, "autoClickCps", v)
                end)
                UIBuilder.addToggle(pageUniversal, "Travar WalkSpeed", "Mantem a velocidade escolhida", false, function(v) universal.lockSpeed = v end)
                UIBuilder.addSlider(pageUniversal, "WalkSpeed", 16, 120, universal.walkSpeed, 1, "", function(v)
                    universal.walkSpeed = v
                    profiles:setGameSetting(game.PlaceId, "walkSpeed", v)
                end)
                UIBuilder.addToggle(pageUniversal, "Travar JumpPower", "Mantem a forca de salto", false, function(v) universal.lockJump = v end)
                UIBuilder.addSlider(pageUniversal, "JumpPower", 50, 200, universal.jumpPower, 5, "", function(v)
                    universal.jumpPower = v
                    profiles:setGameSetting(game.PlaceId, "jumpPower", v)
                end)
                UIBuilder.addToggle(pageUniversal, "Fly (WASD + Space/Ctrl)", "Voo livre pela camera", false, function(v) universal:setFly(v) end, { premium = true })
                UIBuilder.addSlider(pageUniversal, "Velocidade Fly", 20, 150, universal.flySpeed, 5, "", function(v)
                    universal.flySpeed = v
                    profiles:setGameSetting(game.PlaceId, "flySpeed", v)
                end, { premium = true })
                UIBuilder.addToggle(pageUniversal, "Pulo Infinito", "Pular no ar", false, function(v) universal.infJump = v end)
                UIBuilder.addToggle(pageUniversal, "Noclip", "Atravessar paredes", false, function(v) universal.noclip = v end, { premium = true })
                UIBuilder.addToggle(pageUniversal, "Fullbright", "Remover escuridao", false, function(v) universal:setFullbright(v) end)
                UIBuilder.addToggle(pageUniversal, "Player ESP", "Destacar jogadores", false, function(v) universal:setPlayerEsp(v) end, { premium = true })
                UIBuilder.addToggle(pageUniversal, "Anti-AFK", "Evita kick por inatividade", true, function(v) universal.antiAfk = v end)
                UIBuilder.addActionCard(pageUniversal, "FPS Boost", "Reduz particulas e sombras", "Otimizar >", function() universal:applyFpsBoost() end)
                UIBuilder.addActionCard(pageUniversal, "Rejoin Servidor", "Reconecta na instancia atual", "Rejoin >", function() universal:rejoin() end)
                UIBuilder.addActionCard(pageUniversal, "Server Hop", "Entra em outro servidor publico", "Hop >", function() universal:serverHop("low") end, { premium = true })
            end

            -- ABA SERVIDOR & JOGADORES
            do
                local lp = Util.Services.Players.LocalPlayer
                UIBuilder.addActionCard(pageServer, "Copiar JobId do Servidor", "JobId: " .. tostring(game.JobId or "Local"):sub(1, 24) .. "...", "Copiar >", function()
                    if setclipboard then pcall(setclipboard, tostring(game.JobId)) end
                    Util.playSfx("click", profiles.data.uiSfx)
                    notify("Servidor", "JobId copiado!", "ok")
                end)
                UIBuilder.addActionCard(pageServer, "Server Hop: Quase Vazio", "Busca um servidor publico com poucos jogadores", "Ir >", function()
                    Util.playSfx("click", profiles.data.uiSfx)
                    universal:serverHop("low")
                end)
                UIBuilder.addActionCard(pageServer, "Server Hop: Mais Cheio", "Busca um servidor movimentado", "Ir >", function()
                    Util.playSfx("click", profiles.data.uiSfx)
                    universal:serverHop("full")
                end)
                UIBuilder.addActionCard(pageServer, "Restaurar Minha Camera", "Volta a camera para o seu personagem", "Voltar >", function()
                    universal:stopSpectate()
                end)

                local plrWrap = Instance.new("Frame")
                plrWrap.Size = UDim2.new(1, 0, 0, 0)
                plrWrap.AutomaticSize = Enum.AutomaticSize.Y
                plrWrap.BackgroundTransparency = 1
                plrWrap.ZIndex = 7
                plrWrap.Parent = pageServer
                local pLay = Instance.new("UIListLayout")
                pLay.Padding = UDim.new(0, 6)
                pLay.Parent = plrWrap

                local function renderPlayers()
                    for _, c in ipairs(plrWrap:GetChildren()) do
                        if c:IsA("Frame") then c:Destroy() end
                    end
                    local myHrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                        if plr ~= lp then
                            local card = Instance.new("Frame")
                            card.Size = UDim2.new(1, 0, 0, 44)
                            card.BackgroundColor3 = THEME.Card
                            card.BackgroundTransparency = 0.36
                            card.ZIndex = 7
                            card.Parent = plrWrap
                            Util.corner(card, 6)
                            Util.stroke(card, THEME.Border, 1)

                            local av = Instance.new("ImageLabel")
                            av.Size = UDim2.new(0, 30, 0, 30)
                            av.Position = UDim2.new(0, 8, 0.5, -15)
                            av.BackgroundColor3 = THEME.Input
                            av.ZIndex = 8
                            av.Parent = card
                            Util.corner(av, 15)
                            task.spawn(function()
                                pcall(function()
                                    av.Image = Util.Services.Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                                end)
                            end)

                            local distTxt = "?"
                            local tHrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                            if myHrp and tHrp then
                                distTxt = tostring(math.floor((myHrp.Position - tHrp.Position).Magnitude)) .. "m"
                            end

                            local nl = Instance.new("TextLabel")
                            nl.Size = UDim2.new(1, -180, 0, 16)
                            nl.Position = UDim2.new(0, 46, 0, 6)
                            nl.BackgroundTransparency = 1
                            nl.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
                            nl.Font = Enum.Font.GothamSemibold
                            nl.TextSize = 11
                            nl.TextColor3 = THEME.Text
                            nl.TextXAlignment = Enum.TextXAlignment.Left
                            nl.TextTruncate = Enum.TextTruncate.AtEnd
                            nl.ZIndex = 8
                            nl.Parent = card

                            local dl = Instance.new("TextLabel")
                            dl.Size = UDim2.new(1, -180, 0, 14)
                            dl.Position = UDim2.new(0, 46, 0, 23)
                            dl.BackgroundTransparency = 1
                            dl.Text = "ID " .. tostring(plr.UserId) .. " • Dist: " .. distTxt
                            dl.Font = Enum.Font.Gotham
                            dl.TextSize = 10
                            dl.TextColor3 = THEME.SubText
                            dl.TextXAlignment = Enum.TextXAlignment.Left
                            dl.ZIndex = 8
                            dl.Parent = card

                            local specB = Instance.new("TextButton")
                            specB.Size = UDim2.new(0, 66, 0, 26)
                            specB.Position = UDim2.new(1, -124, 0.5, -13)
                            specB.BackgroundColor3 = THEME.Input
                            specB.Text = "Ver"
                            specB.Font = Enum.Font.GothamBold
                            specB.TextSize = 10
                            specB.TextColor3 = THEME.Text
                            specB.ZIndex = 8
                            specB.Parent = card
                            Util.corner(specB, 5)
                            Util.stroke(specB, THEME.Border, 1)
                            specB.MouseButton1Click:Connect(function()
                                Util.playSfx("click", profiles.data.uiSfx)
                                universal:spectatePlayer(plr)
                            end)

                            local tpB = Instance.new("TextButton")
                            tpB.Size = UDim2.new(0, 48, 0, 26)
                            tpB.Position = UDim2.new(1, -54, 0.5, -13)
                            tpB.BackgroundColor3 = THEME.Accent
                            tpB.Text = "TP >"
                            tpB.Font = Enum.Font.GothamBold
                            tpB.TextSize = 10
                            tpB.TextColor3 = Color3.fromRGB(14, 16, 20)
                            tpB.ZIndex = 8
                            tpB.Parent = card
                            Util.corner(tpB, 5)
                            tpB.MouseButton1Click:Connect(function()
                                local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                                if h then universal:teleportTo(h.Position + Vector3.new(0, 3, 0)) end
                            end)
                        end
                    end
                end

                UIBuilder.addActionCard(pageServer, "Atualizar Lista de Jogadores", "Recarrega avatares e distancias do servidor", "Atualizar >", function()
                    Util.playSfx("click", profiles.data.uiSfx)
                    renderPlayers()
                end)
                renderPlayers()
            end

            -- ABA CHAT PRIVADO TEMPOHUB + ENQUETE AO VIVO
            do
                -- Card de Enquete ao Vivo (atualizada pelo Discord /enquete)
                local pollWrap = Instance.new("Frame")
                pollWrap.Size = UDim2.new(1, 0, 0, 0)
                pollWrap.AutomaticSize = Enum.AutomaticSize.Y
                pollWrap.BackgroundTransparency = 1
                pollWrap.ZIndex = 7
                pollWrap.Parent = pageChat
                local pollLay = Instance.new("UIListLayout")
                pollLay.Padding = UDim.new(0, 5)
                pollLay.Parent = pollWrap

                local function renderPoll(pollData)
                    for _, c in ipairs(pollWrap:GetChildren()) do
                        if c:IsA("GuiObject") then c:Destroy() end
                    end
                    if type(pollData) ~= "table" or not pollData.question then return end
                    local v1 = tonumber(pollData.votes1) or 0
                    local v2 = tonumber(pollData.votes2) or 0
                    local tot = math.max(1, v1 + v2)
                    local p1 = math.floor((v1 / tot) * 100 + 0.5)
                    local p2 = math.floor((v2 / tot) * 100 + 0.5)

                    local qLbl = Instance.new("TextLabel")
                    qLbl.Size = UDim2.new(1, 0, 0, 22)
                    qLbl.BackgroundTransparency = 1
                    qLbl.Text = "📊 Enquete ao Vivo: " .. tostring(pollData.question)
                    qLbl.Font = Enum.Font.GothamBold
                    qLbl.TextSize = 11
                    qLbl.TextColor3 = THEME.Warn
                    qLbl.TextXAlignment = Enum.TextXAlignment.Left
                    qLbl.ZIndex = 7
                    qLbl.Parent = pollWrap

                    UIBuilder.addActionCard(pollWrap, "1. " .. tostring(pollData.op1 or "Sim"), string.format("%d votos (%d%%)", v1, p1), "Votar >", function()
                        if not CloudMod then return end
                        task.spawn(function()
                            local okV, dec, err = CloudMod.votePoll(account, 1)
                            if dec and dec.poll then renderPoll(dec.poll) end
                            notify("Enquete", okV and "Voto registrado!" or tostring(err or "Erro ao votar."), okV and "ok" or "warn")
                        end)
                    end)
                    UIBuilder.addActionCard(pollWrap, "2. " .. tostring(pollData.op2 or "Nao"), string.format("%d votos (%d%%)", v2, p2), "Votar >", function()
                        if not CloudMod then return end
                        task.spawn(function()
                            local okV, dec, err = CloudMod.votePoll(account, 2)
                            if dec and dec.poll then renderPoll(dec.poll) end
                            notify("Enquete", okV and "Voto registrado!" or tostring(err or "Erro ao votar."), okV and "ok" or "warn")
                        end)
                    end)
                end

                renderPoll(RemoteConfig.poll)

                -- Feed de Mensagens do Chat Privado
                local chatBox = Instance.new("TextBox")
                chatBox.Size = UDim2.new(1, 0, 0, 32)
                chatBox.BackgroundColor3 = THEME.Input
                chatBox.BackgroundTransparency = 0.16
                chatBox.PlaceholderText = "Mensagem no Chat Privado TempoHub (Enter para enviar)..."
                chatBox.Text = ""
                chatBox.Font = Enum.Font.Gotham
                chatBox.TextSize = 11
                chatBox.TextColor3 = THEME.Text
                chatBox.PlaceholderColor3 = THEME.SubText
                chatBox.ClearTextOnFocus = false
                chatBox.ZIndex = 7
                chatBox.Parent = pageChat
                Util.corner(chatBox, 6)
                Util.stroke(chatBox, THEME.Border, 1)
                Util.pad(chatBox, 0, 10, 0, 10)

                local chatFeed = Instance.new("Frame")
                chatFeed.Size = UDim2.new(1, 0, 0, 0)
                chatFeed.AutomaticSize = Enum.AutomaticSize.Y
                chatFeed.BackgroundTransparency = 1
                chatFeed.ZIndex = 7
                chatFeed.Parent = pageChat
                local cfLay = Instance.new("UIListLayout")
                cfLay.Padding = UDim.new(0, 5)
                cfLay.Parent = chatFeed

                local function renderChatMsgs(msgs)
                    for _, c in ipairs(chatFeed:GetChildren()) do
                        if c:IsA("Frame") then c:Destroy() end
                    end
                    if #msgs == 0 then
                        local empty = Instance.new("Frame")
                        empty.Size = UDim2.new(1, 0, 0, 34)
                        empty.BackgroundColor3 = THEME.Card
                        empty.BackgroundTransparency = 0.4
                        empty.ZIndex = 7
                        empty.Parent = chatFeed
                        Util.corner(empty, 6)
                        local el = Instance.new("TextLabel")
                        el.Size = UDim2.new(1, -20, 1, 0)
                        el.Position = UDim2.new(0, 10, 0, 0)
                        el.BackgroundTransparency = 1
                        el.Text = "Nenhuma mensagem ainda. Seja o primeiro a mandar um salve!"
                        el.Font = Enum.Font.Gotham
                        el.TextSize = 11
                        el.TextColor3 = THEME.SubText
                        el.TextXAlignment = Enum.TextXAlignment.Left
                        el.ZIndex = 8
                        el.Parent = empty
                        return
                    end
                    for i = #msgs, math.max(1, #msgs - 20), -1 do
                        local m = msgs[i]
                        local row = Instance.new("Frame")
                        row.Size = UDim2.new(1, 0, 0, 42)
                        row.BackgroundColor3 = THEME.Card
                        row.BackgroundTransparency = 0.36
                        row.ZIndex = 7
                        row.Parent = chatFeed
                        Util.corner(row, 6)
                        Util.stroke(row, m.isOwner and THEME.Warn or THEME.Border, 1)

                        local hdr = Instance.new("TextLabel")
                        hdr.Size = UDim2.new(1, -20, 0, 15)
                        hdr.Position = UDim2.new(0, 10, 0, 4)
                        hdr.BackgroundTransparency = 1
                        local badge = m.isOwner and "[DONO] " or ""
                        hdr.Text = badge .. tostring(m.user or "?") .. "  •  " .. tostring(m.game or "Roblox")
                        hdr.Font = Enum.Font.GothamBold
                        hdr.TextSize = 10
                        hdr.TextColor3 = m.isOwner and THEME.Warn or THEME.Accent
                        hdr.TextXAlignment = Enum.TextXAlignment.Left
                        hdr.TextTruncate = Enum.TextTruncate.AtEnd
                        hdr.ZIndex = 8
                        hdr.Parent = row

                        local msgL = Instance.new("TextLabel")
                        msgL.Size = UDim2.new(1, -20, 0, 18)
                        msgL.Position = UDim2.new(0, 10, 0, 20)
                        msgL.BackgroundTransparency = 1
                        msgL.Text = tostring(m.text or "")
                        msgL.Font = Enum.Font.Gotham
                        msgL.TextSize = 11
                        msgL.TextColor3 = THEME.Text
                        msgL.TextXAlignment = Enum.TextXAlignment.Left
                        msgL.TextTruncate = Enum.TextTruncate.AtEnd
                        msgL.ZIndex = 8
                        msgL.Parent = row
                    end
                end

                local function doSendChat()
                    if not CloudMod then return end
                    local txt = chatBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
                    if txt == "" then return end
                    chatBox.Text = ""
                    Util.playSfx("click", profiles.data.uiSfx)
                    task.spawn(function()
                        local okS, dec, err = CloudMod.sendChat(account, Detected, txt)
                        if okS and dec and type(dec.messages) == "table" then
                            renderChatMsgs(dec.messages)
                            if stats then
                                stats:recordChat(function(ach) notify("Conquista!", ach.name, "ok") end)
                            end
                        else
                            notify("Chat", tostring(err or "Falha ao enviar."), "err")
                        end
                    end)
                end

                chatBox.FocusLost:Connect(function(enter)
                    if enter then doSendChat() end
                end)

                UIBuilder.addActionCard(pageChat, "Enviar Mensagem / Atualizar Chat", "Converse com outros usuarios TempoHub em qualquer jogo", "Enviar >", function()
                    if chatBox.Text:gsub("%s+", "") ~= "" then
                        doSendChat()
                    elseif CloudMod then
                        task.spawn(function()
                            renderChatMsgs(CloudMod.fetchChat(account))
                            if FetchConfig then
                                local lc = FetchConfig()
                                if lc then renderPoll(lc.poll) end
                            end
                        end)
                    end
                end)

                if CloudMod then
                    task.spawn(function()
                        renderChatMsgs(CloudMod.fetchChat(account))
                        while hubAlive do
                            task.wait(8)
                            if not hubAlive then break end
                            if pageChat.Visible then
                                renderChatMsgs(CloudMod.fetchChat(account))
                            end
                        end
                    end)
                end
            end

            -- ABA MACROS (GRAVADOR DE TECLAS E CLIQUES)
            do
                local mStatus = Instance.new("TextLabel")
                mStatus.Size = UDim2.new(1, 0, 0, 22)
                mStatus.BackgroundTransparency = 1
                mStatus.Text = "Status: Parado (0 eventos gravados)"
                mStatus.Font = Enum.Font.GothamSemibold
                mStatus.TextSize = 11
                mStatus.TextColor3 = THEME.Accent
                mStatus.TextXAlignment = Enum.TextXAlignment.Left
                mStatus.ZIndex = 7
                mStatus.Parent = pageMacros

                if macro then
                    UIBuilder.addActionCard(pageMacros, "Iniciar / Parar Gravacao", "Grava teclas e cliques do mouse em tempo real", "Gravar >", function()
                        Util.playSfx("click", profiles.data.uiSfx)
                        if macro.recording then
                            local count = macro:stopRecording()
                            mStatus.Text = "Gravacao salva: " .. tostring(count) .. " eventos"
                            notify("Macros", "Macro gravada (" .. tostring(count) .. " eventos)!", "ok")
                        else
                            macro:startRecording()
                            mStatus.Text = "● GRAVANDO... clique novamente para parar"
                            notify("Macros", "Gravando teclas e cliques...", "warn")
                        end
                    end)
                    UIBuilder.addActionCard(pageMacros, "Reproduzir / Parar Macro", "Executa a sequencia gravada automaticamente", "Play >", function()
                        Util.playSfx("click", profiles.data.uiSfx)
                        if macro.playing then
                            macro:stopPlayback()
                            mStatus.Text = "Macro parada (" .. tostring(#macro.events) .. " eventos)"
                            notify("Macros", "Reproducao parada.", "warn")
                        else
                            local okM, errM = macro:startPlayback(function()
                                mStatus.Text = "Macro concluida (" .. tostring(#macro.events) .. " eventos)"
                            end)
                            if okM then
                                mStatus.Text = "▶ Reproduzindo macro..."
                                notify("Macros", "Macro em execucao!", "ok")
                            else
                                notify("Macros", tostring(errM), "err")
                            end
                        end
                    end)
                    UIBuilder.addToggle(pageMacros, "Repetir em Loop", "Reinicia a macro automaticamente ao terminar", true, function(v)
                        macro.loop = v
                    end)
                    UIBuilder.addSlider(pageMacros, "Velocidade da Macro", 0.5, 3.0, 1.0, 0.1, "x", function(v)
                        macro.speed = v
                    end)
                    UIBuilder.addActionCard(pageMacros, "Limpar Macro", "Apaga a gravacao atual", "Limpar", function()
                        macro:clear()
                        mStatus.Text = "Status: Parado (0 eventos gravados)"
                        notify("Macros", "Gravacao limpa.", "ok")
                    end)
                end
            end

            -- ABA WAYPOINTS (Teleportes salvos automaticamente por PlaceId!)
            do
                local wpNameIn = Instance.new("TextBox")
                wpNameIn.Size = UDim2.new(1, 0, 0, 32)
                wpNameIn.BackgroundColor3 = THEME.Input
                wpNameIn.BackgroundTransparency = 0.16
                wpNameIn.PlaceholderText = "Nome do Waypoint (ex: Boss, Farm, Base)..."
                wpNameIn.Text = ""
                wpNameIn.Font = Enum.Font.Gotham
                wpNameIn.TextSize = 11
                wpNameIn.TextColor3 = THEME.Text
                wpNameIn.PlaceholderColor3 = THEME.SubText
                wpNameIn.ZIndex = 7
                wpNameIn.Parent = pageWaypoints
                Util.corner(wpNameIn, 6)
                Util.stroke(wpNameIn, THEME.Border, 1)
                Util.pad(wpNameIn, 0, 10, 0, 10)

                local wpWrap = Instance.new("Frame")
                wpWrap.Size = UDim2.new(1, 0, 0, 0)
                wpWrap.AutomaticSize = Enum.AutomaticSize.Y
                wpWrap.BackgroundTransparency = 1
                wpWrap.ZIndex = 7
                wpWrap.Parent = pageWaypoints
                local wpLay = Instance.new("UIListLayout")
                wpLay.Padding = UDim.new(0, 6)
                wpLay.Parent = wpWrap

                local function renderWaypoints()
                    for _, c in ipairs(wpWrap:GetChildren()) do
                        if c:IsA("Frame") then c:Destroy() end
                    end
                    local prof = profiles:getGameProfile(game.PlaceId)
                    for idx, wp in ipairs(prof.waypoints) do
                        local card = Instance.new("Frame")
                        card.Size = UDim2.new(1, 0, 0, 42)
                        card.BackgroundColor3 = THEME.Card
                        card.BackgroundTransparency = 0.38
                        card.ZIndex = 7
                        card.Parent = wpWrap
                        Util.corner(card, 6)
                        Util.stroke(card, THEME.Border, 1)

                        local lbl = Instance.new("TextLabel")
                        lbl.Size = UDim2.new(1, -135, 1, 0)
                        lbl.Position = UDim2.new(0, 12, 0, 0)
                        lbl.BackgroundTransparency = 1
                        lbl.Text = string.format("%s  (%.0f, %.0f, %.0f)", wp.name, wp.x, wp.y, wp.z)
                        lbl.Font = Enum.Font.GothamSemibold
                        lbl.TextSize = 11
                        lbl.TextColor3 = THEME.Text
                        lbl.TextXAlignment = Enum.TextXAlignment.Left
                        lbl.TextTruncate = Enum.TextTruncate.AtEnd
                        lbl.ZIndex = 7
                        lbl.Parent = card

                        local tpB = Instance.new("TextButton")
                        tpB.Size = UDim2.new(0, 68, 0, 26)
                        tpB.Position = UDim2.new(1, -108, 0.5, -13)
                        tpB.BackgroundColor3 = THEME.Accent
                        tpB.Text = "TP >"
                        tpB.Font = Enum.Font.GothamBold
                        tpB.TextSize = 11
                        tpB.TextColor3 = Color3.fromRGB(14, 16, 20)
                        tpB.ZIndex = 8
                        tpB.Parent = card
                        Util.corner(tpB, 5)
                        tpB.MouseButton1Click:Connect(function()
                            universal:teleportTo(Vector3.new(wp.x, wp.y, wp.z))
                        end)

                        local delB = Instance.new("TextButton")
                        delB.Size = UDim2.new(0, 28, 0, 26)
                        delB.Position = UDim2.new(1, -34, 0.5, -13)
                        delB.BackgroundColor3 = THEME.Input
                        delB.Text = "×"
                        delB.Font = Enum.Font.GothamBold
                        delB.TextSize = 14
                        delB.TextColor3 = THEME.Danger
                        delB.ZIndex = 8
                        delB.Parent = card
                        Util.corner(delB, 5)
                        delB.MouseButton1Click:Connect(function()
                            profiles:removeWaypoint(game.PlaceId, idx)
                            renderWaypoints()
                        end)
                    end
                end

                UIBuilder.addActionCard(pageWaypoints, "Salvar Posicao Atual", "Salva suas coordenadas atuais para este jogo (" .. Detected.tabName .. ")", "+ Salvar", function()
                    local lp = Util.Services.Players.LocalPlayer
                    local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local w = profiles:addWaypoint(game.PlaceId, wpNameIn.Text, hrp.Position)
                        wpNameIn.Text = ""
                        renderWaypoints()
                        notify("Waypoints", "Salvo: " .. w.name, "ok")
                    end
                end)

                renderWaypoints()
            end

            -- ABA PORTAL DE JOGOS
            do
                for _, item in ipairs(GameDetector.Catalog) do
                    local isHere = (game.PlaceId == item.placeId) or (Detected.profile == item.id)
                    UIBuilder.addActionCard(pagePortal, item.name .. "  [" .. item.category .. "]", item.features, isHere and "Jogando" or "Conectar >", function()
                        if item.isPiano and not isHere then
                            universal:joinPlace(item.placeId, item.name)
                        elseif isHere then
                            switchTab(Detected.tabName)
                        else
                            universal:joinPlace(item.placeId, item.name)
                        end
                    end)
                end
            end

            -- ABA MUSICA (CATALOGO ROBLOX POR CATEGORIA + BUSCA ONLINE AUDIUS MP3 + SPOTIFY/SOUNDCLOUD)
            do
                local playingLbl = Instance.new("TextLabel")
                playingLbl.Size = UDim2.new(1, 0, 0, 22)
                playingLbl.BackgroundTransparency = 1
                playingLbl.Text = "Tocando: Nenhuma faixa (somente voce escuta)"
                playingLbl.Font = Enum.Font.GothamSemibold
                playingLbl.TextSize = 11
                playingLbl.TextColor3 = THEME.Accent
                playingLbl.TextXAlignment = Enum.TextXAlignment.Left
                playingLbl.ZIndex = 7
                playingLbl.Parent = pageMusic

                music.onChanged = function(track, isPlay)
                    if track then
                        playingLbl.Text = (isPlay and "▶ Tocando: " or "⏸ Pausada: ") .. track.title .. " [" .. (track.kind or "Audio") .. "]"
                    else
                        playingLbl.Text = "Parado"
                    end
                    if miniPlayer then miniPlayer.update(track, isPlay) end
                end

                local ctrlRow = Instance.new("Frame")
                ctrlRow.Size = UDim2.new(1, 0, 0, 32)
                ctrlRow.BackgroundTransparency = 1
                ctrlRow.ZIndex = 7
                ctrlRow.Parent = pageMusic
                local cLay = Instance.new("UIListLayout")
                cLay.FillDirection = Enum.FillDirection.Horizontal
                cLay.Padding = UDim.new(0, 6)
                cLay.Parent = ctrlRow

                local function mkBtn(txt, w, fn)
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(0, w, 1, 0)
                    b.BackgroundColor3 = THEME.Card
                    b.BackgroundTransparency = 0.2
                    b.Text = txt
                    b.Font = Enum.Font.GothamBold
                    b.TextSize = 11
                    b.TextColor3 = THEME.Text
                    b.ZIndex = 7
                    b.Parent = ctrlRow
                    Util.corner(b, 6)
                    Util.stroke(b, THEME.Border, 1)
                    b.MouseButton1Click:Connect(fn)
                end

                mkBtn("|< Ant", 66, function() music:prev() end)
                mkBtn("Play / Pause", 96, function() music:togglePause() end)
                mkBtn("Stop", 56, function() music:stop() end)
                mkBtn("Prox >|", 66, function() music:next() end)

                UIBuilder.addSlider(pageMusic, "Volume da Musica", 0, 100, 55, 5, "%", function(v) music:setVolume(v / 100) end)
                UIBuilder.addToggle(pageMusic, "Repetir Faixa (Loop)", "Desligado = avanca para a proxima musica automaticamente", true, function(v) music:setLoop(v) end)
                UIBuilder.addToggle(pageMusic, "Modo Radio TempoHub (Discord /radio)", "Sincroniza automaticamente com a musica escolhida pelo Dono no Discord", profiles.data.radioSync == true, function(v)
                    profiles.data.radioSync = v
                    profiles:save()
                    if v and type(RemoteConfig.radio) == "table" and RemoteConfig.radio.source and RemoteConfig.radio.source ~= "" then
                        music:playTrackObject({ title = RemoteConfig.radio.title or "Radio TempoHub", source = RemoteConfig.radio.source, kind = "Radio" })
                        notify("Radio TempoHub", "Sintonizado: " .. tostring(RemoteConfig.radio.title), "ok")
                    end
                end)

                -- Busca Online Real (Audius API aberta, toca MP3 completo!)
                local audiusIn = Instance.new("TextBox")
                audiusIn.Size = UDim2.new(1, 0, 0, 32)
                audiusIn.BackgroundColor3 = THEME.Input
                audiusIn.BackgroundTransparency = 0.16
                audiusIn.PlaceholderText = "Buscar musica online (Audius MP3 completo - ex: phonk, lofi, anime)..."
                audiusIn.Text = ""
                audiusIn.Font = Enum.Font.Gotham
                audiusIn.TextSize = 11
                audiusIn.TextColor3 = THEME.Text
                audiusIn.PlaceholderColor3 = THEME.SubText
                audiusIn.ZIndex = 7
                audiusIn.Parent = pageMusic
                Util.corner(audiusIn, 6)
                Util.stroke(audiusIn, THEME.Border, 1)
                Util.pad(audiusIn, 0, 10, 0, 10)

                local onlineWrap = Instance.new("Frame")
                onlineWrap.Size = UDim2.new(1, 0, 0, 0)
                onlineWrap.AutomaticSize = Enum.AutomaticSize.Y
                onlineWrap.BackgroundTransparency = 1
                onlineWrap.ZIndex = 7
                onlineWrap.Parent = pageMusic
                local oLay = Instance.new("UIListLayout")
                oLay.Padding = UDim.new(0, 5)
                oLay.Parent = onlineWrap

                local function runOnlineSearch(queryStr)
                    for _, c in ipairs(onlineWrap:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    notify("Busca Online", "Procurando '" .. queryStr .. "' no Audius...", "ok")
                    task.spawn(function()
                        local results, err = music:searchAudius(queryStr)
                        if err or #results == 0 then
                            notify("Busca Online", tostring(err or "Nenhuma faixa encontrada."), "warn")
                            return
                        end
                        for _, tr in ipairs(results) do
                            UIBuilder.addActionCard(onlineWrap, tr.title, tr.artist .. " • Audius MP3", "Tocar >", function()
                                notify("Baixando MP3", "Carregando " .. tr.title .. "...", "ok")
                                task.spawn(function()
                                    local okP, pErr = music:playTrackObject(tr)
                                    if not okP then notify("Musica", tostring(pErr), "err") end
                                end)
                            end)
                        end
                    end)
                end

                UIBuilder.addActionCard(pageMusic, "Pesquisar Musica Online (MP3 Completo)", "Busca no catalogo aberto Audius sem precisar de ID do Roblox", "Buscar >", function()
                    if audiusIn.Text:gsub("%s+", "") ~= "" then
                        runOnlineSearch(audiusIn.Text)
                    end
                end)

                -- Filtro de Categorias do Catalogo Pronto (Sem precisar de ID!)
                local selectedCat = "Todas"
                local catBar = Instance.new("ScrollingFrame")
                catBar.Size = UDim2.new(1, 0, 0, 30)
                catBar.BackgroundTransparency = 1
                catBar.BorderSizePixel = 0
                catBar.ScrollBarThickness = 2
                catBar.AutomaticCanvasSize = Enum.AutomaticSize.X
                catBar.CanvasSize = UDim2.new(0, 0, 0, 0)
                catBar.ZIndex = 7
                catBar.Parent = pageMusic
                local catLay = Instance.new("UIListLayout")
                catLay.FillDirection = Enum.FillDirection.Horizontal
                catLay.Padding = UDim.new(0, 6)
                catLay.Parent = catBar

                local tracksWrap = Instance.new("Frame")
                tracksWrap.Size = UDim2.new(1, 0, 0, 0)
                tracksWrap.AutomaticSize = Enum.AutomaticSize.Y
                tracksWrap.BackgroundTransparency = 1
                tracksWrap.ZIndex = 7
                tracksWrap.Parent = pageMusic
                local tLay = Instance.new("UIListLayout")
                tLay.Padding = UDim.new(0, 5)
                tLay.Parent = tracksWrap

                local function renderTracks()
                    for _, c in ipairs(tracksWrap:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for idx, tr in ipairs(music.tracks) do
                        local cat = tr.category or "Online / Custom"
                        if selectedCat == "Todas" or cat == selectedCat then
                            UIBuilder.addActionCard(tracksWrap, tr.title, (tr.artist or tr.kind) .. " • " .. cat, "Tocar >", function()
                                local ok, err = music:playIndex(idx)
                                if not ok then notify("Musica", tostring(err), "err") end
                            end)
                        end
                    end
                end

                for _, catName in ipairs(MusicMod.Categories or { "Todas" }) do
                    local cb = Instance.new("TextButton")
                    cb.Size = UDim2.new(0, 96, 0, 26)
                    cb.BackgroundColor3 = THEME.Card
                    cb.BackgroundTransparency = 0.25
                    cb.Text = catName
                    cb.Font = Enum.Font.GothamSemibold
                    cb.TextSize = 10
                    cb.TextColor3 = THEME.Text
                    cb.ZIndex = 8
                    cb.Parent = catBar
                    Util.corner(cb, 6)
                    Util.stroke(cb, THEME.Border, 1)
                    cb.MouseButton1Click:Connect(function()
                        selectedCat = catName
                        renderTracks()
                    end)
                end

                local mTitle = Instance.new("TextBox")
                mTitle.Size = UDim2.new(1, 0, 0, 32)
                mTitle.BackgroundColor3 = THEME.Input
                mTitle.BackgroundTransparency = 0.16
                mTitle.PlaceholderText = "Nome da faixa personalizada (opcional)..."
                mTitle.Text = ""
                mTitle.Font = Enum.Font.Gotham
                mTitle.TextSize = 11
                mTitle.TextColor3 = THEME.Text
                mTitle.PlaceholderColor3 = THEME.SubText
                mTitle.ZIndex = 7
                mTitle.Parent = pageMusic
                Util.corner(mTitle, 6)
                Util.stroke(mTitle, THEME.Border, 1)
                Util.pad(mTitle, 0, 10, 0, 10)

                local mSrc = Instance.new("TextBox")
                mSrc.Size = UDim2.new(1, 0, 0, 32)
                mSrc.BackgroundColor3 = THEME.Input
                mSrc.BackgroundTransparency = 0.16
                mSrc.PlaceholderText = "Roblox Audio ID, link .mp3/.ogg, ou cole link Spotify/SoundCloud..."
                mSrc.Text = ""
                mSrc.Font = Enum.Font.Gotham
                mSrc.TextSize = 11
                mSrc.TextColor3 = THEME.Text
                mSrc.PlaceholderColor3 = THEME.SubText
                mSrc.ZIndex = 7
                mSrc.Parent = pageMusic
                Util.corner(mSrc, 6)
                Util.stroke(mSrc, THEME.Border, 1)
                Util.pad(mSrc, 0, 10, 0, 10)

                UIBuilder.addActionCard(pageMusic, "Adicionar Faixa (ID / MP3 / Link Spotify)", "Links Spotify/SoundCloud preenchem automaticamente a Busca Online acima!", "+ Add >", function()
                    task.spawn(function()
                        local ok, res, extra = music:addTrack(mTitle.Text, mSrc.Text)
                        if ok then
                            mTitle.Text = ""
                            mSrc.Text = ""
                            renderTracks()
                            music:playIndex(extra)
                            notify("Musica", "Adicionada: " .. res.title, "ok")
                        else
                            if type(extra) == "string" and extra ~= "" then
                                audiusIn.Text = extra
                                runOnlineSearch(extra)
                            end
                            notify("Musica", tostring(res), "warn")
                        end
                    end)
                end)

                renderTracks()
            end

            -- ABA EM BREVE
            do
                UIBuilder.addActionCard(pageSoon, "99 Nights in the Forest", "Modulo dedicado de sobrevivencia, mapa e iluminacao", "EM BREVE", function() notify("Em Breve", "Em desenvolvimento!", "ok") end)
                UIBuilder.addActionCard(pageSoon, "Anime Vanguards / Defenders", "Waypoints de lobby, Anti-AFK e otimizacao de ondas", "EM BREVE", function() notify("Em Breve", "Em desenvolvimento!", "ok") end)
                UIBuilder.addActionCard(pageSoon, "Macro Recorder Studio", "Grave e reproduza sequencias personalizadas de teclas", "EM BREVE", function() notify("Em Breve", "Em desenvolvimento!", "ok") end)
            end

            -- ABA PERFIL (XP, NIVEL, CONQUISTAS, CARTAO E CENTRAL DE NOTIFICACOES)
            do
                local lp = Util.Services.Players.LocalPlayer
                local isStr = (profiles.data.streamerMode == true)
                local rawK = tostring(account.key or "KEYAUTH")
                local masked = isStr and "••••••••••••" or ((#rawK >= 10) and (rawK:sub(1, 6) .. "****" .. rawK:sub(-4)) or rawK)
                local dispUser = isStr and "STREAMER" or account.username
                local dispRoblox = isStr and "Oculto (Modo Streamer)" or (lp.Name .. " (ID " .. tostring(lp.UserId) .. ")")
                local dispHwid = isStr and "OCULTO" or (Util.getHwid():sub(1, 16) .. "...")

                UIBuilder.addActionCard(pageProfile, dispUser .. "  [" .. account.tier .. "]", "Roblox: " .. dispRoblox, "ONLINE", function() end)
                UIBuilder.addActionCard(pageProfile, "Validade da Licenca", Util.formatRemaining(account.expiresAt), "KEYAUTH", function() end)
                UIBuilder.addActionCard(pageProfile, "Key Vinculada: " .. masked, "HWID: " .. dispHwid, "GUARD", function()
                    if not isStr and setclipboard then pcall(setclipboard, Util.getHwid()) notify("HWID", "Copiado!", "ok") end
                end)

                if stats then
                    local lvl, curXp, needXp = stats:getLevel()
                    UIBuilder.addActionCard(pageProfile, "Nivel " .. tostring(lvl) .. "  (" .. tostring(curXp) .. "/" .. tostring(needXp) .. " XP)", "Musicas tocadas: " .. tostring(stats.data.songsPlayed or 0) .. " • Mensagens: " .. tostring(stats.data.chatMsgs or 0), "Copiar Card", function()
                        local cardTxt = stats:buildShareCard(account, Detected)
                        if setclipboard then pcall(setclipboard, cardTxt) end
                        notify("Perfil", "Cartao de perfil copiado!", "ok")
                    end)
                    for _, ach in ipairs(stats:getAchievementsList()) do
                        UIBuilder.addActionCard(pageProfile, (ach.done and "★ " or "○ ") .. ach.name, ach.desc, ach.done and "CONCLUIDA" or "BLOQUEADA", function() end)
                    end
                    UIBuilder.addActionCard(pageProfile, "Central de Notificacoes (" .. tostring(#stats.notifications) .. ")", "Mostra os ultimos avisos, anuncios e radio recebidos", "Ver >", function()
                        local top = stats.notifications[1]
                        if top then
                            notify("Ultimo Aviso (" .. top.time .. ")", top.title .. ": " .. top.msg, "ok")
                        else
                            notify("Central", "Nenhuma notificacao registrada ainda.", "ok")
                        end
                    end)
                end
            end

            -- ABA WALLPAPERS, TEMAS, PRIVACIDADE & ATALHOS (KEYBINDS)
            local capturingBind = nil
            do
                UIBuilder.addToggle(pageSettings, "HUD Flutuante (FPS / Ping / Status)", "Barra discreta no topo mesmo com o menu oculto", profiles.data.watermark ~= false, function(v)
                    profiles.data.watermark = v
                    profiles:save()
                    if watermark then watermark.setVisible(v) end
                end)
                UIBuilder.addToggle(pageSettings, "Mini-Player Flutuante", "Barra compacta de musica no canto da tela", profiles.data.miniPlayer ~= false, function(v)
                    profiles.data.miniPlayer = v
                    profiles:save()
                    if miniPlayer then miniPlayer.setVisible(v) end
                end)
                UIBuilder.addToggle(pageSettings, "Modo Streamer (Privacidade)", "Oculta seu Nick, Key e HWID na Watermark e no Perfil", profiles.data.streamerMode == true, function(v)
                    profiles.data.streamerMode = v
                    profiles:save()
                    notify("Privacidade", v and "Modo Streamer ATIVADO!" or "Modo Streamer desativado.", "ok")
                end)
                UIBuilder.addToggle(pageSettings, "Modo Piano Universal", "Mostra/oculta as abas de Piano fora de jogos de piano", pianoVisible, function(v) setPianoVisible(v) end)
                UIBuilder.addToggle(pageSettings, "Sons de Interface (UI SFX)", "Cliques sutis em botoes e notificacoes", profiles.data.uiSfx ~= false, function(v)
                    profiles.data.uiSfx = v
                    profiles:save()
                    Util.playSfx("toggle", v)
                end)
                UIBuilder.addActionCard(pageSettings, "Efeito de Fundo: " .. bgEffect, "Alterna entre Neve, Brasas, Estrelas, Fogos ou Nenhum", "Trocar >", function()
                    local order = { "Neve", "Brasas", "Estrelas", "Fogos", "Nenhum" }
                    local nextIdx = 1
                    for i, m in ipairs(order) do
                        if m == bgEffect then nextIdx = (i % #order) + 1 break end
                    end
                    bgEffect = order[nextIdx]
                    snowEnabled = (bgEffect ~= "Nenhum")
                    profiles.data.bgEffect = bgEffect
                    profiles:save()
                    Util.playSfx("click", profiles.data.uiSfx)
                    notify("Efeito de Fundo", "Ativo: " .. bgEffect, "ok")
                end)

                -- Paleta Rapida de Cor de Acento
                local accRow = Instance.new("Frame")
                accRow.Size = UDim2.new(1, 0, 0, 32)
                accRow.BackgroundTransparency = 1
                accRow.ZIndex = 7
                accRow.Parent = pageSettings
                local aLay = Instance.new("UIListLayout")
                aLay.FillDirection = Enum.FillDirection.Horizontal
                aLay.Padding = UDim.new(0, 6)
                aLay.Parent = accRow

                local accents = {
                    { n = "Natal", c = Color3.fromRGB(235, 76, 86) },
                    { n = "Azul", c = Color3.fromRGB(92, 172, 255) },
                    { n = "Esmeralda", c = Color3.fromRGB(72, 205, 138) },
                    { n = "Fogo", c = Color3.fromRGB(245, 118, 56) },
                    { n = "Ouro", c = Color3.fromRGB(242, 194, 88) },
                    { n = "Roxo", c = Color3.fromRGB(168, 112, 255) }
                }
                for _, ac in ipairs(accents) do
                    local ab = Instance.new("TextButton")
                    ab.Size = UDim2.new(0, 86, 1, 0)
                    ab.BackgroundColor3 = ac.c
                    ab.BackgroundTransparency = 0.22
                    ab.Text = ac.n
                    ab.Font = Enum.Font.GothamBold
                    ab.TextSize = 10
                    ab.TextColor3 = Color3.new(1, 1, 1)
                    ab.ZIndex = 8
                    ab.Parent = accRow
                    Util.corner(ab, 6)
                    ab.MouseButton1Click:Connect(function()
                        THEME.Accent = ac.c
                        THEME.Border = ac.c:Lerp(Color3.fromRGB(40, 44, 56), 0.45)
                        for _, fn in ipairs(themeHooks) do pcall(fn) end
                        if watermark then watermark.refreshTheme(THEME) end
                        if miniPlayer then miniPlayer.refreshTheme(THEME) end
                        if toastMgr then toastMgr.refreshTheme(THEME) end
                        Util.playSfx("click", profiles.data.uiSfx)
                        notify("Cor de Acento", "Cor " .. ac.n .. " aplicada!", "ok")
                    end)
                end

                UIBuilder.addSlider(pageSettings, "Visibilidade do Wallpaper (Vidro)", 25, 85, 50, 2, "%", function(v)
                    glassDim = v / 100
                    refreshWallpaper()
                end)

                -- Exportar / Importar Configuracoes (VELYCH1-...)
                local cfgBox = Instance.new("TextBox")
                cfgBox.Size = UDim2.new(1, 0, 0, 32)
                cfgBox.BackgroundColor3 = THEME.Input
                cfgBox.BackgroundTransparency = 0.16
                cfgBox.PlaceholderText = "Cole um codigo VELYCH1-... para importar configuracoes..."
                cfgBox.Text = ""
                cfgBox.Font = Enum.Font.Code
                cfgBox.TextSize = 10
                cfgBox.TextColor3 = THEME.Text
                cfgBox.PlaceholderColor3 = THEME.SubText
                cfgBox.ZIndex = 7
                cfgBox.Parent = pageSettings
                Util.corner(cfgBox, 6)
                Util.stroke(cfgBox, THEME.Border, 1)
                Util.pad(cfgBox, 0, 10, 0, 10)

                UIBuilder.addActionCard(pageSettings, "Exportar Configuracoes (Copiar Codigo)", "Gera codigo com seus Keybinds, Waypoints e Perfis de jogos", "Copiar >", function()
                    local code = profiles:exportCode({ theme = auth.savedTheme, wallpaper = currentWallpaper })
                    cfgBox.Text = code
                    if setclipboard then pcall(setclipboard, code) end
                    notify("Config Exportada", "Codigo copiado para a area de transferencia!", "ok")
                end)

                UIBuilder.addActionCard(pageSettings, "Importar Configuracoes", "Aplica o codigo VELYCH1-... colado acima", "Importar >", function()
                    local okI, metaOrErr = profiles:importCode(cfgBox.Text)
                    if okI then
                        if type(metaOrErr) == "table" and metaOrErr.wallpaper then
                            currentWallpaper = metaOrErr.wallpaper
                            refreshWallpaper()
                        end
                        notify("Config Importada", "Perfis, Keybinds e Waypoints restaurados!", "ok")
                    else
                        notify("Erro ao Importar", tostring(metaOrErr), "err")
                    end
                end)

                if CloudMod then
                    UIBuilder.addActionCard(pageSettings, "Backup na Nuvem: Salvar", "Salva seus Keybinds, Waypoints, Tema e Wallpaper na sua conta", "Salvar >", function()
                        Util.playSfx("click", profiles.data.uiSfx)
                        task.spawn(function()
                            local okC, errC = CloudMod.saveCloudConfig(account, {
                                profile = profiles.data,
                                theme = auth.savedTheme,
                                wallpaper = currentWallpaper
                            })
                            notify("Nuvem", okC and "Backup salvo na nuvem com sucesso!" or tostring(errC or "Erro ao salvar."), okC and "ok" or "err")
                        end)
                    end)

                    UIBuilder.addActionCard(pageSettings, "Backup na Nuvem: Carregar", "Restaura suas configuracoes salvas de outro PC ou celular", "Carregar >", function()
                        Util.playSfx("click", profiles.data.uiSfx)
                        task.spawn(function()
                            local okC, data, errC = CloudMod.loadCloudConfig(account)
                            if okC and type(data) == "table" then
                                if type(data.profile) == "table" then
                                    for k, v in pairs(data.profile) do profiles.data[k] = v end
                                    profiles:save()
                                end
                                if data.wallpaper then
                                    currentWallpaper = data.wallpaper
                                    auth.savedWallpaper = data.wallpaper
                                    auth:save()
                                    refreshWallpaper()
                                end
                                if data.profile and data.profile.bgEffect then bgEffect = data.profile.bgEffect end
                                notify("Nuvem", "Configuracoes restauradas da nuvem!", "ok")
                            else
                                notify("Nuvem", tostring(errC or "Nenhum backup encontrado."), "warn")
                            end
                        end)
                    end)
                end

                -- Gerenciador de Keybinds Personalizados
                local bindDefs = {
                    { id = "ToggleMenu", label = "Atalho: Ocultar / Exibir Menu" },
                    { id = "AutoClick", label = "Atalho: Auto Clicker" },
                    { id = "Fly", label = "Atalho: Fly [VIP]" },
                    { id = "Noclip", label = "Atalho: Noclip [VIP]" },
                    { id = "PlayerEsp", label = "Atalho: Player ESP [VIP]" }
                }
                for _, bd in ipairs(bindDefs) do
                    local _, curName = profiles:getKeybind(bd.id)
                    UIBuilder.addActionCard(pageSettings, bd.label, "Clique e pressione a nova tecla desejada", "[" .. curName .. "]", function()
                        capturingBind = bd.id
                        notify("Keybind", "Pressione qualquer tecla para " .. bd.id .. "...", "warn")
                    end)
                end

                for _, wp in ipairs(Themes.Wallpapers) do
                    UIBuilder.addActionCard(pageSettings, "Wallpaper: " .. wp.name, wp.desc, "Aplicar >", function()
                        currentWallpaper = wp.name
                        auth.savedWallpaper = wp.name
                        auth:save()
                        refreshWallpaper()
                        notify("Wallpaper", wp.name .. " aplicado!", "ok")
                    end)
                end

                for _, tName in ipairs({ "Natal (Christmas)", "Velych Dark", "Crimson Flame", "Obsidian Gold", "Halloween", "Ano Novo", "Carnaval" }) do
                    local preset = Themes.Presets[tName]
                    UIBuilder.addActionCard(pageSettings, "Tema: " .. tName, "Altera bordas, acento e paleta do vidro", "Usar >", function()
                        for k, v in pairs(preset) do THEME[k] = v end
                        snowEnabled = (preset.Snow == true) or (preset.DefaultEffect ~= nil)
                        if preset.DefaultEffect then
                            bgEffect = preset.DefaultEffect
                            profiles.data.bgEffect = bgEffect
                            profiles:save()
                        elseif preset.Snow then
                            bgEffect = "Neve"
                        end
                        if preset.DefaultWallpaper then
                            currentWallpaper = preset.DefaultWallpaper
                            auth.savedWallpaper = currentWallpaper
                        end
                        auth.savedTheme = tName
                        auth:save()
                        for _, fn in ipairs(themeHooks) do pcall(fn) end
                        if watermark then watermark.refreshTheme(THEME) end
                        if miniPlayer then miniPlayer.refreshTheme(THEME) end
                        if toastMgr then toastMgr.refreshTheme(THEME) end
                        notify("Tema", tName .. " aplicado!", "ok")
                    end)
                end
            end

            -- ABA PIANO STUDIO + TECLADO VISUAL AO VIVO + CLASSES
            do
                -- Teclado Visual Ao Vivo (2 Oitavas: C4-B5)
                local kbWrap = Instance.new("Frame")
                kbWrap.Size = UDim2.new(1, 0, 0, 74)
                kbWrap.BackgroundColor3 = THEME.Card
                kbWrap.BackgroundTransparency = 0.28
                kbWrap.ClipsDescendants = true
                kbWrap.ZIndex = 7
                kbWrap.Parent = pageMain
                Util.corner(kbWrap, 8)
                Util.stroke(kbWrap, THEME.Border, 1)

                local whiteKeys, blackKeys = {}, {}
                local whiteNotes = { 0, 2, 4, 5, 7, 9, 11 }
                local blackOffsets = { [1] = 0.68, [3] = 1.68, [6] = 3.68, [8] = 4.68, [10] = 5.68 }
                local totalW = 14
                for oct = 0, 1 do
                    for wi, semi in ipairs(whiteNotes) do
                        local idx = oct * 7 + (wi - 1)
                        local k = Instance.new("Frame")
                        k.Size = UDim2.new(1 / totalW, -2, 1, -8)
                        k.Position = UDim2.new(idx / totalW, 1, 0, 4)
                        k.BackgroundColor3 = Color3.fromRGB(235, 238, 244)
                        k.BorderSizePixel = 0
                        k.ZIndex = 8
                        k.Parent = kbWrap
                        Util.corner(k, 3)
                        whiteKeys[(oct * 12) + semi] = k
                    end
                    for semi, off in pairs(blackOffsets) do
                        local k = Instance.new("Frame")
                        k.Size = UDim2.new((1 / totalW) * 0.64, 0, 0.58, 0)
                        k.Position = UDim2.new(((oct * 7) + off) / totalW, 0, 0, 4)
                        k.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
                        k.BorderSizePixel = 0
                        k.ZIndex = 9
                        k.Parent = kbWrap
                        Util.corner(k, 3)
                        blackKeys[(oct * 12) + semi] = k
                    end
                end

                engine.onNoteHit = function(keyInfo)
                    if not keyInfo or not keyInfo.midi then return end
                    local slot = (keyInfo.midi - 48) % 24
                    local wk = whiteKeys[slot]
                    local bk = blackKeys[slot]
                    if wk then wk.BackgroundColor3 = THEME.Accent end
                    if bk then bk.BackgroundColor3 = THEME.Accent end
                end
                engine.onNoteRelease = function(keyInfo)
                    if not keyInfo or not keyInfo.midi then return end
                    local slot = (keyInfo.midi - 48) % 24
                    local wk = whiteKeys[slot]
                    local bk = blackKeys[slot]
                    if wk then wk.BackgroundColor3 = Color3.fromRGB(235, 238, 244) end
                    if bk then bk.BackgroundColor3 = Color3.fromRGB(22, 24, 30) end
                end

                local function playSong(song, fromList)
                    if not fromList then playlists.activePlaylistIndex = nil end
                    playlists:recordHistory(song.id)
                    engine:play(song)
                    nowTitle.Text = song.title
                    nowSub.Text = song.artist .. " • " .. tostring(song.bpm) .. " BPM"
                    if auth and auth.reportEvent then auth:reportEvent("song") end
                    if stats then stats:recordSong(function(ach) notify("Conquista!", ach.name, "ok") end) end
                    notify("Piano", song.title, "ok")
                end

                UIBuilder.addSlider(pageMain, "Velocidade", 0.4, 2.5, 1.0, 0.1, "x", function(v) engine.speed = v end)
                UIBuilder.addSlider(pageMain, "Transposicao", -12, 12, 0, 1, " st", function(v) engine.transpose = v end)
                UIBuilder.addSlider(pageMain, "Chord Roll", 0, 40, 14, 2, " ms", function(v) engine.chordRollMs = v end)
                UIBuilder.addSlider(pageMain, "Sustain", 30, 130, 92, 5, "%", function(v) engine.sustainScale = v / 100 end)

                local function popSongs(page, cls)
                    for _, s in ipairs(SongLibrary.Songs) do
                        if s.class == cls then
                            UIBuilder.addActionCard(page, s.title, s.artist .. " • " .. tostring(s.bpm) .. " BPM • " .. (s.difficulty or "Piano"), "Tocar >", function() playSong(s) end)
                        end
                    end
                end
                popSongs(pageNatal, "Natal")
                popSongs(pageDesenhos, "Desenhos")
                popSongs(pageSad, "Melancólicas")
                popSongs(pageAnime, "Anime & Jogos")
                popSongs(pageClassic, "Clássicas")

                for idx, pl in ipairs(playlists.playlists) do
                    UIBuilder.addActionCard(pageLists, pl.name, tostring(#pl.songs) .. " musicas", "Tocar >", function()
                        if #pl.songs == 0 then return end
                        playlists.activePlaylistIndex = idx
                        playlists.activePlaylistCursor = 1
                        local s = playlists:findSongById(pl.songs[1])
                        if s then playSong(s, true) end
                    end)
                end

                local cTitle = Instance.new("TextBox")
                cTitle.Size = UDim2.new(1, 0, 0, 32)
                cTitle.BackgroundColor3 = THEME.Input
                cTitle.PlaceholderText = "Titulo da partitura..."
                cTitle.Text = ""
                cTitle.Font = Enum.Font.Gotham
                cTitle.TextSize = 11
                cTitle.TextColor3 = THEME.Text
                cTitle.PlaceholderColor3 = THEME.SubText
                cTitle.ZIndex = 7
                cTitle.Parent = pageCustom
                Util.corner(cTitle, 6)
                Util.stroke(cTitle, THEME.Border, 1)
                Util.pad(cTitle, 0, 10, 0, 10)

                local cSheet = Instance.new("TextBox")
                cSheet.Size = UDim2.new(1, 0, 0, 96)
                cSheet.BackgroundColor3 = THEME.Input
                cSheet.PlaceholderText = "Cole sua VP Sheet ([tuo] a s - [ypd])..."
                cSheet.Text = ""
                cSheet.Font = Enum.Font.Code
                cSheet.TextSize = 11
                cSheet.TextColor3 = THEME.Text
                cSheet.PlaceholderColor3 = THEME.SubText
                cSheet.MultiLine = true
                cSheet.TextWrapped = true
                cSheet.ZIndex = 7
                cSheet.Parent = pageCustom
                Util.corner(cSheet, 6)
                Util.stroke(cSheet, THEME.Border, 1)
                Util.pad(cSheet, 6, 8, 6, 8)

                UIBuilder.addActionCard(pageCustom, "Salvar e Tocar VP Sheet", "Adiciona na biblioteca e inicia imediatamente", "Tocar >", function()
                    if cSheet.Text:gsub("%s+", "") == "" then return end
                    local s = playlists:addCustomSong(cTitle.Text ~= "" and cTitle.Text or "Custom", account.username, 110, cSheet.Text, "vp")
                    cTitle.Text = ""
                    cSheet.Text = ""
                    playSong(s)
                end)

                -- Gravador de Piano (toca no teclado -> gera VP Sheet!)
                if pianoRec then
                    UIBuilder.addActionCard(pageCustom, "Modo Gravacao de Piano (Gravar / Parar)", "Toque no teclado para gravar e gerar uma VP Sheet pronta", "Gravar >", function()
                        if pianoRec.recording then
                            local sheet, count = pianoRec:stop()
                            if sheet ~= "" then
                                cSheet.Text = sheet
                                if setclipboard then pcall(setclipboard, sheet) end
                                notify("Gravador Piano", "Gravadas " .. tostring(count) .. " notas! Sheet colocada acima e copiada.", "ok")
                            else
                                notify("Gravador Piano", "Nenhuma tecla de piano gravada.", "warn")
                            end
                        else
                            pianoRec:start()
                            notify("Gravador Piano", "Gravando teclas! Toque no teclado e clique aqui novamente para finalizar.", "warn")
                        end
                    end)
                end

                -- Importar Partitura por Link (Pastebin Raw / GitHub Raw)
                local urlBox = Instance.new("TextBox")
                urlBox.Size = UDim2.new(1, 0, 0, 32)
                urlBox.BackgroundColor3 = THEME.Input
                urlBox.PlaceholderText = "Link direto de partitura (Pastebin raw / GitHub raw)..."
                urlBox.Text = ""
                urlBox.Font = Enum.Font.Gotham
                urlBox.TextSize = 11
                urlBox.TextColor3 = THEME.Text
                urlBox.PlaceholderColor3 = THEME.SubText
                urlBox.ZIndex = 7
                urlBox.Parent = pageCustom
                Util.corner(urlBox, 6)
                Util.stroke(urlBox, THEME.Border, 1)
                Util.pad(urlBox, 0, 10, 0, 10)

                UIBuilder.addActionCard(pageCustom, "Importar Partitura por Link", "Baixa a VP Sheet do link acima e toca na hora", "Importar >", function()
                    local u = urlBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
                    if u == "" or not (u:sub(1, 8) == "https://" or u:sub(1, 7) == "http://") then
                        notify("Importar", "Informe um link https:// valido.", "warn")
                        return
                    end
                    task.spawn(function()
                        local ok, raw = pcall(function() return game:HttpGet(u) end)
                        if ok and type(raw) == "string" and #raw > 3 then
                            local s = playlists:addCustomSong(cTitle.Text ~= "" and cTitle.Text or "Importada", "Link", 110, raw, "vp")
                            urlBox.Text = ""
                            playSong(s)
                        else
                            notify("Importar", "Falha ao baixar partitura do link.", "err")
                        end
                    end)
                end)

                local function fmtT(sec)
                    sec = math.max(0, math.floor(sec + 0.5))
                    return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
                end
                engine.onProgress = function(e, tot)
                    progFill.Size = UDim2.new((tot > 0) and math.clamp(e / tot, 0, 1) or 0, 0, 1, 0)
                    timeLbl.Text = fmtT(e) .. " / " .. fmtT(tot)
                end
                engine.onStateChanged = function()
                    dPlay.Text = (engine.isPlaying and not engine.isPaused) and "Pause" or "Play"
                end
                local function playNext()
                    if playlists.activePlaylistIndex then
                        local pl = playlists.playlists[playlists.activePlaylistIndex]
                        if pl and #pl.songs > 0 then
                            playlists.activePlaylistCursor = (playlists.activePlaylistCursor % #pl.songs) + 1
                            local s = playlists:findSongById(pl.songs[playlists.activePlaylistCursor])
                            if s then playSong(s, true) end
                        end
                    end
                end
                engine.onSongFinished = function()
                    if engine.loopMode == "song" and engine.currentSong then engine:play(engine.currentSong)
                    else playNext() end
                end
                dPlay.MouseButton1Click:Connect(function()
                    if engine.isPlaying then engine:pause()
                    elseif engine.currentSong then engine:play()
                    elseif #SongLibrary.Songs > 0 then playSong(SongLibrary.Songs[1]) end
                end)
                dStop.MouseButton1Click:Connect(function() engine:stop() end)
                dNext.MouseButton1Click:Connect(playNext)
                dPrev.MouseButton1Click:Connect(function() engine:seekPercent(0) end)
                dLoop.MouseButton1Click:Connect(function()
                    if engine.loopMode == "none" then engine.loopMode = "song" dLoop.Text = "Loop: 1x"
                    elseif engine.loopMode == "song" then engine.loopMode = "list" dLoop.Text = "Loop: All"
                    else engine.loopMode = "none" dLoop.Text = "Loop: Off" end
                end)
                progBg.MouseButton1Down:Connect(function(x)
                    if progBg.AbsoluteSize.X > 0 then engine:seekPercent((x - progBg.AbsolutePosition.X) / progBg.AbsoluteSize.X) end
                end)
            end

            -- ABA ADMIN (EXCLUSIVA DO DONO)
            if pageAdmin and account.isOwner then
                local lp = Util.Services.Players.LocalPlayer
                UIBuilder.addToggle(pageAdmin, "Simular Modo Free (Preview)", "Testa os bloqueios [VIP]", false, function(v) previewFreeMode = v end)
                UIBuilder.addActionCard(pageAdmin, "Enviar Log de Teste ao Relay Discord", "Testa o Cloudflare Worker configurado", "Testar >", function()
                    task.spawn(function()
                        local ok = auth:sendTelemetry("Teste Admin Relay", account, Detected, "Disparado do painel Admin.")
                        notify("Relay", ok and "Log enviado para o Discord!" or "Verifique o Worker.", ok and "ok" or "err")
                    end)
                end)

                local jidIn = Instance.new("TextBox")
                jidIn.Size = UDim2.new(1, 0, 0, 32)
                jidIn.BackgroundColor3 = THEME.Input
                jidIn.PlaceholderText = "Cole o JobId do servidor (do Discord) para entrar..."
                jidIn.Text = ""
                jidIn.Font = Enum.Font.Gotham
                jidIn.TextSize = 11
                jidIn.TextColor3 = THEME.Text
                jidIn.PlaceholderColor3 = THEME.SubText
                jidIn.ZIndex = 7
                jidIn.Parent = pageAdmin
                Util.corner(jidIn, 6)
                Util.stroke(jidIn, THEME.Border, 1)
                Util.pad(jidIn, 0, 10, 0, 10)

                UIBuilder.addActionCard(pageAdmin, "Entrar no Servidor (JobId)", "Teleporta para o JobId informado neste jogo", "Entrar >", function()
                    local jid = (jidIn.Text or ""):gsub("%s+", "")
                    if jid ~= "" and Util.Services.TeleportService then
                        pcall(function() Util.Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, jid, lp) end)
                    end
                end)

                for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                    UIBuilder.addActionCard(pageAdmin, plr.Name .. " (ID " .. tostring(plr.UserId) .. ")", "Clique para teleportar ate o jogador", "TP >", function()
                        local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then universal:teleportTo(hrp.Position + Vector3.new(0, 3, 0)) end
                    end)
                end
            end

            -- Controles de Janela & Cleanup
            btnMin.MouseButton1Click:Connect(function()
                isMinimized = not isMinimized
                body.Visible = not isMinimized
                dock.Visible = (not isMinimized) and pianoVisible
                Util.tween(main, 0.2, { Size = isMinimized and UDim2.new(0, 340, 0, 40) or (isExpanded and EXPANDED_SIZE or NORMAL_SIZE) })
            end)
            btnMax.MouseButton1Click:Connect(function()
                if isMinimized then isMinimized = false body.Visible = true dock.Visible = pianoVisible end
                isExpanded = not isExpanded
                Util.tween(main, 0.22, { Size = isExpanded and EXPANDED_SIZE or NORMAL_SIZE })
            end)

            local keyConn
            local function fullCleanup()
                hubAlive = false
                if keyConn then keyConn:Disconnect() keyConn = nil end
                if watermark then watermark.destroy() end
                if miniPlayer then miniPlayer.destroy() end
                if toastMgr then toastMgr.destroy() end
                if macro then macro:destroy() end
                if pianoRec then pianoRec:destroy() end
                if visuals then visuals:destroy() end
                universal:stopSpectate()
                engine:stop()
                music:destroy()
                universal:destroy()
                for _, fn in ipairs(gameCleanup) do pcall(fn) end
                if screenGui and screenGui.Parent then screenGui:Destroy() end
            end

            btnClose.MouseButton1Click:Connect(function()
                local tw = Util.tween(main, 0.18, { Size = UDim2.new(0, 680, 0, 420), BackgroundTransparency = 1 })
                if tw then tw.Completed:Wait() end
                fullCleanup()
            end)

            keyConn = Util.Services.UserInputService.InputBegan:Connect(function(inp, gp)
                if gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if capturingBind then
                    local target = capturingBind
                    capturingBind = nil
                    profiles:setKeybind(target, inp.KeyCode)
                    notify("Keybind Salvo", target .. " -> " .. inp.KeyCode.Name, "ok")
                    return
                end

                local kc = inp.KeyCode
                if kc == profiles:getKeybind("ToggleMenu") then
                    main.Visible = not main.Visible
                elseif kc == profiles:getKeybind("AutoClick") then
                    universal:setAutoClick(not universal.autoClick)
                    notify("Auto Clicker", universal.autoClick and "Ativado" or "Desativado", universal.autoClick and "ok" or "warn")
                elseif kc == profiles:getKeybind("Fly") then
                    if hasPremium() then
                        universal:setFly(not universal.fly)
                        notify("Fly", universal.fly and "Ativado" or "Desativado", universal.fly and "ok" or "warn")
                    else
                        notify("Premium", "Fly e exclusivo VIP / Dono.", "warn")
                    end
                elseif kc == profiles:getKeybind("Noclip") then
                    if hasPremium() then
                        universal.noclip = not universal.noclip
                        notify("Noclip", universal.noclip and "Ativado" or "Desativado", universal.noclip and "ok" or "warn")
                    else
                        notify("Premium", "Noclip e exclusivo VIP / Dono.", "warn")
                    end
                elseif kc == profiles:getKeybind("PlayerEsp") then
                    if hasPremium() then
                        universal:setPlayerEsp(not universal.playerEsp)
                        notify("Player ESP", universal.playerEsp and "Ativado" or "Desativado", universal.playerEsp and "ok" or "warn")
                    else
                        notify("Premium", "Player ESP e exclusivo VIP / Dono.", "warn")
                    end
                end
            end)

            local env = (getgenv and getgenv()) or _G
            env.TempoHubCleanup = fullCleanup

            local lastAnnouncement = tostring(RemoteConfig.announcement or "")
            local lastRadioTs = (type(RemoteConfig.radio) == "table" and tonumber(RemoteConfig.radio.updatedAt)) or 0
            task.spawn(function()
                auth:sendHeartbeat(account, Detected, HubVersion)
                while hubAlive do
                    task.wait(90)
                    if not hubAlive then break end
                    auth:sendHeartbeat(account, Detected, HubVersion)
                    local valid, reason = auth:verifyActiveSession()
                    if not valid then
                        notify("Licenca", tostring(reason), "err")
                        task.wait(1.5)
                        fullCleanup()
                        break
                    end
                    if FetchConfig then
                        local liveCfg = FetchConfig()
                        if liveCfg then
                            if liveCfg.announcement and tostring(liveCfg.announcement) ~= lastAnnouncement and tostring(liveCfg.announcement) ~= "" then
                                lastAnnouncement = tostring(liveCfg.announcement)
                                Util.playSfx("toast", profiles.data.uiSfx)
                                notify("Anuncio TempoHub", lastAnnouncement, "ok")
                            end
                            if profiles.data.radioSync == true and type(liveCfg.radio) == "table" and liveCfg.radio.source and liveCfg.radio.source ~= "" then
                                local rTs = tonumber(liveCfg.radio.updatedAt) or 0
                                if rTs > lastRadioTs then
                                    lastRadioTs = rTs
                                    music:playTrackObject({ title = liveCfg.radio.title or "Radio TempoHub", source = liveCfg.radio.source, kind = "Radio" })
                                    notify("Radio TempoHub", "Tocando agora: " .. tostring(liveCfg.radio.title), "ok")
                                end
                            end
                            if not account.isOwner then
                                if liveCfg.maintenance == true then
                                    notify("Manutencao", tostring(liveCfg.maintenanceMessage or "Hub pausado para atualizacao."), "warn")
                                    task.wait(2.0)
                                    fullCleanup()
                                    break
                                end
                                local isBanned, banReason = auth:checkRemoteBan(liveCfg, account)
                                if isBanned then
                                    notify("Acesso Bloqueado", tostring(banReason), "err")
                                    task.wait(2.0)
                                    fullCleanup()
                                    break
                                end
                            end
                        end
                    end
                end
            end)

            switchTab(initialTab or Detected.tabName)
            notify("TempoHub v" .. HubVersion, "Injetado em " .. Detected.gameName, "ok")
        end

        showAuthStage()
    end

    return HubUI
end
