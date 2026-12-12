-- TempoHub v4.0 // Velych Ultra-Animated Glass Redesign (Sidebar Enxuta + Sub-Abas + Grid 2 Colunas + Logo + Radar de Itens)
return function(ctx)
    local HubVersion = ctx.Version or "4.0"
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
    local ComponentsMod = ctx.ComponentsMod
    local Radar2DMod = ctx.Radar2DMod
    local ActiveListMod = ctx.ActiveListMod
    local AutopilotMod = ctx.AutopilotMod
    local VelychAIMod = ctx.VelychAIMod
    local RemoteConfig = ctx.RemoteConfig or {}
    local FetchConfig = ctx.FetchConfig
    local ImportFn = ctx.ImportFn

    local HubUI = {}

    local function createScreen()
        local sg = Instance.new("ScreenGui")
        sg.Name = "TempoHub_Velych_V4"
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
        layer.BackgroundTransparency = 1
        layer.ClipsDescendants = true
        layer.ZIndex = 1
        layer.Parent = parent

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Crop
        img.ImageTransparency = 0.44
        img.ZIndex = 1
        img.Parent = layer

        local dim = Instance.new("Frame")
        dim.Size = UDim2.new(1, 0, 1, 0)
        dim.BackgroundColor3 = THEME.Bg
        dim.BackgroundTransparency = math.clamp(getGlassDim(), 0.25, 0.85)
        dim.BorderSizePixel = 0
        dim.ZIndex = 2
        dim.Parent = layer

        local function refresh()
            dim.BackgroundColor3 = THEME.Bg
            dim.BackgroundTransparency = math.clamp(getGlassDim(), 0.25, 0.85)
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

    local function attachEffect(parent, isOnFn, isAliveFn, getModeFn)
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
                        Util.tween(f, dur, { Position = UDim2.new(sx, math.random(-55, 55), 0, -12), BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    elseif mode == "Fogos" then
                        local sy = math.random(12, 75) / 100
                        local pal = { Color3.fromRGB(255, 210, 72), Color3.fromRGB(245, 88, 178), Color3.fromRGB(78, 218, 158), Color3.fromRGB(92, 182, 255) }
                        f.Position = UDim2.new(sx, 0, sy, 0)
                        f.BackgroundColor3 = pal[math.random(1, #pal)]
                        f.BackgroundTransparency = 0.08
                        local ang = math.rad(math.random(0, 359))
                        local dist = math.random(28, 72)
                        local dur = math.random(8, 15) / 10
                        Util.tween(f, dur, { Position = UDim2.new(sx, math.floor(math.cos(ang) * dist), sy, math.floor(math.sin(ang) * dist)), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    elseif mode == "Estrelas" then
                        f.Size = UDim2.new(0, math.random(2, 3), 0, math.random(2, 3))
                        f.Position = UDim2.new(sx, 0, math.random(6, 94) / 100, 0)
                        f.BackgroundColor3 = (math.random(1, 3) == 1) and Color3.fromRGB(130, 195, 255) or Color3.fromRGB(245, 248, 255)
                        f.BackgroundTransparency = 0.9
                        local dur = math.random(14, 28) / 10
                        Util.tween(f, dur * 0.5, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Sine)
                        task.delay(dur * 0.5, function() if f and f.Parent then Util.tween(f, dur * 0.5, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine) end end)
                        task.delay(dur + 0.1, function() if f and f.Parent then f:Destroy() end end)
                    else
                        f.Position = UDim2.new(sx, 0, 0, -8)
                        f.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
                        f.BackgroundTransparency = math.random(20, 50) / 100
                        local dur = math.random(30, 55) / 10
                        Util.tween(f, dur, { Position = UDim2.new(sx, math.random(-40, 40), 1, 12), BackgroundTransparency = 1 }, Enum.EasingStyle.Linear)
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
                    table.insert(music.tracks, 1, { title = tostring(m.title), source = tostring(m.source), kind = tostring(m.kind or "Remoto"), category = "Online / Custom" })
                end
            end
        end

        local themeName = (auth.savedTheme and Themes.Presets[auth.savedTheme]) and auth.savedTheme or Themes.getDefault().Name
        local THEME = {}
        for k, v in pairs(Themes.Presets[themeName]) do THEME[k] = v end
        local currentWallpaper = auth.savedWallpaper or THEME.DefaultWallpaper or "Christmas Snow"
        local glassDim = 0.48
        local snowEnabled = (THEME.Snow == true) or (THEME.DefaultEffect ~= nil)

        local stats = StatsMod and StatsMod.new() or nil
        local toastMgr = ToastMod and ToastMod.create(screenGui, THEME) or nil
        local function notify(title, msg, kind)
            if stats then stats:pushNotification(title, msg, kind) end
            if toastMgr then toastMgr.show(title, msg, kind, 3.6) end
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
            local st = Util.stroke(box, THEME.Accent, 1.4)

            local ft = Instance.new("TextLabel")
            ft.Size = UDim2.new(1, 0, 1, 0)
            ft.BackgroundTransparency = 1
            ft.Text = "TH"
            ft.Font = Enum.Font.GothamBlack
            ft.TextSize = math.max(9, math.floor(sz * 0.42))
            ft.TextColor3 = THEME.Accent
            ft.ZIndex = 9
            ft.Parent = box

            local img = Instance.new("ImageLabel")
            img.Size = UDim2.new(1, 0, 1, 0)
            img.BackgroundTransparency = 1
            img.ScaleType = Enum.ScaleType.Crop
            img.ZIndex = 10
            img.Parent = box
            Util.corner(img, math.floor(sz * 0.26))
            task.spawn(function()
                local uri = Util.loadRemoteAsset("Assets/logo_tempohub.jpg", BaseUrl, "")
                if uri ~= "" and img and img.Parent then img.Image = uri ft.Visible = false end
            end)
            return box, st
        end

        local showLauncherStage
        local launchMainMenu

        -- =================================================================
        -- ETAPA 1: LOGIN SPLIT-PANEL OBSIDIAN GLASS (ELITE)
        -- =================================================================
        local function showAuthStage()
            local alive = true
            local win = Instance.new("Frame")
            win.Size = UDim2.new(0, 480, 0, 290)
            win.Position = UDim2.new(0.5, -260, 0.5, -160)
            win.BackgroundColor3 = THEME.Bg
            win.BackgroundTransparency = 0.22
            win.ClipsDescendants = true
            win.Active = true
            win.Parent = screenGui
            Util.corner(win, 8)
            Util.stroke(win, THEME.Accent, 1, 0.35)
            makeDraggable(win, win)
            Util.tween(win, 0.26, { Size = UDim2.new(0, 520, 0, 320) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

            local m1 = Instance.new("TextButton")
            m1.Size = UDim2.new(0, 1, 0, 1)
            m1.BackgroundTransparency = 1
            m1.Text = ""
            m1.Modal = true
            m1.Parent = win

            buildGlassBackdrop(win, THEME, function() return currentWallpaper end, function() return 0.52 end)
            attachEffect(win, function() return snowEnabled end, function() return alive and win.Parent ~= nil end, function() return THEME.DefaultEffect or "Neve" end)

            -- Linha degradê superior
            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 2)
            topLine.BackgroundColor3 = THEME.Accent
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 12
            topLine.Parent = win
            local tlG = Instance.new("UIGradient")
            tlG.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) })
            tlG.Parent = topLine

            -- Coluna Esquerda: Identidade / Marca
            local leftCol = Instance.new("Frame")
            leftCol.Size = UDim2.new(0, 186, 1, 0)
            leftCol.BackgroundColor3 = THEME.Sidebar
            leftCol.BackgroundTransparency = 0.36
            leftCol.BorderSizePixel = 0
            leftCol.ZIndex = 6
            leftCol.Parent = win

            local lDiv = Instance.new("Frame")
            lDiv.Size = UDim2.new(0, 1, 1, 0)
            lDiv.Position = UDim2.new(1, -1, 0, 0)
            lDiv.BackgroundColor3 = THEME.Border
            lDiv.BackgroundTransparency = 0.55
            lDiv.BorderSizePixel = 0
            lDiv.ZIndex = 7
            lDiv.Parent = leftCol

            makeLogoBadge(leftCol, 52, UDim2.new(0.5, -26, 0, 56))

            local brandT = Instance.new("TextLabel")
            brandT.Size = UDim2.new(1, -20, 0, 20)
            brandT.Position = UDim2.new(0, 10, 0, 120)
            brandT.BackgroundTransparency = 1
            brandT.Text = "TEMPOHUB"
            brandT.Font = Enum.Font.GothamBlack
            brandT.TextSize = 15
            brandT.TextColor3 = THEME.Text
            brandT.ZIndex = 8
            brandT.Parent = leftCol

            local brandSub = Instance.new("TextLabel")
            brandSub.Size = UDim2.new(1, -20, 0, 14)
            brandSub.Position = UDim2.new(0, 10, 0, 141)
            brandSub.BackgroundTransparency = 1
            brandSub.Text = "VELYCH SUITE  •  v" .. HubVersion
            brandSub.Font = Enum.Font.GothamSemibold
            brandSub.TextSize = 9
            brandSub.TextColor3 = THEME.Accent
            brandSub.ZIndex = 8
            brandSub.Parent = leftCol

            local gameChip = Instance.new("TextLabel")
            gameChip.Size = UDim2.new(1, -24, 0, 24)
            gameChip.Position = UDim2.new(0, 12, 1, -64)
            gameChip.BackgroundColor3 = THEME.Card
            gameChip.BackgroundTransparency = 0.45
            gameChip.Text = Detected.gameName
            gameChip.Font = Enum.Font.GothamMedium
            gameChip.TextSize = 9
            gameChip.TextColor3 = THEME.SubText
            gameChip.TextTruncate = Enum.TextTruncate.AtEnd
            gameChip.ZIndex = 8
            gameChip.Parent = leftCol
            Util.corner(gameChip, 5)
            Util.stroke(gameChip, THEME.Border, 1, 0.55)

            local secFoot = Instance.new("TextLabel")
            secFoot.Size = UDim2.new(1, -20, 0, 14)
            secFoot.Position = UDim2.new(0, 10, 1, -28)
            secFoot.BackgroundTransparency = 1
            secFoot.Text = "●  CONEXAO SEGURA TLS"
            secFoot.Font = Enum.Font.GothamBold
            secFoot.TextSize = 8
            secFoot.TextColor3 = THEME.Success
            secFoot.ZIndex = 8
            secFoot.Parent = leftCol

            -- Coluna Direita: Autenticacao
            local rightCol = Instance.new("Frame")
            rightCol.Size = UDim2.new(1, -186, 1, 0)
            rightCol.Position = UDim2.new(0, 186, 0, 0)
            rightCol.BackgroundTransparency = 1
            rightCol.ZIndex = 6
            rightCol.Parent = win

            local closeB = Instance.new("TextButton")
            closeB.Size = UDim2.new(0, 26, 0, 26)
            closeB.Position = UDim2.new(1, -32, 0, 8)
            closeB.BackgroundTransparency = 1
            closeB.Text = "×"
            closeB.Font = Enum.Font.Gotham
            closeB.TextSize = 16
            closeB.TextColor3 = THEME.SubText
            closeB.ZIndex = 9
            closeB.Parent = rightCol
            closeB.MouseButton1Click:Connect(function() alive = false screenGui:Destroy() end)

            -- Tabs Underline (Entrar | Registrar)
            local tabBar = Instance.new("Frame")
            tabBar.Size = UDim2.new(1, -40, 0, 28)
            tabBar.Position = UDim2.new(0, 20, 0, 22)
            tabBar.BackgroundTransparency = 1
            tabBar.ZIndex = 7
            tabBar.Parent = rightCol

            local tabBase = Instance.new("Frame")
            tabBase.Size = UDim2.new(1, 0, 0, 1)
            tabBase.Position = UDim2.new(0, 0, 1, -1)
            tabBase.BackgroundColor3 = THEME.Border
            tabBase.BackgroundTransparency = 0.55
            tabBase.BorderSizePixel = 0
            tabBase.ZIndex = 7
            tabBase.Parent = tabBar

            local tabUl = Instance.new("Frame")
            tabUl.Size = UDim2.new(0.5, -6, 0, 2)
            tabUl.Position = UDim2.new(0, 0, 1, -2)
            tabUl.BackgroundColor3 = THEME.Accent
            tabUl.BorderSizePixel = 0
            tabUl.ZIndex = 9
            tabUl.Parent = tabBar

            local function mkTab(txt, xS)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0.5, 0, 1, -2)
                b.Position = UDim2.new(xS, 0, 0, 0)
                b.BackgroundTransparency = 1
                b.Text = txt
                b.Font = Enum.Font.GothamBold
                b.TextSize = 11
                b.TextColor3 = THEME.SubText
                b.ZIndex = 8
                b.Parent = tabBar
                return b
            end
            local tabLogin = mkTab("ENTRAR", 0)
            local tabReg = mkTab("REGISTRAR", 0.5)

            local function mkBox(ph, y)
                local b = Instance.new("TextBox")
                b.Size = UDim2.new(1, -40, 0, 32)
                b.Position = UDim2.new(0, 20, 0, y)
                b.BackgroundColor3 = THEME.Input
                b.BackgroundTransparency = 0.28
                b.PlaceholderText = ph
                b.Text = ""
                b.Font = Enum.Font.Gotham
                b.TextSize = 11
                b.TextColor3 = THEME.Text
                b.PlaceholderColor3 = THEME.SubText
                b.ClearTextOnFocus = false
                b.ZIndex = 7
                b.Parent = rightCol
                Util.corner(b, 5)
                local st = Util.stroke(b, THEME.Border, 1, 0.45)
                Util.pad(b, 0, 10, 0, 10)
                b.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent, Transparency = 0.1 }) end)
                b.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = THEME.Border, Transparency = 0.45 }) end)
                return b
            end
            local userIn = mkBox("Usuario", 70)
            if auth.lastUser ~= "" then userIn.Text = auth.lastUser end
            local passIn = mkBox("Senha", 110)
            local keyIn = mkBox("Chave de Licenca (KeyAuth)", 150)

            local statusLbl = Instance.new("TextLabel")
            statusLbl.Size = UDim2.new(1, -40, 0, 18)
            statusLbl.Position = UDim2.new(0, 20, 0, 192)
            statusLbl.BackgroundTransparency = 1
            statusLbl.Text = ""
            statusLbl.Font = Enum.Font.GothamMedium
            statusLbl.TextSize = 10
            statusLbl.TextColor3 = THEME.Danger
            statusLbl.TextXAlignment = Enum.TextXAlignment.Left
            statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
            statusLbl.ZIndex = 7
            statusLbl.Parent = rightCol

            local submitB = Instance.new("TextButton")
            submitB.Size = UDim2.new(1, -40, 0, 34)
            submitB.Position = UDim2.new(0, 20, 1, -50)
            submitB.BackgroundColor3 = THEME.Accent
            submitB.Text = "AUTENTICAR"
            submitB.Font = Enum.Font.GothamBold
            submitB.TextSize = 11
            submitB.TextColor3 = Color3.fromRGB(12, 14, 20)
            submitB.AutoButtonColor = false
            submitB.ZIndex = 7
            submitB.Parent = rightCol
            Util.corner(submitB, 6)
            submitB.MouseEnter:Connect(function() Util.tween(submitB, 0.12, { BackgroundTransparency = 0.12 }) end)
            submitB.MouseLeave:Connect(function() Util.tween(submitB, 0.12, { BackgroundTransparency = 0 }) end)

            local mode = auth:hasRegisteredAccount() and "login" or "register"
            local function setMode(m)
                mode = m
                statusLbl.Text = ""
                if mode == "login" then
                    Util.tween(tabUl, 0.2, { Position = UDim2.new(0, 0, 1, -2) }, Enum.EasingStyle.Quint)
                    tabLogin.TextColor3 = THEME.Text
                    tabReg.TextColor3 = THEME.SubText
                    keyIn.Visible = false
                    submitB.Text = "AUTENTICAR"
                    statusLbl.Position = UDim2.new(0, 20, 0, 152)
                else
                    Util.tween(tabUl, 0.2, { Position = UDim2.new(0.5, 6, 1, -2) }, Enum.EasingStyle.Quint)
                    tabLogin.TextColor3 = THEME.SubText
                    tabReg.TextColor3 = THEME.Text
                    keyIn.Visible = true
                    submitB.Text = "REGISTRAR CONTA"
                    statusLbl.Position = UDim2.new(0, 20, 0, 192)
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
                statusLbl.Text = "Validando credenciais..."
                submitB.Text = "VERIFICANDO..."
                task.spawn(function()
                    local ok, res
                    if mode == "login" then
                        ok, res = auth:login(userIn.Text, passIn.Text, Detected)
                    else
                        ok, res = auth:register(userIn.Text, passIn.Text, keyIn.Text, Detected)
                    end
                    if ok then
                        alive = false
                        passIn.Text = ""
                        keyIn.Text = ""
                        statusLbl.TextColor3 = THEME.Success
                        statusLbl.Text = "Acesso autorizado."
                        Util.tween(win, 0.2, { Size = UDim2.new(0, 480, 0, 290), BackgroundTransparency = 1 })
                        task.delay(0.2, function()
                            if win and win.Parent then win:Destroy() end
                            showLauncherStage(res)
                        end)
                    else
                        busy = false
                        submitB.Text = (mode == "login") and "AUTENTICAR" or "REGISTRAR CONTA"
                        statusLbl.TextColor3 = THEME.Danger
                        statusLbl.Text = tostring(res)
                        local orig = win.Position
                        Util.tween(win, 0.05, { Position = orig + UDim2.new(0, -6, 0, 0) })
                        task.delay(0.05, function() Util.tween(win, 0.05, { Position = orig + UDim2.new(0, 6, 0, 0) }) end)
                        task.delay(0.10, function() Util.tween(win, 0.05, { Position = orig }) end)
                    end
                end)
            end)
        end

        -- =================================================================
        -- ETAPA 2: LAUNCHER SPLIT-PANEL OBSIDIAN GLASS + INJECAO DE ELITE
        -- =================================================================
        showLauncherStage = function(account)
            account = account or { username = "Usuario", tier = "Standard", isOwner = false, isPremium = false }
            local alive = true
            local selectedScriptTab = Detected.isPiano and "Piano" or Detected.tabName
            local openPianoOnInject = Detected.isPiano

            local win = Instance.new("Frame")
            win.Size = UDim2.new(0, 540, 0, 320)
            win.Position = UDim2.new(0.5, -290, 0.5, -175)
            win.BackgroundColor3 = THEME.Bg
            win.BackgroundTransparency = 0.22
            win.ClipsDescendants = true
            win.Active = true
            win.Parent = screenGui
            Util.corner(win, 8)
            Util.stroke(win, THEME.Accent, 1, 0.35)
            makeDraggable(win, win)
            Util.tween(win, 0.24, { Size = UDim2.new(0, 580, 0, 350) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

            local m2 = Instance.new("TextButton")
            m2.Size = UDim2.new(0, 1, 0, 1)
            m2.BackgroundTransparency = 1
            m2.Text = ""
            m2.Modal = true
            m2.Parent = win

            buildGlassBackdrop(win, THEME, function() return currentWallpaper end, function() return 0.54 end)
            attachEffect(win, function() return snowEnabled end, function() return alive and win.Parent ~= nil end, function() return THEME.DefaultEffect or "Neve" end)

            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 2)
            topLine.BackgroundColor3 = THEME.Accent
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 12
            topLine.Parent = win
            local tlG = Instance.new("UIGradient")
            tlG.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) })
            tlG.Parent = topLine

            -- Coluna Esquerda: Perfil & Telemetria
            local leftCol = Instance.new("Frame")
            leftCol.Size = UDim2.new(0, 178, 1, 0)
            leftCol.BackgroundColor3 = THEME.Sidebar
            leftCol.BackgroundTransparency = 0.38
            leftCol.BorderSizePixel = 0
            leftCol.ZIndex = 6
            leftCol.Parent = win

            local lDiv = Instance.new("Frame")
            lDiv.Size = UDim2.new(0, 1, 1, 0)
            lDiv.Position = UDim2.new(1, -1, 0, 0)
            lDiv.BackgroundColor3 = THEME.Border
            lDiv.BackgroundTransparency = 0.55
            lDiv.BorderSizePixel = 0
            lDiv.ZIndex = 7
            lDiv.Parent = leftCol

            makeLogoBadge(leftCol, 22, UDim2.new(0, 12, 0, 12))
            local lBrand = Instance.new("TextLabel")
            lBrand.Size = UDim2.new(1, -46, 0, 22)
            lBrand.Position = UDim2.new(0, 40, 0, 12)
            lBrand.BackgroundTransparency = 1
            lBrand.Text = "VELYCH v" .. HubVersion
            lBrand.Font = Enum.Font.GothamBlack
            lBrand.TextSize = 11
            lBrand.TextColor3 = THEME.Text
            lBrand.TextXAlignment = Enum.TextXAlignment.Left
            lBrand.ZIndex = 8
            lBrand.Parent = leftCol

            local lp = Util.Services.Players.LocalPlayer
            local av = Instance.new("ImageLabel")
            av.Size = UDim2.new(0, 50, 0, 50)
            av.Position = UDim2.new(0.5, -25, 0, 56)
            av.BackgroundColor3 = THEME.Input
            av.ZIndex = 8
            av.Parent = leftCol
            Util.corner(av, 25)
            Util.stroke(av, THEME.Accent, 1.5, 0.2)
            task.spawn(function()
                pcall(function() av.Image = Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
            end)

            local uName = Instance.new("TextLabel")
            uName.Size = UDim2.new(1, -20, 0, 16)
            uName.Position = UDim2.new(0, 10, 0, 114)
            uName.BackgroundTransparency = 1
            uName.Text = tostring(account.username)
            uName.Font = Enum.Font.GothamBold
            uName.TextSize = 12
            uName.TextColor3 = THEME.Text
            uName.TextTruncate = Enum.TextTruncate.AtEnd
            uName.ZIndex = 8
            uName.Parent = leftCol

            local uTier = Instance.new("TextLabel")
            uTier.Size = UDim2.new(1, -20, 0, 14)
            uTier.Position = UDim2.new(0, 10, 0, 131)
            uTier.BackgroundTransparency = 1
            uTier.Text = string.upper(tostring(account.tier))
            uTier.Font = Enum.Font.GothamBold
            uTier.TextSize = 9
            uTier.TextColor3 = THEME.Accent
            uTier.ZIndex = 8
            uTier.Parent = leftCol

            local function mkMetaRow(label, value, y)
                local f = Instance.new("Frame")
                f.Size = UDim2.new(1, -24, 0, 26)
                f.Position = UDim2.new(0, 12, 0, y)
                f.BackgroundColor3 = THEME.Card
                f.BackgroundTransparency = 0.52
                f.ZIndex = 7
                f.Parent = leftCol
                Util.corner(f, 5)
                Util.stroke(f, THEME.Border, 1, 0.6)
                local t1 = Instance.new("TextLabel")
                t1.Size = UDim2.new(1, -12, 0, 10)
                t1.Position = UDim2.new(0, 6, 0, 2)
                t1.BackgroundTransparency = 1
                t1.Text = label
                t1.Font = Enum.Font.GothamBold
                t1.TextSize = 7
                t1.TextColor3 = THEME.SubText
                t1.TextXAlignment = Enum.TextXAlignment.Left
                t1.ZIndex = 8
                t1.Parent = f
                local t2 = Instance.new("TextLabel")
                t2.Size = UDim2.new(1, -12, 0, 12)
                t2.Position = UDim2.new(0, 6, 0, 12)
                t2.BackgroundTransparency = 1
                t2.Text = value
                t2.Font = Enum.Font.GothamSemibold
                t2.TextSize = 9
                t2.TextColor3 = THEME.Text
                t2.TextXAlignment = Enum.TextXAlignment.Left
                t2.TextTruncate = Enum.TextTruncate.AtEnd
                t2.ZIndex = 8
                t2.Parent = f
            end
            mkMetaRow("LICENCA", Util.formatRemaining(account.expiresAt), 162)
            mkMetaRow("EXECUTOR", Util.getExecutorName(), 194)
            mkMetaRow("AMBIENTE", Detected.gameName, 226)

            -- Coluna Direita: Selecao de Modulo & Dock de Injecao
            local rightCol = Instance.new("Frame")
            rightCol.Size = UDim2.new(1, -178, 1, 0)
            rightCol.Position = UDim2.new(0, 178, 0, 0)
            rightCol.BackgroundTransparency = 1
            rightCol.ZIndex = 6
            rightCol.Parent = win

            local rHdr = Instance.new("TextLabel")
            rHdr.Size = UDim2.new(1, -48, 0, 16)
            rHdr.Position = UDim2.new(0, 14, 0, 14)
            rHdr.BackgroundTransparency = 1
            rHdr.Text = "SELECIONAR MODULO DE INICIALIZACAO"
            rHdr.Font = Enum.Font.GothamBold
            rHdr.TextSize = 9
            rHdr.TextColor3 = THEME.SubText
            rHdr.TextXAlignment = Enum.TextXAlignment.Left
            rHdr.ZIndex = 8
            rHdr.Parent = rightCol

            local closeL = Instance.new("TextButton")
            closeL.Size = UDim2.new(0, 24, 0, 24)
            closeL.Position = UDim2.new(1, -30, 0, 8)
            closeL.BackgroundTransparency = 1
            closeL.Text = "×"
            closeL.Font = Enum.Font.Gotham
            closeL.TextSize = 15
            closeL.TextColor3 = THEME.SubText
            closeL.ZIndex = 9
            closeL.Parent = rightCol
            closeL.MouseButton1Click:Connect(function() alive = false screenGui:Destroy() end)

            local bodyScroll = Instance.new("ScrollingFrame")
            bodyScroll.Size = UDim2.new(1, -28, 1, -104)
            bodyScroll.Position = UDim2.new(0, 14, 0, 36)
            bodyScroll.BackgroundTransparency = 1
            bodyScroll.BorderSizePixel = 0
            bodyScroll.ScrollBarThickness = 2
            bodyScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
            bodyScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            bodyScroll.ZIndex = 6
            bodyScroll.Parent = rightCol
            local bLay = Instance.new("UIListLayout")
            bLay.Padding = UDim.new(0, 5)
            bLay.Parent = bodyScroll

            local lCards = {}
            local function selectCard(idx)
                for i, item in ipairs(lCards) do
                    local isAct = (i == idx)
                    Util.tween(item.st, 0.14, { Color = isAct and THEME.Accent or THEME.Border, Transparency = isAct and 0.15 or 0.6 })
                    Util.tween(item.c, 0.14, { BackgroundTransparency = isAct and 0.32 or 0.56 })
                    item.bl.BackgroundColor3 = isAct and THEME.Accent or THEME.Input
                    item.bl.TextColor3 = isAct and Color3.fromRGB(12, 14, 20) or THEME.SubText
                end
            end

            local function addLCard(title, sub, bdg, isDef, cb)
                local idx = #lCards + 1
                local c = Instance.new("TextButton")
                c.Size = UDim2.new(1, 0, 0, 42)
                c.BackgroundColor3 = THEME.Card
                c.BackgroundTransparency = isDef and 0.32 or 0.56
                c.Text = ""
                c.AutoButtonColor = false
                c.ZIndex = 7
                c.Parent = bodyScroll
                Util.corner(c, 6)
                local st = Util.stroke(c, isDef and THEME.Accent or THEME.Border, 1, isDef and 0.15 or 0.6)

                local tl = Instance.new("TextLabel")
                tl.Size = UDim2.new(1, -88, 0, 15)
                tl.Position = UDim2.new(0, 11, 0, 6)
                tl.BackgroundTransparency = 1
                tl.Text = title
                tl.Font = Enum.Font.GothamBold
                tl.TextSize = 10
                tl.TextColor3 = THEME.Text
                tl.TextXAlignment = Enum.TextXAlignment.Left
                tl.TextTruncate = Enum.TextTruncate.AtEnd
                tl.ZIndex = 8
                tl.Parent = c

                local sl = Instance.new("TextLabel")
                sl.Size = UDim2.new(1, -88, 0, 12)
                sl.Position = UDim2.new(0, 11, 0, 23)
                sl.BackgroundTransparency = 1
                sl.Text = sub
                sl.Font = Enum.Font.Gotham
                sl.TextSize = 9
                sl.TextColor3 = THEME.SubText
                sl.TextXAlignment = Enum.TextXAlignment.Left
                sl.TextTruncate = Enum.TextTruncate.AtEnd
                sl.ZIndex = 8
                sl.Parent = c

                local bl = Instance.new("TextLabel")
                bl.Size = UDim2.new(0, 66, 0, 20)
                bl.Position = UDim2.new(1, -74, 0.5, -10)
                bl.BackgroundColor3 = isDef and THEME.Accent or THEME.Input
                bl.Text = bdg
                bl.Font = Enum.Font.GothamBold
                bl.TextSize = 8
                bl.TextColor3 = isDef and Color3.fromRGB(12, 14, 20) or THEME.SubText
                bl.ZIndex = 8
                bl.Parent = c
                Util.corner(bl, 4)

                lCards[idx] = { c = c, st = st, bl = bl }
                c.MouseButton1Click:Connect(function()
                    selectCard(idx)
                    if cb then cb() end
                end)
            end

            addLCard("Modulo Dedicado: " .. Detected.tabName, "Carregamento otimizado para " .. Detected.gameName, "PADRAO", true, function()
                selectedScriptTab = Detected.tabName
                openPianoOnInject = Detected.isPiano
            end)
            addLCard("Suite Visuais & Radar", "ESP 2D/3D, Esqueleto R15/R6, Radar de Itens e Cosmeticos", "VISUAL", false, function()
                selectedScriptTab = "Visuais"
            end)
            addLCard("Piano Studio 61-Key & Musica", "Auto-Piano, Gravador, Catalogo Roblox e Audius MP3", "AUDIO", false, function()
                selectedScriptTab = "Piano"
                openPianoOnInject = true
            end)
            if type(RemoteConfig.changelog) == "table" and RemoteConfig.changelog[1] then
                addLCard("Nota da Versao", tostring(RemoteConfig.changelog[1]), "v" .. HubVersion, false)
            end

            -- Dock Inferior de Injecao
            local foot = Instance.new("Frame")
            foot.Size = UDim2.new(1, -28, 0, 48)
            foot.Position = UDim2.new(0, 14, 1, -58)
            foot.BackgroundColor3 = THEME.Sidebar
            foot.BackgroundTransparency = 0.35
            foot.ZIndex = 6
            foot.Parent = rightCol
            Util.corner(foot, 6)
            Util.stroke(foot, THEME.Border, 1, 0.5)

            local pctLbl = Instance.new("TextLabel")
            pctLbl.Size = UDim2.new(1, -138, 0, 15)
            pctLbl.Position = UDim2.new(0, 10, 0, 7)
            pctLbl.BackgroundTransparency = 1
            pctLbl.Text = "Inicializando nucleo... 0%"
            pctLbl.Font = Enum.Font.GothamMedium
            pctLbl.TextSize = 9
            pctLbl.TextColor3 = THEME.Text
            pctLbl.TextXAlignment = Enum.TextXAlignment.Left
            pctLbl.ZIndex = 7
            pctLbl.Parent = foot

            local barBg = Instance.new("Frame")
            barBg.Size = UDim2.new(1, -142, 0, 3)
            barBg.Position = UDim2.new(0, 10, 0, 30)
            barBg.BackgroundColor3 = THEME.Input
            barBg.BorderSizePixel = 0
            barBg.ZIndex = 7
            barBg.Parent = foot
            Util.corner(barBg, 2)

            local barFill = Instance.new("Frame")
            barFill.Size = UDim2.new(0, 0, 1, 0)
            barFill.BackgroundColor3 = THEME.Accent
            barFill.BorderSizePixel = 0
            barFill.ZIndex = 8
            barFill.Parent = barBg
            Util.corner(barFill, 2)

            local injectBtn = Instance.new("TextButton")
            injectBtn.Size = UDim2.new(0, 118, 0, 32)
            injectBtn.Position = UDim2.new(1, -126, 0.5, -16)
            injectBtn.BackgroundColor3 = THEME.Input
            injectBtn.Text = "AGUARDE"
            injectBtn.Font = Enum.Font.GothamBold
            injectBtn.TextSize = 10
            injectBtn.TextColor3 = THEME.SubText
            injectBtn.AutoButtonColor = false
            injectBtn.ZIndex = 8
            injectBtn.Parent = foot
            Util.corner(injectBtn, 5)

            local ready = false
            task.spawn(function()
                local stages = {
                    { p = 25, t = "Verificando assinatura TLS..." },
                    { p = 55, t = "Montando interface Obsidian..." },
                    { p = 80, t = "Sincronizando modulos..." },
                    { p = 95, t = "Pronto para injecao (95%)" }
                }
                for _, stg in ipairs(stages) do
                    if not alive then return end
                    pctLbl.Text = stg.t
                    Util.tween(barFill, 0.16, { Size = UDim2.new(stg.p / 100, 0, 1, 0) })
                    task.wait(0.18)
                end
                ready = true
                Util.tween(injectBtn, 0.18, { BackgroundColor3 = THEME.Accent, TextColor3 = Color3.fromRGB(12, 14, 20) })
                injectBtn.Text = "INJETAR"
            end)

            local clicked = false
            injectBtn.MouseButton1Click:Connect(function()
                if not ready or clicked then return end
                clicked = true
                injectBtn.Text = "INJETANDO..."
                pctLbl.Text = "Concluindo injecao (100%)"
                Util.tween(barFill, 0.24, { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = THEME.Success })
                task.delay(0.28, function()
                    alive = false
                    Util.tween(win, 0.18, { Size = UDim2.new(0, 540, 0, 320), BackgroundTransparency = 1 })
                    task.delay(0.18, function()
                        if win and win.Parent then win:Destroy() end
                        launchMainMenu(account, selectedScriptTab, openPianoOnInject)
                    end)
                end)
            end)
        end

        -- =================================================================
        -- ETAPA 3: MENU IN-GAME v4.0 ULTRA-ANIMADO + SIDEBAR ENXUTA + SUB-ABAS
        -- =================================================================
        launchMainMenu = function(account, initialTab, forcePiano)
            local engine = PianoMod.PianoEngine.new()
            local pianoRec = PianoRecMod and PianoRecMod.new() or nil
            local visuals = VisualsMod and VisualsMod.new() or nil
            local playlists = PlaylistMgr.new()
            local universal = UniversalMod.new()
            local macro = MacroMod and MacroMod.new() or nil
            universal:setNotify(notify)

            local profiles = ProfileMgrMod.new()
            local gameProf = profiles:getGameProfile(game.PlaceId)
            universal.walkSpeed = gameProf.walkSpeed or 16
            universal.jumpPower = gameProf.jumpPower or 50
            universal.flySpeed = gameProf.flySpeed or 60
            universal.autoClickCps = gameProf.autoClickCps or 18
            universal.autoReinject = (profiles.data.autoReinject ~= false)
            local bgEffect = profiles.data.bgEffect or THEME.DefaultEffect or "Neve"

            if stats then
                stats:recordLogin(function(ach) notify("Conquista!", ach.name .. " • " .. ach.desc, "ok") end)
            end

            local gameCleanup = {}
            local hubAlive = true
            local pianoVisible = forcePiano or Detected.isPiano
            local previewFreeMode = false

            local watermark = WatermarkMod.create(screenGui, THEME, account, universal, function() return hubAlive end, function() return profiles.data.streamerMode == true end)
            watermark.setVisible(profiles.data.watermark ~= false)
            local miniPlayer = MiniPlayerMod and MiniPlayerMod.create(screenGui, THEME, music) or nil
            if miniPlayer then miniPlayer.setVisible(profiles.data.miniPlayer ~= false) end
            local radar2d = Radar2DMod and Radar2DMod.create(screenGui, THEME, visuals, function() return hubAlive end) or nil
            local velychAI = nil -- inicializado logo abaixo apos themeHooks e acoes
            local fullCleanup = function() end
            local autopilot = AutopilotMod and AutopilotMod.new(function(st)
                if velychAI and velychAI.setAutopilotStatus then velychAI.setAutopilotStatus(st) end
            end) or nil
            local activeList = ActiveListMod and ActiveListMod.create(screenGui, THEME, function()
                local out = {}
                if visuals and visuals.cfg.enabled then table.insert(out, "ESP Master") end
                if visuals and visuals.cfg.chinaHat then table.insert(out, "China Hat 3D") end
                if visuals and visuals.cfg.itemRadar then table.insert(out, "Radar Itens") end
                if visuals and visuals.cfg.freecam then table.insert(out, "Freecam") end
                if visuals and visuals.cfg.xray then table.insert(out, "Raio-X") end
                if universal.autoSprint then table.insert(out, "Sem Cansar") end
                if universal.autoClick then table.insert(out, "AutoClick " .. tostring(universal.autoClickCps)) end
                if universal.lockSpeed then table.insert(out, "Speed " .. tostring(universal.walkSpeed)) end
                if universal.fly then table.insert(out, "Fly") end
                if universal.noclip then table.insert(out, "Noclip") end
                if universal.infJump then table.insert(out, "InfJump") end
                if universal.clickTp then table.insert(out, "Click-TP") end
                if universal.airWalk then table.insert(out, "AirWalk") end
                if universal.instantInteract then table.insert(out, "Instant E") end
                if autopilot and autopilot.status then table.insert(out, "IA: " .. tostring(autopilot.status):sub(1, 18)) end
                return out
            end, function() return hubAlive end) or nil
            if activeList then activeList.setVisible(profiles.data.activeHud ~= false) end

            -- Botao Flutuante Compacto com a Logo do TempoHub (abre/fecha menu em 1 clique)
            local floatBtn = Instance.new("TextButton")
            floatBtn.Name = "TempoHub_FloatToggle"
            floatBtn.Size = UDim2.new(0, 38, 0, 38)
            floatBtn.Position = UDim2.new(0, 14, 0.5, -19)
            floatBtn.BackgroundColor3 = THEME.Bg
            floatBtn.BackgroundTransparency = 0.24
            floatBtn.Text = ""
            floatBtn.AutoButtonColor = false
            floatBtn.ZIndex = 60
            floatBtn.Parent = screenGui
            Util.corner(floatBtn, 19)
            local floatStroke = Util.stroke(floatBtn, THEME.Accent, 1.2, 0.25)
            local floatLogo = makeLogoBadge(floatBtn, 30, UDim2.new(0.5, -15, 0.5, -15))
            Util.corner(floatLogo, 15)

            local function hasPremium()
                if previewFreeMode then return false end
                return (account.isOwner == true) or (account.isPremium == true)
            end
            local function playSfx(k) Util.playSfx(k, profiles.data.uiSfx ~= false) end

            local NORMAL_SIZE = UDim2.new(0, 700, 0, 448)
            local COMPACT_SIZE = UDim2.new(0, 580, 0, 370)
            local EXPANDED_SIZE = UDim2.new(0, 840, 0, 530)
            local isExpanded, isCompact, isMinimized = false, false, false
            local function currentOpenSize()
                if isExpanded then return EXPANDED_SIZE end
                if isCompact then return COMPACT_SIZE end
                return NORMAL_SIZE
            end

            local main = Instance.new("Frame")
            main.Size = UDim2.new(0, 640, 0, 405)
            main.Position = UDim2.new(0.5, -350, 0.5, -224)
            main.BackgroundColor3 = THEME.Bg
            main.BackgroundTransparency = 0.24
            main.ClipsDescendants = true
            main.Active = true
            main.Parent = screenGui
            Util.corner(main, 8)
            local mainStroke = Util.stroke(main, THEME.Accent, 1, 0.35)
            local mainScale = Instance.new("UIScale")
            mainScale.Scale = tonumber(profiles.data.uiScale) or 1.0
            mainScale.Parent = main

            -- Faixa luminosa de acabamento no topo da janela
            local topGlow = Instance.new("Frame")
            topGlow.Size = UDim2.new(1, 0, 0, 2)
            topGlow.BackgroundColor3 = THEME.Accent
            topGlow.BorderSizePixel = 0
            topGlow.ZIndex = 14
            topGlow.Parent = main
            local tgGrad = Instance.new("UIGradient")
            tgGrad.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.25, 0),
                NumberSequenceKeypoint.new(0.75, 0),
                NumberSequenceKeypoint.new(1, 1)
            })
            tgGrad.Parent = topGlow

            Util.tween(main, 0.3, { Size = NORMAL_SIZE }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

            -- Destravar Mouse automatico para jogos em 1a Pessoa (Modal = true + MouseBehavior)
            local unlockMouse = true
            local modalUnlocker = Instance.new("TextButton")
            modalUnlocker.Name = "TempoHub_MouseUnlocker"
            modalUnlocker.Size = UDim2.new(0, 1, 0, 1)
            modalUnlocker.BackgroundTransparency = 1
            modalUnlocker.Text = ""
            modalUnlocker.Modal = true
            modalUnlocker.Visible = true
            modalUnlocker.ZIndex = 0
            modalUnlocker.Parent = main

            local mouseConn = Util.Services.RunService.RenderStepped:Connect(function()
                if not hubAlive then return end
                local shouldUnlock = unlockMouse and main.Visible and (not isMinimized)
                modalUnlocker.Visible = shouldUnlock
                if shouldUnlock then
                    pcall(function()
                        Util.Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                        Util.Services.UserInputService.MouseIconEnabled = true
                    end)
                end
            end)

            local _, refreshWallpaper = buildGlassBackdrop(main, THEME, function() return currentWallpaper end, function() return glassDim end)
            attachEffect(main, function() return (bgEffect ~= "Nenhum") and not isMinimized end, function() return hubAlive end, function() return bgEffect end)

            -- Topbar Compacta Translucida
            local topbar = Instance.new("Frame")
            topbar.Size = UDim2.new(1, 0, 0, 38)
            topbar.BackgroundColor3 = THEME.Sidebar
            topbar.BackgroundTransparency = 0.38
            topbar.BorderSizePixel = 0
            topbar.ZIndex = 6
            topbar.Parent = main
            makeDraggable(topbar, main)

            local topDiv = Instance.new("Frame")
            topDiv.Size = UDim2.new(1, 0, 0, 1)
            topDiv.Position = UDim2.new(0, 0, 1, -1)
            topDiv.BackgroundColor3 = THEME.Border
            topDiv.BackgroundTransparency = 0.55
            topDiv.BorderSizePixel = 0
            topDiv.ZIndex = 7
            topDiv.Parent = topbar

            local _, logoStroke = makeLogoBadge(topbar, 22, UDim2.new(0, 10, 0.5, -11))

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -300, 1, 0)
            titleLbl.Position = UDim2.new(0, 40, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.RichText = true
            titleLbl.Text = string.format("TEMPOHUB <font color='#98A2B8'>v%s  •  %s</font>", HubVersion, Detected.gameName)
            titleLbl.Font = Enum.Font.GothamBold
            titleLbl.TextSize = 11
            titleLbl.TextColor3 = THEME.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
            titleLbl.ZIndex = 7
            titleLbl.Parent = topbar

            local quickSearch = Instance.new("TextBox")
            quickSearch.Size = UDim2.new(0, 148, 0, 22)
            quickSearch.Position = UDim2.new(1, -250, 0.5, -11)
            quickSearch.BackgroundColor3 = THEME.Input
            quickSearch.BackgroundTransparency = 0.42
            quickSearch.PlaceholderText = "Buscar funcao..."
            quickSearch.Text = ""
            quickSearch.Font = Enum.Font.Gotham
            quickSearch.TextSize = 10
            quickSearch.TextColor3 = THEME.Text
            quickSearch.PlaceholderColor3 = THEME.SubText
            quickSearch.ClearTextOnFocus = false
            quickSearch.ZIndex = 8
            quickSearch.Parent = topbar
            Util.corner(quickSearch, 5)
            Util.stroke(quickSearch, THEME.Border, 1, 0.5)
            Util.pad(quickSearch, 0, 8, 0, 8)

            local function mkWinB(txt, off, isClose)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, 26, 0, 22)
                b.Position = UDim2.new(1, off, 0.5, -11)
                b.BackgroundColor3 = isClose and THEME.Danger or THEME.Card
                b.BackgroundTransparency = 1
                b.Text = txt
                b.Font = Enum.Font.Gotham
                b.TextSize = 13
                b.TextColor3 = THEME.SubText
                b.ZIndex = 8
                b.Parent = topbar
                Util.corner(b, 5)
                b.MouseEnter:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = isClose and 0.18 or 0.5, TextColor3 = THEME.Text }) end)
                b.MouseLeave:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = 1, TextColor3 = THEME.SubText }) end)
                return b
            end
            local btnMin = mkWinB("—", -90, false)
            local btnMax = mkWinB("□", -61, false)
            local btnClose = mkWinB("×", -32, true)

            -- Body
            local body = Instance.new("Frame")
            body.Size = UDim2.new(1, 0, 1, -38)
            body.Position = UDim2.new(0, 0, 0, 38)
            body.BackgroundTransparency = 1
            body.ZIndex = 5
            body.Parent = main

            -- Sidebar Compacta Translucida
            local sideWrap = Instance.new("Frame")
            sideWrap.Size = UDim2.new(0, 154, 1, 0)
            sideWrap.BackgroundColor3 = THEME.Sidebar
            sideWrap.BackgroundTransparency = 0.48
            sideWrap.BorderSizePixel = 0
            sideWrap.ZIndex = 6
            sideWrap.Parent = body

            local sideDiv = Instance.new("Frame")
            sideDiv.Size = UDim2.new(0, 1, 1, 0)
            sideDiv.Position = UDim2.new(1, -1, 0, 0)
            sideDiv.BackgroundColor3 = THEME.Border
            sideDiv.BackgroundTransparency = 0.55
            sideDiv.BorderSizePixel = 0
            sideDiv.ZIndex = 7
            sideDiv.Parent = sideWrap

            local sideScroll = Instance.new("ScrollingFrame")
            sideScroll.Size = UDim2.new(1, 0, 1, -54)
            sideScroll.BackgroundTransparency = 1
            sideScroll.BorderSizePixel = 0
            sideScroll.ScrollBarThickness = 1
            sideScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
            sideScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
            sideScroll.ZIndex = 7
            sideScroll.Parent = sideWrap
            Util.pad(sideScroll, 8, 8, 8, 8)

            local sideList = Instance.new("Frame")
            sideList.Size = UDim2.new(1, 0, 0, 0)
            sideList.AutomaticSize = Enum.AutomaticSize.Y
            sideList.BackgroundTransparency = 1
            sideList.ZIndex = 7
            sideList.Parent = sideScroll
            local sLay = Instance.new("UIListLayout")
            sLay.Padding = UDim.new(0, 2)
            sLay.SortOrder = Enum.SortOrder.LayoutOrder
            sLay.Parent = sideList

            local activePill = Instance.new("Frame")
            activePill.Size = UDim2.new(0, 2, 0, 16)
            activePill.Position = UDim2.new(0, 2, 0, 10)
            activePill.BackgroundColor3 = THEME.Accent
            activePill.BorderSizePixel = 0
            activePill.ZIndex = 10
            activePill.Parent = sideScroll
            Util.corner(activePill, 1)

            -- Mini Perfil no rodape da Sidebar
            do
                local lp = Util.Services.Players.LocalPlayer
                local mini = Instance.new("Frame")
                mini.Size = UDim2.new(1, -16, 0, 46)
                mini.Position = UDim2.new(0, 8, 1, -54)
                mini.BackgroundColor3 = THEME.Card
                mini.BackgroundTransparency = 0.25
                mini.ZIndex = 7
                mini.Parent = sideWrap
                Util.corner(mini, 8)
                Util.stroke(mini, THEME.Border, 1, 0.25)

                local av = Instance.new("ImageLabel")
                av.Size = UDim2.new(0, 30, 0, 30)
                av.Position = UDim2.new(0, 8, 0.5, -15)
                av.BackgroundColor3 = THEME.Input
                av.ZIndex = 8
                av.Parent = mini
                Util.corner(av, 15)
                Util.stroke(av, THEME.Accent, 1.2)
                task.spawn(function()
                    pcall(function() av.Image = Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
                end)

                local un = Instance.new("TextLabel")
                un.Size = UDim2.new(1, -46, 0, 15)
                un.Position = UDim2.new(0, 44, 0, 7)
                un.BackgroundTransparency = 1
                un.Text = (profiles.data.streamerMode == true) and "STREAMER" or account.username
                un.Font = Enum.Font.GothamBold
                un.TextSize = 11
                un.TextColor3 = THEME.Text
                un.TextXAlignment = Enum.TextXAlignment.Left
                un.TextTruncate = Enum.TextTruncate.AtEnd
                un.ZIndex = 8
                un.Parent = mini

                local tr = Instance.new("TextLabel")
                tr.Size = UDim2.new(1, -46, 0, 13)
                tr.Position = UDim2.new(0, 44, 0, 23)
                tr.BackgroundTransparency = 1
                tr.Text = account.tier
                tr.Font = Enum.Font.GothamMedium
                tr.TextSize = 10
                tr.TextColor3 = THEME.Accent
                tr.TextXAlignment = Enum.TextXAlignment.Left
                tr.TextTruncate = Enum.TextTruncate.AtEnd
                tr.ZIndex = 8
                tr.Parent = mini
            end

            -- Area de Conteudo Principal (camada fosca suave para leitura nitida sobre qualquer wallpaper)
            local contentArea = Instance.new("Frame")
            contentArea.Size = UDim2.new(1, -154, 1, 0)
            contentArea.Position = UDim2.new(0, 154, 0, 0)
            contentArea.BackgroundColor3 = THEME.Bg
            contentArea.BackgroundTransparency = 0.45
            contentArea.BorderSizePixel = 0
            contentArea.ClipsDescendants = true
            contentArea.ZIndex = 6
            contentArea.Parent = body

            local themeHooks = {}
            local function hookTheme(fn) table.insert(themeHooks, fn) end
            hookTheme(function()
                main.BackgroundColor3 = THEME.Bg
                mainStroke.Color = THEME.Accent
                logoStroke.Color = THEME.Accent
                topbar.BackgroundColor3 = THEME.Sidebar
                sideWrap.BackgroundColor3 = THEME.Sidebar
                activePill.BackgroundColor3 = THEME.Accent
                if watermark then watermark.refreshTheme(THEME) end
                if miniPlayer then miniPlayer.refreshTheme(THEME) end
                if toastMgr then toastMgr.refreshTheme(THEME) end
                if radar2d then radar2d.refreshTheme(THEME) end
                if activeList then activeList.refreshTheme(THEME) end
                if velychAI then velychAI.refreshTheme(THEME) end
                if topGlow then topGlow.BackgroundColor3 = THEME.Accent end
                if floatBtn then floatBtn.BackgroundColor3 = THEME.Bg floatStroke.Color = THEME.Accent end
                refreshWallpaper()
            end)

            local UI = ComponentsMod.create(THEME, hookTheme, hasPremium, notify, playSfx)

            -- Gerenciador de Paginas com Slide-In Suave
            local pages, navButtons = {}, {}
            local currentTab = nil
            local pianoNavBtn = nil

            local function createPage(name, heading, subtitle)
                local sc = Instance.new("ScrollingFrame")
                sc.Size = UDim2.new(1, 0, 1, 0)
                sc.BackgroundTransparency = 1
                sc.BorderSizePixel = 0
                sc.ScrollBarThickness = 3
                sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
                sc.CanvasSize = UDim2.new(0, 0, 0, 0)
                sc.Visible = false
                sc.ZIndex = 7
                sc.Parent = contentArea
                Util.pad(sc, 14, 16, 16, 16)

                local lay = Instance.new("UIListLayout")
                lay.Padding = UDim.new(0, 6)
                lay.SortOrder = Enum.SortOrder.LayoutOrder
                lay.Parent = sc

                local hWrap = Instance.new("Frame")
                hWrap.Size = UDim2.new(1, 0, 0, 34)
                hWrap.BackgroundTransparency = 1
                hWrap.LayoutOrder = 0
                hWrap.ZIndex = 7
                hWrap.Parent = sc

                local hLbl = Instance.new("TextLabel")
                hLbl.Size = UDim2.new(1, 0, 0, 20)
                hLbl.BackgroundTransparency = 1
                hLbl.Text = heading
                hLbl.Font = Enum.Font.GothamBold
                hLbl.TextSize = 15
                hLbl.TextColor3 = THEME.Text
                hLbl.TextXAlignment = Enum.TextXAlignment.Left
                hLbl.ZIndex = 8
                hLbl.Parent = hWrap

                local sLbl = Instance.new("TextLabel")
                sLbl.Size = UDim2.new(1, 0, 0, 14)
                sLbl.Position = UDim2.new(0, 0, 0, 21)
                sLbl.BackgroundTransparency = 1
                sLbl.Text = subtitle or ""
                sLbl.Font = Enum.Font.Gotham
                sLbl.TextSize = 10
                sLbl.TextColor3 = THEME.SubText
                sLbl.TextXAlignment = Enum.TextXAlignment.Left
                sLbl.ZIndex = 8
                sLbl.Parent = hWrap

                pages[name] = sc
                return sc
            end

            local function switchTab(name)
                if not pages[name] then return end
                currentTab = name
                for n, pg in pairs(pages) do
                    local isAct = (n == name)
                    pg.Visible = isAct
                    if isAct then
                        pg.Position = UDim2.new(0, 18, 0, 0)
                        Util.tween(pg, 0.24, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
                    end
                end
                for n, nav in pairs(navButtons) do
                    local isAct = (n == name)
                    Util.tween(nav.btn, 0.18, { BackgroundTransparency = isAct and 0.22 or 1 })
                    Util.tween(nav.lbl, 0.18, { TextColor3 = isAct and THEME.Text or THEME.SubText })
                    if isAct then
                        local relY = nav.btn.AbsolutePosition.Y - sideScroll.AbsolutePosition.Y + sideScroll.CanvasPosition.Y
                        Util.tween(activePill, 0.2, { Position = UDim2.new(0, 2, 0, relY + 6) }, Enum.EasingStyle.Quint)
                    end
                end
            end

            local sideOrder = 0
            local function addSideCategory(label)
                sideOrder = sideOrder + 1
                local l = Instance.new("TextLabel")
                l.Size = UDim2.new(1, 0, 0, 18)
                l.BackgroundTransparency = 1
                l.LayoutOrder = sideOrder
                l.Text = label
                l.Font = Enum.Font.GothamBold
                l.TextSize = 8
                l.TextColor3 = THEME.SubText
                l.TextXAlignment = Enum.TextXAlignment.Left
                l.ZIndex = 8
                l.Parent = sideList
                Util.pad(l, 5, 0, 0, 6)
            end

            local function addNav(name, iconAsset, dotColor)
                sideOrder = sideOrder + 1
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 28)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 1
                b.LayoutOrder = sideOrder
                b.Text = ""
                b.AutoButtonColor = false
                b.ZIndex = 8
                b.Parent = sideList
                Util.corner(b, 5)

                local ic = Instance.new("ImageLabel")
                ic.Size = UDim2.new(0, 13, 0, 13)
                ic.Position = UDim2.new(0, 9, 0.5, -6)
                ic.BackgroundTransparency = 1
                ic.Image = iconAsset
                ic.ImageColor3 = Color3.new(1, 1, 1)
                ic.ImageTransparency = 0.25
                ic.ZIndex = 8
                ic.Parent = b

                local lb = Instance.new("TextLabel")
                lb.Size = UDim2.new(1, -34, 1, 0)
                lb.Position = UDim2.new(0, 28, 0, 0)
                lb.BackgroundTransparency = 1
                lb.Text = name
                lb.Font = Enum.Font.GothamSemibold
                lb.TextSize = 10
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

                b.MouseEnter:Connect(function() if currentTab ~= name then Util.tween(b, 0.12, { BackgroundTransparency = 0.55 }) end end)
                b.MouseLeave:Connect(function() if currentTab ~= name then Util.tween(b, 0.14, { BackgroundTransparency = 1 }) end end)
                b.MouseButton1Click:Connect(function() playSfx("click") switchTab(name) end)
                navButtons[name] = { btn = b, lbl = lb }
                return b
            end

            -- Criacao das Abas Limpas + Favoritos + Piano + Admin
            local pageFav = createPage("Favoritos", "Acesso Rapido", "Ligue suas funcoes mais usadas em 1 clique")
            local pageGame = createPage(Detected.tabName, Detected.tabName, "Modulo dedicado para " .. Detected.gameName)
            local pageVisuals = createPage("Visuais", "Visuais & Radar", "ESP de alta precisao, Radar de Itens, Cosmeticos 3D e Camera")
            local pageUniversal = createPage("Universal", "Suite Universal", "Movimento, Waypoints salvos, Gravador de Macros e Servidor")
            local pageMusic = createPage("Musica", "Player de Musica", "Catalogo Roblox por categoria, Busca Online Audius MP3 e Radio Discord")
            local pagePiano = createPage("Piano", "Piano Studio 61-Key", "Auto-Piano profissional, Teclado ao vivo, Gravador e Partituras")
            local pageComm = createPage("Comunidade", "Comunidade & Portal", "Chat Privado cross-game, Enquetes ao vivo e Portal de Servidores")
            local pageProfile = createPage("Perfil", "Seu Perfil", "Nivel, XP, Conquistas, Cartao e Central de Notificacoes")
            local pageConfig = createPage("Config", "Aparencia & Config", "Wallpapers, Temas, Cores, Atalhos e Backup na Nuvem")
            local pageAdmin = account.isOwner and createPage("Admin", "Painel do Dono", "Controles administrativos exclusivos") or nil

            addSideCategory("JOGO")
            addNav("Favoritos", Util.Icons.Crown, THEME.Warn)
            addNav(Detected.tabName, Util.Icons.Gamepad, THEME.Success)
            addNav("Visuais", Util.Icons.Crown, THEME.Accent)
            addNav("Universal", Util.Icons.Shield, nil)

            addSideCategory("MIDIA & SOCIAL")
            addNav("Musica", Util.Icons.Music, nil)
            pianoNavBtn = addNav("Piano", Util.Icons.Music, THEME.Warn)
            pianoNavBtn.Visible = pianoVisible
            addNav("Comunidade", Util.Icons.Globe, THEME.Success)

            addSideCategory("CONTA")
            addNav("Perfil", Util.Icons.User, nil)
            addNav("Config", Util.Icons.Settings, nil)
            if account.isOwner then addNav("Admin", Util.Icons.Crown, THEME.Warn) end

            quickSearch:GetPropertyChangedSignal("Text"):Connect(function()
                local q = quickSearch.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
                for n, nav in pairs(navButtons) do
                    local allowed = (n ~= "Piano") or pianoVisible
                    nav.btn.Visible = allowed and (q == "" or n:lower():find(q, 1, true) ~= nil)
                end
                -- Busca Global tambem filtra cards/toggles visiveis na pagina atual!
                local pg = currentTab and pages[currentTab]
                if pg then
                    for _, desc in ipairs(pg:GetDescendants()) do
                        if desc:IsA("TextButton") and desc.Size.Y.Offset >= 32 and desc.Size.Y.Offset <= 54 then
                            if q == "" then
                                desc.Visible = true
                            else
                                local matched = false
                                for _, ch in ipairs(desc:GetChildren()) do
                                    if ch:IsA("TextLabel") and ch.Text:lower():find(q, 1, true) then
                                        matched = true
                                        break
                                    end
                                end
                                desc.Visible = matched
                            end
                        end
                    end
                end
            end)
            quickSearch.FocusLost:Connect(function(enter)
                if enter then
                    local q = quickSearch.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
                    if q ~= "" then
                        for n, nav in pairs(navButtons) do
                            if nav.btn.Visible and n:lower():find(q, 1, true) then switchTab(n) break end
                        end
                    end
                end
            end)

            -- 0. ABA FAVORITOS (ORGANIZADA EM ACORDEOES LIMPOS + SLOTS + RESET GERAL)
            do
                local favEss = UI.addAccordion(pageFav, "Atalhos Essenciais", "Funcoes mais usadas em 1 clique", true)
                if visuals then
                    UI.addToggle(favEss, "ESP Master (Box + Nome + Esqueleto)", "Ativa rapidamente o conjunto completo de ESP", false, function(v)
                        visuals.cfg.enabled = v
                        if v then visuals.cfg.box = true visuals.cfg.name = true visuals.cfg.skeleton = true end
                    end)
                    UI.addToggle(favEss, "Chapeu Chines 3D (China Hat)", "Cone luminoso RGB girando acima da cabeca", false, function(v) visuals.cfg.chinaHat = v end)
                    UI.addToggle(favEss, "Radar de Itens / Coletaveis", "Destaca moedas, frutas, baus, chaves e drops", false, function(v) visuals:setItemRadar(v) end)
                end
                UI.addToggle(favEss, "Nao Ficar Cansado (Auto-Sprint)", "Mantem sua corrida sempre fluida sem perder ritmo ou stamina local", false, function(v) universal:setAutoSprint(v) end)
                UI.addToggle(favEss, "Auto Clicker Universal", "Cliques automaticos rapidos (" .. tostring(universal.autoClickCps) .. " CPS)", false, function(v) universal:setAutoClick(v) end)
                UI.addToggle(favEss, "Fly Livre [VIP]", "Voo pela camera (WASD + Space/Ctrl)", false, function(v) universal:setFly(v) end, { premium = true })
                UI.addToggle(favEss, "Destravar Mouse (1a Pessoa)", "Forca o ponteiro a aparecer para mexer no menu em jogos FPS", true, function(v)
                    unlockMouse = v
                    modalUnlocker.Visible = v and main.Visible and (not isMinimized)
                end)
                UI.addToggle(favEss, "Auto-Reinject ao Trocar de Servidor", "Reabre o TempoHub sozinho no Portal / Server Hop", profiles.data.autoReinject ~= false, function(v)
                    profiles.data.autoReinject = v universal.autoReinject = v profiles:save()
                end)
                UI.addActionCard(favEss, "FPS Boost Instantaneo", "Reduz lag e particulas pesadas em 1 clique", "Otimizar >", function() universal:applyFpsBoost() end)
                UI.addActionCard(favEss, "Desligar Tudo (Reset Geral)", "Desativa ESP, Fly, AutoClick, Auto-Sprint, Radar e Autopilot de uma vez", "Resetar", function()
                    if visuals then visuals.cfg.enabled = false visuals.cfg.chinaHat = false visuals:setItemRadar(false) visuals:setFreecam(false) visuals:setXRay(false) end
                    universal:setAutoClick(false) universal:setFly(false) universal:setAutoSprint(false) universal.noclip = false universal.lockSpeed = false universal.lockJump = false
                    if autopilot then autopilot:stop() end
                    notify("TempoHub", "Todas as funcoes foram desligadas!", "warn")
                end)

                local favPre = UI.addAccordion(pageFav, "Presets Rapidos", "Combos prontos para Farm, Video ou Caca a Itens", true)
                UI.addActionCard(favPre, "Preset: Modo Farm", "Ativa Auto Clicker + Anti-AFK + Ultra-FPS de uma vez", "Ativar >", function()
                    universal.antiAfk = true
                    universal:setAutoClick(true)
                    universal:applyUltraFps()
                    notify("Preset Farm", "Auto Click + Anti-AFK + Ultra-FPS ativos!", "ok")
                end)
                UI.addActionCard(favPre, "Preset: Modo Video / Live", "Ativa Modo Streamer + oculta HUDs para gravacao limpa", "Ativar >", function()
                    profiles.data.streamerMode = true
                    profiles.data.watermark = false
                    profiles.data.activeHud = false
                    profiles:save()
                    if watermark then watermark.setVisible(false) end
                    if activeList then activeList.setVisible(false) end
                    notify("Preset Video", "Modo Streamer ativo e HUDs ocultos!", "ok")
                end)
                UI.addActionCard(favPre, "Preset: Modo Cacador de Itens", "Ativa Radar de Itens + Auto-Coletar + Interacao Instantanea + Radar 2D", "Ativar >", function()
                    if visuals then
                        visuals.cfg.itemAutoCollect = true
                        visuals.cfg.itemRareAlert = true
                        visuals:setItemRadar(true)
                    end
                    universal:setInstantInteract(true)
                    if radar2d then radar2d.setVisible(true) end
                    notify("Preset Cacador", "Radar 2D + Coletor de Itens + E Instantaneo ativos!", "ok")
                end)

                local favSlots = UI.addAccordion(pageFav, "Slots de Perfil (1 / 2 / 3)", "Salve e carregue seus combos favoritos", false)
                local function snapshotState()
                    return {
                        walkSpeed = universal.walkSpeed, lockSpeed = universal.lockSpeed,
                        jumpPower = universal.jumpPower, lockJump = universal.lockJump,
                        autoSprint = universal.autoSprint == true, autoClick = universal.autoClick == true,
                        esp = visuals and visuals.cfg.enabled == true or false,
                        chinaHat = visuals and visuals.cfg.chinaHat == true or false,
                        itemRadar = visuals and visuals.cfg.itemRadar == true or false
                    }
                end
                local function applySlot(st)
                    if type(st) ~= "table" then return end
                    universal.walkSpeed = tonumber(st.walkSpeed) or 16
                    universal.lockSpeed = (st.lockSpeed == true)
                    universal.jumpPower = tonumber(st.jumpPower) or 50
                    universal.lockJump = (st.lockJump == true)
                    universal:setAutoSprint(st.autoSprint == true)
                    universal:setAutoClick(st.autoClick == true)
                    if visuals then
                        visuals.cfg.enabled = (st.esp == true)
                        visuals.cfg.chinaHat = (st.chinaHat == true)
                        visuals:setItemRadar(st.itemRadar == true)
                    end
                end
                for idx = 1, 3 do
                    local key = "slot" .. tostring(idx)
                    UI.addActionCard(favSlots, "Salvar no Slot " .. tostring(idx), "Guarda o estado atual das suas funcoes no Slot " .. tostring(idx), "Salvar", function()
                        if type(profiles.data.slots) ~= "table" then profiles.data.slots = {} end
                        profiles.data.slots[key] = snapshotState()
                        profiles:save()
                        notify("Perfis", "Slot " .. tostring(idx) .. " salvo!", "ok")
                    end)
                    UI.addActionCard(favSlots, "Carregar Slot " .. tostring(idx), "Aplica instantaneamente o combo salvo no Slot " .. tostring(idx), "Usar >", function()
                        local st = profiles.data.slots and profiles.data.slots[key]
                        if not st then notify("Perfis", "Slot " .. tostring(idx) .. " esta vazio.", "warn") return end
                        applySlot(st)
                        notify("Perfis", "Slot " .. tostring(idx) .. " carregado!", "ok")
                    end)
                end
            end

            -- 1. ABA JOGO DETECTADO
            do
                if Detected.modulePath then
                    local okMod, modFn = pcall(ImportFn, Detected.modulePath)
                    if okMod and type(modFn) == "function" then
                        modFn({ Util = Util, UI = UI, Page = pageGame, Notify = notify, Engine = engine, Universal = universal, HasPremium = hasPremium, Cleanup = gameCleanup, Alive = function() return hubAlive end })
                    end
                else
                    UI.addActionCard(pageGame, Detected.gameName, "Use Universal ou Portal de Jogos", "Portal >", function() switchTab("Comunidade") end)
                end
            end

            -- 2. ABA VISUAIS (SUB-ABAS: ESP | ITENS | COSMETICOS 3D | CAMERA)
            if visuals then
                do
                    local subs = UI.createSubTabs(pageVisuals, { "ESP", "Itens", "Cosmeticos 3D", "Camera" })

                    -- Sub: ESP (Organizado em 2 Acordeoes Limpos)
                    local espMain = UI.addAccordion(subs["ESP"], "Elementos do ESP", "Box 2D, Esqueleto, Nome, Vida, Tracers e Chams", true)
                    UI.addToggle(espMain, "Ativar ESP Master", "Liga/desliga o motor de ESP de alta precisao", false, function(v) visuals.cfg.enabled = v end)
                    UI.addToggle(espMain, "Box 2D Precisa", "Bounding box projetada nos 8 cantos com borda", false, function(v) visuals.cfg.box = v end)
                    UI.addToggle(espMain, "Esqueleto (Skeleton)", "Linhas anatomicas R15 e R6 em tempo real", false, function(v) visuals.cfg.skeleton = v end)
                    UI.addToggle(espMain, "Nome + Distancia", "Nome e distancia em metros acima da cabeca", false, function(v) visuals.cfg.name = v end)
                    UI.addToggle(espMain, "Barra de Vida", "Barra vertical dinamica (verde -> vermelho)", false, function(v) visuals.cfg.health = v end)
                    UI.addToggle(espMain, "Tracers (Linhas)", "Linhas da base da tela ate cada jogador", false, function(v) visuals.cfg.tracer = v end)
                    UI.addToggle(espMain, "Chams 3D (Brilho)", "Highlight colorido no corpo dos jogadores", false, function(v) visuals.cfg.chams = v end)

                    local espCfg = UI.addAccordion(subs["ESP"], "Radar 2D e Filtros", "Mini-mapa circular, Team Check, Rainbow e Distancia", false)
                    if radar2d then
                        UI.addToggle(espCfg, "Mini-Mapa / Radar 2D Flutuante", "Radar circular arrastavel (gira com a camera, mostra players e itens)", false, function(v)
                            radar2d.setVisible(v)
                        end)
                        UI.addSlider(espCfg, "Alcance do Radar 2D", 60, 600, 180, 20, "m", function(v) radar2d.setRange(v) end)
                    end
                    UI.addToggle(espCfg, "Team Check", "Ignora jogadores do mesmo time", false, function(v) visuals.cfg.teamCheck = v end)
                    UI.addToggle(espCfg, "Modo Rainbow RGB", "Alterna suavemente todas as cores do ESP", false, function(v) visuals.cfg.rainbow = v end)
                    UI.addSlider(espCfg, "Distancia Maxima", 100, 2500, 1200, 50, "m", function(v) visuals.cfg.maxDist = v end)

                    -- Sub: Radar & Puxador de Itens Soltos (com #ID e AssetId, inclusive ocultos!)
                    visuals._onRareItem = function(name, id, dist)
                        playSfx("toast")
                        notify("Item Detectado! [#" .. tostring(id) .. "]", name .. " encontrado a " .. tostring(dist) .. "m!", "warn")
                    end
                    UI.addToggle(subs["Itens"], "Ativar Radar de Itens (Mostra #ID e AssetId)", "Destaca moedas, frutas, baus, chaves, celulares e drops (ate ocultos)", false, function(v) visuals:setItemRadar(v) end)
                    UI.addToggle(subs["Itens"], "Modo Coleta Real (TP Rapido -> Pegar -> Voltar)", "Vai ate o item por 0.14s, aciona Clique/E/Toque (100% real) e volta!", false, function(v) visuals.cfg.itemRealCollectTp = v end)
                    UI.addToggle(subs["Itens"], "Auto-Coletar Itens Soltos", "Puxa/coleta automaticamente os drops que batem com seu filtro", false, function(v) visuals.cfg.itemAutoCollect = v end)
                    UI.addToggle(subs["Itens"], "Alerta Push de Item Novo", "Toca som e envia notificacao Push quando um item aparecer", false, function(v) visuals.cfg.itemRareAlert = v end)
                    local itemFiltIn = UI.addInput(subs["Itens"], "Filtrar item (ex: fruit, coin, key, chest) — vazio = todos...")
                    itemFiltIn:GetPropertyChangedSignal("Text"):Connect(function() visuals.cfg.itemFilter = itemFiltIn.Text end)
                    UI.addSlider(subs["Itens"], "Alcance do Radar / Puxador", 100, 3000, 1500, 100, "m", function(v) visuals.cfg.itemMaxDist = v end)

                    UI.addSection(subs["Itens"], "Puxar Item por #ID, AssetId ou Nome")
                    local pullQueryIn = UI.addInput(subs["Itens"], "Digite #ID (ex: #3), AssetId ou Nome do item no mapa...")
                    UI.addActionCard(subs["Itens"], "Puxar Item para Mim / Inventario", "Localiza o item no mapa (mesmo oculto) e puxa/coleta para voce", "Puxar >", function()
                        local okP, msgP = visuals:pullItemByQuery(pullQueryIn.Text)
                        notify("Puxador de Itens", tostring(msgP), okP and "ok" or "warn")
                    end)
                    UI.addActionCard(subs["Itens"], "Puxar TODOS os Itens para Mim (Loop)", "Puxa continuamente todos os itens do mapa ate voce apertar Parar", "Puxar Tudo >", function()
                        local ok, msg = visuals:startPullAllLoop(function(tot)
                            notify("Puxador Parado", "Finalizado! Total puxado: " .. tostring(tot) .. " itens.", "warn")
                        end)
                        notify("Puxador de Itens", tostring(msg), ok and "ok" or "warn")
                    end)
                    UI.addActionCard(subs["Itens"], "PARAR de Puxar Itens", "Interrompe imediatamente o puxador de todos os itens", "PARAR", function()
                        visuals:stopPullAll()
                        notify("Puxador de Itens", "Puxador interrompido!", "warn")
                    end)

                    local itemListWrap = Instance.new("Frame")
                    itemListWrap.Size = UDim2.new(1, 0, 0, 0)
                    itemListWrap.AutomaticSize = Enum.AutomaticSize.Y
                    itemListWrap.BackgroundTransparency = 1
                    itemListWrap.LayoutOrder = 50
                    itemListWrap.ZIndex = 7
                    itemListWrap.Parent = subs["Itens"]
                    local ilLay = Instance.new("UIListLayout")
                    ilLay.Padding = UDim.new(0, 6)
                    ilLay.Parent = itemListWrap

                    UI.addActionCard(subs["Itens"], "Listar TODOS os Itens do Mapa (#ID e AssetId)", "Escaneia o mapa inteiro agora mesmo (mesmo com Radar desligado)", "Listar >", function()
                        for _, c in ipairs(itemListWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                        local items = visuals:scanAllWorkspaceItems()
                        if #items == 0 then notify("Radar de Itens", "Nenhum item encontrado no mapa.", "warn") return end
                        notify("Itens Encontrados", tostring(#items) .. " itens listados abaixo!", "ok")
                        for i = 1, math.min(25, #items) do
                            local it = items[i]
                            local idInfo = it.assetId and ("#" .. tostring(it.id) .. " • ID:" .. it.assetId) or ("#" .. tostring(it.id))
                            UI.addActionCard(itemListWrap, "[" .. idInfo .. "] " .. it.name, "Distancia: " .. tostring(it.dist) .. "m — Clique para puxar", "Puxar >", function()
                                pullQueryIn.Text = "#" .. tostring(it.id)
                                local okP, msgP = visuals:pullItemInstance(it.inst)
                                if not okP then universal:teleportTo(it.pos + Vector3.new(0, 3, 0)) end
                                notify("Item " .. idInfo, tostring(msgP), okP and "ok" or "warn")
                            end)
                        end
                    end)

                    -- Sub: Cosmeticos 3D & Estudio do Personagem
                    UI.addToggle(subs["Cosmeticos 3D"], "Chapeu Chines 3D (China Hat)", "Cone luminoso girando acima da sua cabeca", false, function(v) visuals.cfg.chinaHat = v end)
                    UI.addToggle(subs["Cosmeticos 3D"], "Anel Neon 3D nos Pes", "Circulo luminoso pulsante girando no chao", false, function(v) visuals.cfg.footRing = v end)
                    UI.addToggle(subs["Cosmeticos 3D"], "Rastro Luminoso (Trail)", "Trilha neon ao correr pelo mapa", false, function(v) visuals:setTrail(v) end)
                    UI.addToggle(subs["Cosmeticos 3D"], "Aura de Particulas Neon", "Particulas brilhantes flutuando ao redor do personagem", false, function(v) visuals:setAura(v) end)
                    UI.addToggle(subs["Cosmeticos 3D"], "Headless Visual (Local)", "Oculta sua cabeca visualmente no seu cliente", false, function(v) visuals:setHeadless(v) end)
                    UI.addActionCard(subs["Cosmeticos 3D"], "Corpo: ForceField (Vidro Holografico)", "Aplica material holografico no seu personagem", "Aplicar >", function() visuals:setBodyMaterial("ForceField") notify("Estudio", "Corpo ForceField aplicado!", "ok") end)
                    UI.addActionCard(subs["Cosmeticos 3D"], "Corpo: Neon Brilhante", "Deixa seu personagem todo iluminado na cor escolhida", "Aplicar >", function() visuals:setBodyMaterial("Neon") notify("Estudio", "Corpo Neon aplicado!", "ok") end)
                    UI.addActionCard(subs["Cosmeticos 3D"], "Corpo: Restaurar Original", "Volta o visual padrao do seu personagem", "Resetar", function() visuals:setBodyMaterial("Original") notify("Estudio", "Corpo restaurado!", "ok") end)
                    UI.addToggle(subs["Cosmeticos 3D"], "Rainbow RGB nos Cosmeticos", "Cores RGB dinamicas no Chapeu, Anel e Rastro", true, function(v) visuals.cfg.hatRainbow = v end)
                    local vGrid = UI.createGrid(subs["Cosmeticos 3D"], 44)
                    for _, item in ipairs({
                        { n = "Vermelho", c = Color3.fromRGB(242, 78, 94) }, { n = "Ciano", c = Color3.fromRGB(72, 205, 255) },
                        { n = "Esmeralda", c = Color3.fromRGB(70, 214, 142) }, { n = "Ouro", c = Color3.fromRGB(248, 202, 78) },
                        { n = "Violeta", c = Color3.fromRGB(168, 107, 255) }, { n = "Branco", c = Color3.fromRGB(244, 248, 255) }
                    }) do
                        UI.addGridCard(vGrid, "Cor: " .. item.n, "Aplica no ESP e Cosmeticos 3D", "USAR", false, function()
                            visuals.cfg.color = item.c
                            visuals.cfg.hatColor = item.c
                            visuals.cfg.rainbow = false
                            visuals.cfg.hatRainbow = false
                            notify("Visuais", "Cor " .. item.n .. " aplicada!", "ok")
                        end)
                    end

                    -- Sub: Camera & Mundo
                    UI.addToggle(subs["Camera"], "Camera Livre (Freecam)", "Voe com a camera (WASD + Q/E + Botao Direito p/ girar)", false, function(v)
                        visuals:setFreecam(v)
                        notify("Freecam", v and "Ativado! Use WASD + Q/E + Botao Direito." or "Camera restaurada.", "ok")
                    end)
                    UI.addSlider(subs["Camera"], "Velocidade do Freecam", 0.5, 5.0, 1.6, 0.2, "x", function(v) visuals.cfg.freecamSpeed = v end)
                    UI.addToggle(subs["Camera"], "Travar FOV da Camera", "Mantem o campo de visao escolhido", false, function(v) visuals.cfg.lockFov = v end)
                    UI.addSlider(subs["Camera"], "Campo de Visao (FOV)", 70, 120, 70, 2, "°", function(v)
                        visuals.cfg.fov = v
                        if visuals.cfg.lockFov and workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = v end
                    end)
                    UI.addSlider(subs["Camera"], "Horario do Dia (Ceu)", 0, 24, 14, 1, "h", function(v) visuals:setClockTime(v) end)
                    UI.addToggle(subs["Camera"], "Zoom Infinito da Camera", "Permite afastar a camera ate 1000 studs para ver o mapa todo", false, function(v)
                        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                        if lp then pcall(function() lp.CameraMaxZoomDistance = v and 1000 or 128 end) end
                    end)
                    UI.addToggle(subs["Camera"], "Camera Livre de Paredes (No Clip)", "Paredes e tetos nunca mais fecham sua camera", false, function(v) visuals:setNoCameraClip(v) end)
                    UI.addToggle(subs["Camera"], "Modo Raio-X (Ver atraves de Paredes)", "Deixa paredes do mapa semitransparentes para achar caminhos", false, function(v) visuals:setXRay(v) end)
                    UI.addToggle(subs["Camera"], "Remover Neblina (No Fog)", "Horizonte totalmente limpo", false, function(v) visuals:setNoFog(v) end)
                    UI.addToggle(subs["Camera"], "Fullbright", "Remove escuridao dos mapas", false, function(v) universal:setFullbright(v) end)

                    UI.addSection(subs["Camera"], "Shaders & Ceu Cinematografico")
                    local shGrid = UI.createGrid(subs["Camera"], 50)
                    for _, sh in ipairs({
                        { id = "Cyberpunk", n = "Noite Cyberpunk", d = "Neon roxo/azul + Bloom" },
                        { id = "Sunset", n = "Por do Sol Dourado", d = "Raios solares quentes" },
                        { id = "Winter", n = "Inverno Neve", d = "Luz azul-gelo cristalina" },
                        { id = "CleanDay", n = "Dia Ultra-Limpo", d = "Sem neblina + contraste" },
                        { id = "Original", n = "Restaurar Original", d = "Volta iluminacao do jogo" }
                    }) do
                        UI.addGridCard(shGrid, sh.n, sh.d, "USAR", false, function()
                            visuals:applyShaderPreset(sh.id)
                            notify("Shaders", sh.n .. " aplicado!", "ok")
                        end)
                    end
                end
            end

            -- 3. ABA UNIVERSAL (SUB-ABAS: MOVIMENTO | WAYPOINTS | MACROS | SERVIDOR)
            do
                local subs = UI.createSubTabs(pageUniversal, { "Movimento", "Waypoints", "Macros", "Servidor" })

                -- Sub: Movimento (Organizado em 4 Acordeoes Limpos!)
                local mvPace = UI.addAccordion(subs["Movimento"], "Velocidade, Pulo e Sem Cansar", "Auto-Sprint, WalkSpeed, JumpPower e Auto Clicker", true)
                UI.addToggle(mvPace, "Nao Ficar Cansado (Auto-Sprint)", "Mantem sua corrida sempre rapida e recarrega stamina local", false, function(v) universal:setAutoSprint(v) end)
                UI.addToggle(mvPace, "Travar WalkSpeed", "Mantem a velocidade escolhida", false, function(v) universal.lockSpeed = v end)
                UI.addSlider(mvPace, "WalkSpeed", 16, 120, universal.walkSpeed, 1, "", function(v)
                    universal.walkSpeed = v profiles:setGameSetting(game.PlaceId, "walkSpeed", v)
                end)
                UI.addToggle(mvPace, "Travar JumpPower", "Mantem a forca de salto", false, function(v) universal.lockJump = v end)
                UI.addSlider(mvPace, "JumpPower", 50, 200, universal.jumpPower, 5, "", function(v)
                    universal.jumpPower = v profiles:setGameSetting(game.PlaceId, "jumpPower", v)
                end)
                UI.addToggle(mvPace, "Pulo Infinito", "Pular no ar", false, function(v) universal.infJump = v end)
                UI.addToggle(mvPace, "Auto-Pulo (Bunny Hop)", "Segure Espaco para pular no tempo perfeito ao tocar o chao", false, function(v) universal:setBunnyHop(v) end)
                UI.addToggle(mvPace, "Auto Clicker Universal", "Atalho personalizavel em Config > Atalhos", false, function(v) universal:setAutoClick(v) end)
                UI.addSlider(mvPace, "Velocidade Auto Click", 1, 60, universal.autoClickCps, 1, " CPS", function(v)
                    universal.autoClickCps = v profiles:setGameSetting(game.PlaceId, "autoClickCps", v)
                end)

                local mvAir = UI.addAccordion(subs["Movimento"], "Voo, Teleporte e Gravidade", "Fly VIP, Noclip, Air Walk, Super Dash e Modo Lua", false)
                UI.addToggle(mvAir, "Fly (WASD + Space/Ctrl)", "Voo livre pela camera", false, function(v) universal:setFly(v) end, { premium = true })
                UI.addSlider(mvAir, "Velocidade Fly", 20, 150, universal.flySpeed, 5, "", function(v)
                    universal.flySpeed = v profiles:setGameSetting(game.PlaceId, "flySpeed", v)
                end, { premium = true })
                UI.addToggle(mvAir, "Noclip", "Atravessar paredes", false, function(v) universal.noclip = v end, { premium = true })
                UI.addToggle(mvAir, "Click-TP (CTRL + Clique)", "Teleporta instantaneamente para onde o mouse apontar", false, function(v) universal:setClickTp(v) end)
                UI.addToggle(mvAir, "Plataforma no Ar (Air Walk)", "Piso invisivel sob seus pes (Space sobe / Ctrl desce)", false, function(v) universal:setAirWalk(v) end)
                UI.addSlider(mvAir, "Gravidade (25 = Modo Lua)", 20, 250, 196, 4, "", function(v) universal:setGravity(v) end)
                UI.addActionCard(mvAir, "Super Dash (Impulso Rapido)", "Impulsiona seu personagem na direcao da camera", "Dash >", function() universal:doDash() end)
                UI.addActionCard(mvAir, "Respawn no Mesmo Lugar", "Reseta o personagem para desbugar e devolve a mesma posicao", "Resetar >", function() universal:respawnInPlace() end)

                local mvProt = UI.addAccordion(subs["Movimento"], "Protecoes e Utilidades", "Anti-AFK, Anti-Fling, Anti-Void, Anti-Sentar e Interacao", false)
                UI.addToggle(mvProt, "Interacao Instantanea (Sem segurar E)", "Abre baus, portas e alavancas instantaneamente", false, function(v) universal:setInstantInteract(v) end)
                UI.addToggle(mvProt, "Anti-Fling & Sem Colisao", "Impede trolls de te jogarem para fora do mapa", false, function(v) universal:setAntiFling(v) end)
                UI.addToggle(mvProt, "Anti-Void (Salva-Queda)", "Te puxa de volta pro chao seguro se cair no vazio", false, function(v) universal:setAntiVoid(v) end)
                UI.addToggle(mvProt, "Anti-Sentar (Anti-Sit)", "Impede ficar preso em cadeiras/bancos sem querer", false, function(v) universal:setAntiSit(v) end)
                UI.addToggle(mvProt, "Auto-Reequipar Ferramenta", "Reequipa automaticamente sua espada/vara/picareta ao renascer", false, function(v) universal:setAutoReequip(v) end)
                UI.addToggle(mvProt, "Anti-AFK", "Evita kick por inatividade", true, function(v) universal.antiAfk = v end)

                local mvFps = UI.addAccordion(subs["Movimento"], "Desempenho e Modo AFK", "FPS Boost, Desbloqueador de FPS e Render 3D Off", false)
                UI.addActionCard(mvFps, "FPS Boost", "Reduz particulas e sombras pesadas", "Otimizar >", function() universal:applyFpsBoost() end)
                UI.addActionCard(mvFps, "Modo Ultra-FPS (Anti-Lag Extremo)", "Remove texturas e reflexos para maximo desempenho", "Ultra-FPS >", function() universal:applyUltraFps() end)
                UI.addSlider(mvFps, "Desbloqueador de FPS (360 = Ilimitado)", 30, 360, 120, 30, " FPS", function(v)
                    universal:setFpsCap(v >= 360 and 0 or v)
                end)
                UI.addToggle(mvFps, "Modo AFK Ultra-Economico (Render 3D Off)", "Desliga grafico 3D p/ economizar GPU/bateria (clique na tela p/ voltar)", false, function(v)
                    universal:setAfkEcoMode(v, screenGui)
                end)

                -- Sub: Waypoints
                local wpNameIn = UI.addInput(subs["Waypoints"], "Nome do Waypoint (ex: Boss, Farm, Base)...")
                local wpWrap = Instance.new("Frame")
                wpWrap.Size = UDim2.new(1, 0, 0, 0)
                wpWrap.AutomaticSize = Enum.AutomaticSize.Y
                wpWrap.BackgroundTransparency = 1
                wpWrap.LayoutOrder = 50
                wpWrap.ZIndex = 7
                wpWrap.Parent = subs["Waypoints"]
                local wpLay = Instance.new("UIListLayout")
                wpLay.Padding = UDim.new(0, 6)
                wpLay.Parent = wpWrap

                local function renderWaypoints()
                    for _, c in ipairs(wpWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                    local prof = profiles:getGameProfile(game.PlaceId)
                    for idx, wp in ipairs(prof.waypoints) do
                        UI.addActionCard(wpWrap, wp.name, string.format("Coords: %.0f, %.0f, %.0f (clique para TP)", wp.x, wp.y, wp.z), "TP >", function()
                            universal:teleportTo(Vector3.new(wp.x, wp.y, wp.z))
                        end)
                    end
                end
                UI.addActionCard(subs["Waypoints"], "Salvar Posicao Atual", "Guarda suas coordenadas para este jogo", "+ Salvar", function()
                    local lp = Util.Services.Players.LocalPlayer
                    local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local w = profiles:addWaypoint(game.PlaceId, wpNameIn.Text, hrp.Position)
                        wpNameIn.Text = ""
                        renderWaypoints()
                        notify("Waypoints", "Salvo: " .. w.name, "ok")
                    end
                end)
                if autopilot then
                    UI.addSection(subs["Waypoints"], "Auto-Rota de Waypoints (Patrol / Farm Loop)")
                    UI.addToggle(subs["Waypoints"], "Andar Naturalmente (Pathfinding)", "Ligado = caminha ate cada ponto • Desligado = TP suave", true, function(v)
                        autopilot.routeUseWalk = v
                    end)
                    UI.addSlider(subs["Waypoints"], "Pausa em cada Waypoint", 0.5, 15.0, 2.0, 0.5, "s", function(v)
                        autopilot.routePause = v
                    end)
                    UI.addActionCard(subs["Waypoints"], "Iniciar Auto-Rota (1 -> 2 -> 3 -> 1)", "Percorre todos os Waypoints salvos em sequencia continua", "Iniciar >", function()
                        local prof = profiles:getGameProfile(game.PlaceId)
                        local okR, msgR = autopilot:startRoute(prof.waypoints, autopilot.routePause, autopilot.routeUseWalk)
                        notify("Auto-Rota", tostring(msgR), okR and "ok" or "warn")
                    end)
                    UI.addActionCard(subs["Waypoints"], "PARAR Auto-Rota / Controle IA", "Interrompe a rota ou qualquer movimento da IA agora", "PARAR", function()
                        autopilot:stop()
                        notify("Auto-Rota", "Movimento parado!", "warn")
                    end)
                end
                UI.addActionCard(subs["Waypoints"], "Limpar Waypoints deste Jogo", "Remove todos os pontos salvos neste jogo", "Limpar", function()
                    local prof = profiles:getGameProfile(game.PlaceId)
                    prof.waypoints = {}
                    profiles:save()
                    if autopilot then autopilot:stop() end
                    renderWaypoints()
                    notify("Waypoints", "Lista limpa!", "ok")
                end)
                renderWaypoints()

                -- Sub: Macros
                if macro then
                    UI.addActionCard(subs["Macros"], "Iniciar / Parar Gravacao", "Grava teclas e cliques do mouse em tempo real", "Gravar >", function()
                        if macro.recording then
                            local cnt = macro:stopRecording()
                            notify("Macros", "Gravada (" .. tostring(cnt) .. " eventos)!", "ok")
                        else
                            macro:startRecording()
                            notify("Macros", "Gravando teclas e cliques...", "warn")
                        end
                    end)
                    UI.addActionCard(subs["Macros"], "Reproduzir / Parar Macro", "Executa a sequencia gravada automaticamente", "Play >", function()
                        if macro.playing then
                            macro:stopPlayback()
                            notify("Macros", "Macro parada.", "warn")
                        else
                            local okM, errM = macro:startPlayback()
                            notify("Macros", okM and "Reproduzindo macro!" or tostring(errM), okM and "ok" or "err")
                        end
                    end)
                    UI.addToggle(subs["Macros"], "Repetir em Loop", "Reinicia a macro ao terminar", true, function(v) macro.loop = v end)
                    UI.addSlider(subs["Macros"], "Velocidade da Macro", 0.5, 3.0, 1.0, 0.1, "x", function(v) macro.speed = v end)
                    UI.addActionCard(subs["Macros"], "Limpar Macro", "Apaga a gravacao atual", "Limpar", function() macro:clear() notify("Macros", "Limpa.", "ok") end)
                end

                -- Sub: Servidor
                UI.addActionCard(subs["Servidor"], "Copiar JobId", "JobId: " .. tostring(game.JobId or "Local"):sub(1, 24) .. "...", "Copiar >", function()
                    if setclipboard then pcall(setclipboard, tostring(game.JobId)) end
                    notify("Servidor", "JobId copiado!", "ok")
                end)
                UI.addActionCard(subs["Servidor"], "Server Hop: Quase Vazio", "Entra em um servidor com poucos jogadores", "Ir >", function() universal:serverHop("low") end)
                UI.addActionCard(subs["Servidor"], "Server Hop: Mais Cheio", "Entra em um servidor movimentado", "Ir >", function() universal:serverHop("full") end)
                UI.addActionCard(subs["Servidor"], "Rejoin Servidor", "Reconecta na instancia atual", "Rejoin >", function() universal:rejoin() end)
                UI.addToggle(subs["Servidor"], "Auto-Reconnect (Voltar se Cair)", "Reconecta automaticamente no servidor se o Roblox cair (ideal p/ AFK)", false, function(v) universal:setAutoReconnect(v) end)
                UI.addActionCard(subs["Servidor"], "Parar de Seguir Jogador", "Interrompe o modo Seguir Amigo imediatamente", "Parar", function()
                    universal:stopFollow()
                    notify("Seguir Amigo", "Parou de seguir.", "warn")
                end)
                UI.addActionCard(subs["Servidor"], "Restaurar Minha Camera", "Para de espectar outro jogador", "Voltar >", function() universal:stopSpectate() end)
                UI.addActionCard(subs["Servidor"], "Restaurar Meu Avatar Original", "Volta sua skin original apos copiar outro jogador", "Restaurar", function()
                    task.spawn(function()
                        local ok, msg = universal:restoreAvatar()
                        notify("Avatar", tostring(msg), ok and "ok" or "warn")
                    end)
                end)

                local plrWrap = Instance.new("Frame")
                plrWrap.Size = UDim2.new(1, 0, 0, 0)
                plrWrap.AutomaticSize = Enum.AutomaticSize.Y
                plrWrap.BackgroundTransparency = 1
                plrWrap.LayoutOrder = 50
                plrWrap.ZIndex = 7
                plrWrap.Parent = subs["Servidor"]
                local pLay = Instance.new("UIListLayout")
                pLay.Padding = UDim.new(0, 6)
                pLay.Parent = plrWrap

                local playerActionMode = "Ver" -- "Ver", "Seguir", "Avatar"
                local modeCard
                modeCard = UI.addActionCard(subs["Servidor"], "Acao ao Clicar no Jogador: Espectar", "Alterna entre Espectar Camera, Seguir Amigo ou Copiar Avatar", "Trocar >", function()
                    if playerActionMode == "Ver" then playerActionMode = "Seguir"
                    elseif playerActionMode == "Seguir" then playerActionMode = "Avatar"
                    else playerActionMode = "Ver" end
                    local labelMap = { Ver = "Espectar", Seguir = "Seguir Amigo", Avatar = "Copiar Avatar (Local)" }
                    if modeCard then
                        for _, ch in ipairs(modeCard:GetChildren()) do
                            if ch:IsA("TextLabel") and ch.Text:sub(1, 4) == "Acao" then
                                ch.Text = "Acao ao Clicar no Jogador: " .. labelMap[playerActionMode]
                                break
                            end
                        end
                    end
                    notify("Servidor", "Modo clique: " .. labelMap[playerActionMode], "ok")
                end)

                local function renderPlayers()
                    for _, c in ipairs(plrWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                    local lp = Util.Services.Players.LocalPlayer
                    for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                        if plr ~= lp then
                            UI.addActionCard(plrWrap, plr.DisplayName .. " (@" .. plr.Name .. ")", "Clique para executar a acao escolhida acima", playerActionMode .. " >", function()
                                if playerActionMode == "Avatar" then
                                    task.spawn(function()
                                        local ok, msg = universal:copyAvatar(plr)
                                        notify("Avatar", tostring(msg), ok and "ok" or "warn")
                                    end)
                                elseif playerActionMode == "Seguir" then
                                    universal:setFollowPlayer(plr)
                                else
                                    universal:spectatePlayer(plr)
                                end
                            end)
                        end
                    end
                end
                UI.addActionCard(subs["Servidor"], "Atualizar Lista de Jogadores", "Recarrega jogadores no servidor atual", "Atualizar >", renderPlayers)
                renderPlayers()

                -- Radar de Amigos / Alvos no Servidor
                UI.addSection(subs["Servidor"], "Radar de Amigos / Alvos")
                local watchEnabled = false
                local watchInput = UI.addInput(subs["Servidor"], "Nicks para monitorar (separados por virgula) — vazio = amigos...")
                local function matchesWatch(plr)
                    local lp = Util.Services.Players.LocalPlayer
                    local raw = watchInput.Text:lower():gsub("%s+", "")
                    if raw ~= "" then
                        for name in raw:gmatch("[^,]+") do
                            if plr.Name:lower() == name or plr.DisplayName:lower() == name then return true, "Alvo" end
                        end
                    end
                    if lp then
                        local okF, isF = pcall(function() return lp:IsFriendsWith(plr.UserId) end)
                        if okF and isF then return true, "Amigo" end
                    end
                    return false, nil
                end
                local pAddConn = Util.Services.Players.PlayerAdded:Connect(function(plr)
                    if not watchEnabled then return end
                    local hit, tag = matchesWatch(plr)
                    if hit then
                        playSfx("toast")
                        notify(tag .. " Entrou!", plr.DisplayName .. " (@" .. plr.Name .. ") entrou no servidor!", "ok")
                    end
                end)
                local pRemConn = Util.Services.Players.PlayerRemoving:Connect(function(plr)
                    if not watchEnabled then return end
                    local hit, tag = matchesWatch(plr)
                    if hit then
                        notify(tag .. " Saiu", plr.DisplayName .. " (@" .. plr.Name .. ") saiu do servidor.", "warn")
                    end
                end)
                table.insert(gameCleanup, function()
                    if pAddConn then pAddConn:Disconnect() end
                    if pRemConn then pRemConn:Disconnect() end
                end)

                -- Detector de Admin / Staff no Servidor
                do
                    UI.addSection(subs["Servidor"], "Detector de Admin / Staff")
                    local staffDetect = false
                    local staffAutoHop = false

                    local function checkIsStaff(plr)
                        if not plr or plr == Util.Services.Players.LocalPlayer then return false, nil end
                        if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
                            return true, "Criador do Jogo"
                        end
                        if game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
                            local okR, rank = pcall(function() return plr:GetRankInGroup(game.CreatorId) end)
                            local okN, role = pcall(function() return plr:GetRoleInGroup(game.CreatorId) end)
                            if okR and tonumber(rank) and tonumber(rank) >= 200 then
                                return true, tostring(role or ("Rank " .. tostring(rank)))
                            end
                            if okN and type(role) == "string" then
                                local rl = role:lower()
                                if rl:find("admin", 1, true) or rl:find("staff", 1, true) or rl:find("owner", 1, true) or rl:find("dev", 1, true) or rl:find("mod", 1, true) or rl:find("founder", 1, true) or rl:find("creator", 1, true) then
                                    return true, role
                                end
                            end
                        end
                        local okRb, inRb = pcall(function() return plr:IsInGroup(1200769) end)
                        if okRb and inRb then return true, "Roblox Staff" end
                        return false, nil
                    end

                    local function scanServerStaff(silentIfClean)
                        task.spawn(function()
                            local found = 0
                            for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                                local isSt, role = checkIsStaff(plr)
                                if isSt then
                                    found = found + 1
                                    playSfx("toast")
                                    notify("Staff Detectado!", plr.DisplayName .. " (@" .. plr.Name .. ") • " .. tostring(role), "warn")
                                end
                            end
                            if found == 0 and not silentIfClean then
                                notify("Detector de Staff", "Servidor limpo! Nenhum criador ou staff detectado.", "ok")
                            elseif found > 0 and staffAutoHop then
                                universal:serverHop("low")
                            end
                        end)
                    end

                    local stConn = Util.Services.Players.PlayerAdded:Connect(function(plr)
                        if not staffDetect then return end
                        task.spawn(function()
                            local isSt, role = checkIsStaff(plr)
                            if isSt then
                                playSfx("toast")
                                notify("Staff Entrou!", plr.DisplayName .. " (@" .. plr.Name .. ") • " .. tostring(role), "warn")
                                if staffAutoHop then
                                    task.wait(0.8)
                                    universal:serverHop("low")
                                end
                            end
                        end)
                    end)
                    table.insert(gameCleanup, function() if stConn then stConn:Disconnect() end end)

                    UI.addToggle(subs["Servidor"], "Detector de Admin / Staff", "Avisa em tempo real se criador, dev ou moderador entrar no servidor", false, function(v)
                        staffDetect = v
                        if v then scanServerStaff(false) end
                    end)
                    UI.addToggle(subs["Servidor"], "Auto Server Hop se Staff Entrar", "Troca automaticamente para outro servidor ao detectar Staff/Criador", false, function(v)
                        staffAutoHop = v
                    end)
                    UI.addActionCard(subs["Servidor"], "Verificar Staff Agora", "Escaneia todos os jogadores atualmente no servidor", "Verificar >", function()
                        scanServerStaff(false)
                    end)
                end
                UI.addToggle(subs["Servidor"], "Alertar Amigos / Alvos (Push)", "Envia notificacao Push quando um amigo ou nick entrar/sair", false, function(v)
                    watchEnabled = v
                end)

                -- Servidores Favoritos (Bookmarked Servers)
                UI.addSection(subs["Servidor"], "Servidores Favoritos (Salvar JobId)")
                local srvNickIn = UI.addInput(subs["Servidor"], "Apelido do servidor (ex: Farm Vazio, Amigos)...")
                local srvWrap = Instance.new("Frame")
                srvWrap.Size = UDim2.new(1, 0, 0, 0)
                srvWrap.AutomaticSize = Enum.AutomaticSize.Y
                srvWrap.BackgroundTransparency = 1
                srvWrap.ZIndex = 7
                srvWrap.Parent = subs["Servidor"]
                local svLay = Instance.new("UIListLayout")
                svLay.Padding = UDim.new(0, 6)
                svLay.Parent = srvWrap

                local function renderSavedServers()
                    for _, c in ipairs(srvWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                    for _, srv in ipairs(profiles.data.savedServers or {}) do
                        UI.addActionCard(srvWrap, "★ " .. tostring(srv.label), tostring(srv.gameName) .. " • " .. tostring(srv.jobId):sub(1, 14) .. "...", "Entrar >", function()
                            if Util.Services.TeleportService and srv.jobId ~= "" then
                                universal:queueAutoReinject()
                                pcall(function()
                                    Util.Services.TeleportService:TeleportToPlaceInstance(srv.placeId or game.PlaceId, srv.jobId, Util.Services.Players.LocalPlayer)
                                end)
                            end
                        end)
                    end
                end
                UI.addActionCard(subs["Servidor"], "Salvar Servidor Atual nos Favoritos", "Guarda este JobId para voltar depois em 1 clique", "+ Salvar", function()
                    local s = profiles:addSavedServer(srvNickIn.Text, game.PlaceId, game.JobId, Detected.gameName)
                    srvNickIn.Text = ""
                    renderSavedServers()
                    notify("Servidores", "Salvo: " .. s.label, "ok")
                end)
                UI.addActionCard(subs["Servidor"], "Limpar Servidores Favoritos", "Remove todos os servidores salvos", "Limpar", function()
                    profiles:clearSavedServers()
                    renderSavedServers()
                    notify("Servidores", "Lista limpa!", "ok")
                end)
                renderSavedServers()
            end

            -- 4. ABA MUSICA
            do
                local playingLbl = Instance.new("TextLabel")
                playingLbl.Size = UDim2.new(1, 0, 0, 20)
                playingLbl.BackgroundTransparency = 1
                playingLbl.Text = "Tocando: Nenhuma faixa (somente voce escuta)"
                playingLbl.Font = Enum.Font.GothamSemibold
                playingLbl.TextSize = 11
                playingLbl.TextColor3 = THEME.Accent
                playingLbl.TextXAlignment = Enum.TextXAlignment.Left
                playingLbl.ZIndex = 7
                playingLbl.Parent = pageMusic

                music.onChanged = function(track, isPlay)
                    playingLbl.Text = track and ((isPlay and "▶ Tocando: " or "⏸ Pausada: ") .. track.title .. " [" .. (track.kind or "Audio") .. "]") or "Parado"
                    if miniPlayer then miniPlayer.update(track, isPlay) end
                end

                local ctrl = Instance.new("Frame")
                ctrl.Size = UDim2.new(1, 0, 0, 32)
                ctrl.BackgroundTransparency = 1
                ctrl.ZIndex = 7
                ctrl.Parent = pageMusic
                local cL = Instance.new("UIListLayout")
                cL.FillDirection = Enum.FillDirection.Horizontal
                cL.Padding = UDim.new(0, 6)
                cL.Parent = ctrl
                for _, bDef in ipairs({ { "|< Ant", 66, function() music:prev() end }, { "Play / Pause", 96, function() music:togglePause() end }, { "Stop", 56, function() music:stop() end }, { "Prox >|", 66, function() music:next() end } }) do
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(0, bDef[2], 1, 0)
                    b.BackgroundColor3 = THEME.Card
                    b.BackgroundTransparency = 0.22
                    b.Text = bDef[1]
                    b.Font = Enum.Font.GothamBold
                    b.TextSize = 11
                    b.TextColor3 = THEME.Text
                    b.ZIndex = 8
                    b.Parent = ctrl
                    Util.corner(b, 7)
                    Util.stroke(b, THEME.Border, 1, 0.3)
                    b.MouseButton1Click:Connect(function() playSfx("click") bDef[3]() end)
                end

                UI.addSlider(pageMusic, "Volume da Musica", 0, 100, 55, 5, "%", function(v) music:setVolume(v / 100) end)
                UI.addToggle(pageMusic, "Silenciar Sons do Jogo (Mute Game)", "Muta os barulhos do jogo deixando so a musica do TempoHub limpa", false, function(v) universal:setMuteGameAudio(v) end)
                UI.addToggle(pageMusic, "Modo Radio TempoHub (/painel Discord)", "Sincroniza com a musica escolhida pelo Dono", profiles.data.radioSync == true, function(v)
                    profiles.data.radioSync = v profiles:save()
                    if v and type(RemoteConfig.radio) == "table" and RemoteConfig.radio.source and RemoteConfig.radio.source ~= "" then
                        music:playTrackObject({ title = RemoteConfig.radio.title or "Radio", source = RemoteConfig.radio.source, kind = "Radio" })
                    end
                end)

                local audiusIn = UI.addInput(pageMusic, "Buscar musica online (Audius MP3 completo - ex: phonk, lofi, anime)...")
                local onlineWrap = Instance.new("Frame")
                onlineWrap.Size = UDim2.new(1, 0, 0, 0)
                onlineWrap.AutomaticSize = Enum.AutomaticSize.Y
                onlineWrap.BackgroundTransparency = 1
                onlineWrap.ZIndex = 7
                onlineWrap.Parent = pageMusic
                local oLay = Instance.new("UIListLayout")
                oLay.Padding = UDim.new(0, 6)
                oLay.Parent = onlineWrap

                UI.addActionCard(pageMusic, "Pesquisar Musica Online (MP3 Completo)", "Busca no catalogo aberto Audius sem precisar de ID", "Buscar >", function()
                    if audiusIn.Text:gsub("%s+", "") == "" then return end
                    for _, c in ipairs(onlineWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                    notify("Busca Online", "Procurando '" .. audiusIn.Text .. "'...", "ok")
                    task.spawn(function()
                        local res, err = music:searchAudius(audiusIn.Text)
                        if err or #res == 0 then notify("Busca Online", tostring(err or "Nada encontrado."), "warn") return end
                        for _, tr in ipairs(res) do
                            UI.addActionCard(onlineWrap, tr.title, tr.artist .. " • Audius MP3", "Tocar >", function()
                                task.spawn(function()
                                    local okP, pErr = music:playTrackObject(tr)
                                    if not okP then notify("Musica", tostring(pErr), "err") end
                                end)
                            end)
                        end
                    end)
                end)

                UI.addSection(pageMusic, "Catalogo Pronto do Roblox (Sem precisar de ID)")
                local tGrid = UI.createGrid(pageMusic, 52)
                for idx, tr in ipairs(music.tracks) do
                    UI.addGridCard(tGrid, tr.title, (tr.category or "Roblox") .. " • " .. (tr.artist or tr.kind), "PLAY", false, function()
                        local ok, err = music:playIndex(idx)
                        if not ok then notify("Musica", tostring(err), "err") end
                    end)
                end
            end

            -- 5. ABA PIANO (SUB-ABAS HORIZONTAIS — ZERO POLUICAO NA SIDEBAR!)
            do
                local pSubs = UI.createSubTabs(pagePiano, { "Studio", "Natal", "Desenhos", "Melancolicas", "Anime", "Classicas", "Custom" })

                -- Teclado Visual Ao Vivo
                local kbWrap = Instance.new("Frame")
                kbWrap.Size = UDim2.new(1, 0, 0, 74)
                kbWrap.BackgroundColor3 = THEME.Card
                kbWrap.BackgroundTransparency = 0.25
                kbWrap.ClipsDescendants = true
                kbWrap.ZIndex = 7
                kbWrap.Parent = pSubs["Studio"]
                Util.corner(kbWrap, 8)
                Util.stroke(kbWrap, THEME.Border, 1)

                local whiteKeys, blackKeys = {}, {}
                local whiteNotes = { 0, 2, 4, 5, 7, 9, 11 }
                local blackOffsets = { [1] = 0.68, [3] = 1.68, [6] = 3.68, [8] = 4.68, [10] = 5.68 }
                for oct = 0, 1 do
                    for wi, semi in ipairs(whiteNotes) do
                        local k = Instance.new("Frame")
                        k.Size = UDim2.new(1 / 14, -2, 1, -8)
                        k.Position = UDim2.new((oct * 7 + wi - 1) / 14, 1, 0, 4)
                        k.BackgroundColor3 = Color3.fromRGB(238, 241, 248)
                        k.BorderSizePixel = 0
                        k.ZIndex = 8
                        k.Parent = kbWrap
                        Util.corner(k, 3)
                        whiteKeys[oct * 12 + semi] = k
                    end
                    for semi, off in pairs(blackOffsets) do
                        local k = Instance.new("Frame")
                        k.Size = UDim2.new((1 / 14) * 0.64, 0, 0.58, 0)
                        k.Position = UDim2.new(((oct * 7) + off) / 14, 0, 0, 4)
                        k.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
                        k.BorderSizePixel = 0
                        k.ZIndex = 9
                        k.Parent = kbWrap
                        Util.corner(k, 3)
                        blackKeys[oct * 12 + semi] = k
                    end
                end
                engine.onNoteHit = function(ki)
                    if not ki or not ki.midi then return end
                    local s = (ki.midi - 48) % 24
                    if whiteKeys[s] then whiteKeys[s].BackgroundColor3 = THEME.Accent end
                    if blackKeys[s] then blackKeys[s].BackgroundColor3 = THEME.Accent end
                end
                engine.onNoteRelease = function(ki)
                    if not ki or not ki.midi then return end
                    local s = (ki.midi - 48) % 24
                    if whiteKeys[s] then whiteKeys[s].BackgroundColor3 = Color3.fromRGB(238, 241, 248) end
                    if blackKeys[s] then blackKeys[s].BackgroundColor3 = Color3.fromRGB(20, 22, 30) end
                end

                local function playSong(song)
                    playlists:recordHistory(song.id)
                    engine:play(song)
                    if auth and auth.reportEvent then auth:reportEvent("song") end
                    if stats then stats:recordSong(function(ach) notify("Conquista!", ach.name, "ok") end) end
                    notify("Piano", "Tocando: " .. song.title, "ok")
                end

                UI.addActionCard(pSubs["Studio"], "Play / Pause / Parar Piano", "Controla a musica atual do Auto-Piano", "Pause/Play", function()
                    if engine.isPlaying then engine:pause()
                    elseif engine.currentSong then engine:play()
                    elseif #SongLibrary.Songs > 0 then playSong(SongLibrary.Songs[1]) end
                end)
                UI.addActionCard(pSubs["Studio"], "Parar Piano (Stop)", "Interrompe a execucao imediatamente", "Stop", function() engine:stop() end)

                -- Modo Treino no Piano (acende a proxima tecla e espera voce apertar!)
                local trainActive = false
                local trainConn = nil
                table.insert(gameCleanup, function()
                    trainActive = false
                    if trainConn then pcall(function() trainConn:Disconnect() end) trainConn = nil end
                end)
                UI.addToggle(pSubs["Studio"], "Modo Treino (Teclado Guia)", "Acende a proxima tecla no teclado visual e espera voce apertar", false, function(v)
                    trainActive = v
                    if trainConn then trainConn:Disconnect() trainConn = nil end
                    if not v then return end
                    local song = engine.currentSong or SongLibrary.Songs[1]
                    if not song then notify("Modo Treino", "Escolha uma musica primeiro.", "warn") return end
                    engine:stop()
                    local evs = PianoMod.SheetParser.compileSong(song)
                    if not evs or #evs == 0 then return end
                    local idx = 1
                    local targetKc = nil
                    local function showNext()
                        if idx > #evs then
                            notify("Modo Treino", "Parabens! Voce concluiu " .. song.title .. "!", "ok")
                            trainActive = false
                            if trainConn then trainConn:Disconnect() trainConn = nil end
                            return
                        end
                        local n = evs[idx].notes and evs[idx].notes[1]
                        local ki = n and PianoMod.NoteMapper.midiToKeyInfo(n.midi + engine.transpose)
                        if ki then
                            targetKc = ki.keyCode
                            local s = (ki.midi - 48) % 24
                            for _, k in pairs(whiteKeys) do k.BackgroundColor3 = Color3.fromRGB(238, 241, 248) end
                            for _, k in pairs(blackKeys) do k.BackgroundColor3 = Color3.fromRGB(20, 22, 30) end
                            if whiteKeys[s] then whiteKeys[s].BackgroundColor3 = THEME.Success end
                            if blackKeys[s] then blackKeys[s].BackgroundColor3 = THEME.Success end
                        else
                            idx = idx + 1
                            showNext()
                        end
                    end
                    showNext()
                    notify("Modo Treino", "Treinando: " .. song.title .. " — aperte a tecla verde!", "ok")
                    trainConn = Util.Services.UserInputService.InputBegan:Connect(function(inp, gp)
                        if not trainActive or gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                        if targetKc and inp.KeyCode == targetKc then
                            idx = idx + 1
                            showNext()
                        end
                    end)
                end)
                UI.addSlider(pSubs["Studio"], "Velocidade", 0.4, 2.5, 1.0, 0.1, "x", function(v) engine.speed = v end)
                UI.addSlider(pSubs["Studio"], "Transposicao", -12, 12, 0, 1, " st", function(v) engine.transpose = v end)
                UI.addSlider(pSubs["Studio"], "Sustain", 30, 130, 92, 5, "%", function(v) engine.sustainScale = v / 100 end)

                local function popSongs(target, cls)
                    for _, s in ipairs(SongLibrary.Songs) do
                        if s.class == cls then
                            UI.addActionCard(target, s.title, s.artist .. " • " .. tostring(s.bpm) .. " BPM", "Tocar >", function() playSong(s) end)
                        end
                    end
                end
                popSongs(pSubs["Natal"], "Natal")
                popSongs(pSubs["Desenhos"], "Desenhos")
                popSongs(pSubs["Melancolicas"], "Melancólicas")
                popSongs(pSubs["Anime"], "Anime & Jogos")
                popSongs(pSubs["Classicas"], "Clássicas")

                local cTitle = UI.addInput(pSubs["Custom"], "Titulo da partitura...")
                local cSheet = UI.addInput(pSubs["Custom"], "Cole sua VP Sheet ([tuo] a s - [ypd])...", true)
                UI.addActionCard(pSubs["Custom"], "Salvar e Tocar VP Sheet", "Adiciona na biblioteca e toca na hora", "Tocar >", function()
                    if cSheet.Text:gsub("%s+", "") == "" then return end
                    local s = playlists:addCustomSong(cTitle.Text ~= "" and cTitle.Text or "Custom", account.username, 110, cSheet.Text, "vp")
                    cTitle.Text = "" cSheet.Text = ""
                    playSong(s)
                end)
                if pianoRec then
                    UI.addActionCard(pSubs["Custom"], "Gravador de Piano (Gravar / Parar)", "Toque no teclado para gerar uma VP Sheet pronta", "Gravar >", function()
                        if pianoRec.recording then
                            local sh, cnt = pianoRec:stop()
                            if sh ~= "" then cSheet.Text = sh if setclipboard then pcall(setclipboard, sh) end notify("Gravador", tostring(cnt) .. " notas gravadas!", "ok") end
                        else
                            pianoRec:start()
                            notify("Gravador", "Gravando teclas do piano...", "warn")
                        end
                    end)
                end
            end

            -- 6. ABA COMUNIDADE (SUB-ABAS: CHAT & ENQUETE | RANKING TOP 10 | PORTAL DE JOGOS)
            do
                local cSubs = UI.createSubTabs(pageComm, { "Chat & Enquete", "Ranking Top 10", "Portal de Jogos" })

                -- Sub: Chat & Enquete
                local pollWrap = Instance.new("Frame")
                pollWrap.Size = UDim2.new(1, 0, 0, 0)
                pollWrap.AutomaticSize = Enum.AutomaticSize.Y
                pollWrap.BackgroundTransparency = 1
                pollWrap.LayoutOrder = 0
                pollWrap.ZIndex = 7
                pollWrap.Parent = cSubs["Chat & Enquete"]
                local plLay = Instance.new("UIListLayout")
                plLay.Padding = UDim.new(0, 5)
                plLay.SortOrder = Enum.SortOrder.LayoutOrder
                plLay.Parent = pollWrap

                local function renderPoll(pd)
                    for _, c in ipairs(pollWrap:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
                    if type(pd) ~= "table" or not pd.question then return end
                    local v1, v2 = tonumber(pd.votes1) or 0, tonumber(pd.votes2) or 0
                    local tot = math.max(1, v1 + v2)
                    UI.addSection(pollWrap, "Enquete ao Vivo: " .. tostring(pd.question))
                    UI.addActionCard(pollWrap, "1. " .. tostring(pd.op1 or "Sim"), string.format("%d votos (%d%%)", v1, math.floor((v1 / tot) * 100 + 0.5)), "Votar >", function()
                        task.spawn(function() local okV, dec, err = CloudMod.votePoll(account, 1) if dec and dec.poll then renderPoll(dec.poll) end notify("Enquete", okV and "Voto registrado!" or tostring(err), okV and "ok" or "warn") end)
                    end)
                    UI.addActionCard(pollWrap, "2. " .. tostring(pd.op2 or "Nao"), string.format("%d votos (%d%%)", v2, math.floor((v2 / tot) * 100 + 0.5)), "Votar >", function()
                        task.spawn(function() local okV, dec, err = CloudMod.votePoll(account, 2) if dec and dec.poll then renderPoll(dec.poll) end notify("Enquete", okV and "Voto registrado!" or tostring(err), okV and "ok" or "warn") end)
                    end)
                end
                renderPoll(RemoteConfig.poll)

                local chatIn = UI.addInput(cSubs["Chat & Enquete"], "Mensagem no Chat Privado TempoHub (Enter para enviar)...")
                local feedWrap = Instance.new("Frame")
                feedWrap.Size = UDim2.new(1, 0, 0, 0)
                feedWrap.AutomaticSize = Enum.AutomaticSize.Y
                feedWrap.BackgroundTransparency = 1
                feedWrap.LayoutOrder = 50
                feedWrap.ZIndex = 7
                feedWrap.Parent = cSubs["Chat & Enquete"]
                local fLay = Instance.new("UIListLayout")
                fLay.Padding = UDim.new(0, 5)
                fLay.SortOrder = Enum.SortOrder.LayoutOrder
                fLay.Parent = feedWrap

                local function renderChat(msgs)
                    for _, c in ipairs(feedWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                    if #msgs == 0 then
                        UI.addActionCard(feedWrap, "Chat Privado TempoHub", "Nenhuma mensagem ainda. Mande um salve acima!", "ONLINE", function() end)
                        return
                    end
                    for i = #msgs, math.max(1, #msgs - 15), -1 do
                        local m = msgs[i]
                        local rawTxt = tostring(m.text or "")
                        local invPlace, invJob, invGame = rawTxt:match("^%[INVITE:(%d+):([^:%]]+):([^%]]+)%]")
                        if invPlace and invJob then
                            UI.addActionCard(feedWrap, "📍 Party de " .. tostring(m.user or "?") .. " • " .. tostring(invGame), "Clique para entrar direto no servidor deste usuario!", "ENTRAR >", function()
                                local lp = Util.Services.Players.LocalPlayer
                                if Util.Services.TeleportService and lp then
                                    notify("Party", "Entrando no servidor de " .. tostring(m.user) .. "...", "ok")
                                    pcall(function() Util.Services.TeleportService:TeleportToPlaceInstance(tonumber(invPlace), invJob, lp) end)
                                end
                            end)
                        else
                            UI.addActionCard(feedWrap, (m.isOwner and "[DONO] " or "") .. tostring(m.user or "?") .. " • " .. tostring(m.game or "Roblox"), rawTxt, m.isOwner and "DONO" or "CHAT", function() end)
                        end
                    end
                end
                local function sendMsg()
                    if not CloudMod then return end
                    local txt = chatIn.Text:gsub("^%s+", ""):gsub("%s+$", "")
                    if txt == "" then return end
                    chatIn.Text = ""
                    task.spawn(function()
                        local okS, dec, err = CloudMod.sendChat(account, Detected, txt)
                        if okS and dec and type(dec.messages) == "table" then
                            renderChat(dec.messages)
                            if stats then stats:recordChat(function(a) notify("Conquista!", a.name, "ok") end) end
                        else
                            notify("Chat", tostring(err or "Erro ao enviar."), "err")
                        end
                    end)
                end
                chatIn.FocusLost:Connect(function(e) if e then sendMsg() end end)
                UI.addActionCard(cSubs["Chat & Enquete"], "Enviar / Atualizar Chat", "Converse entre jogos com outros usuarios TempoHub", "Enviar >", function()
                    if chatIn.Text:gsub("%s+", "") ~= "" then sendMsg() elseif CloudMod then task.spawn(function() renderChat(CloudMod.fetchChat(account)) end) end
                end)
                UI.addActionCard(cSubs["Chat & Enquete"], "Convidar pro Meu Servidor (Party)", "Envia um card clicavel no Chat para amigos entrarem no seu servidor", "Convidar >", function()
                    if not CloudMod then return end
                    local jid = tostring(game.JobId or "")
                    if jid == "" then notify("Party", "Servidor local nao aceita convite.", "warn") return end
                    local gName = tostring(Detected.gameName or "Roblox"):gsub("[%[%]:]", ""):sub(1, 28)
                    local payload = string.format("[INVITE:%d:%s:%s]", game.PlaceId, jid, gName)
                    task.spawn(function()
                        local okS, dec, err = CloudMod.sendChat(account, Detected, payload)
                        if okS and dec and type(dec.messages) == "table" then
                            renderChat(dec.messages)
                            notify("Party", "Convite publicado no Chat Privado!", "ok")
                        else
                            notify("Party", tostring(err or "Erro ao enviar convite."), "err")
                        end
                    end)
                end)
                if CloudMod then
                    task.spawn(function()
                        renderChat(CloudMod.fetchChat(account))
                        while hubAlive do
                            task.wait(8)
                            if not hubAlive then break end
                            if pageComm.Visible then renderChat(CloudMod.fetchChat(account)) end
                        end
                    end)
                end

                -- Sub: Ranking Top 10 Global ao Vivo (Cloudflare D1)
                do
                    local rkCat = "minutes"
                    local rkCache = nil
                    local rkWrap = Instance.new("Frame")
                    rkWrap.Size = UDim2.new(1, 0, 0, 0)
                    rkWrap.AutomaticSize = Enum.AutomaticSize.Y
                    rkWrap.BackgroundTransparency = 1
                    rkWrap.LayoutOrder = 50
                    rkWrap.ZIndex = 7
                    rkWrap.Parent = cSubs["Ranking Top 10"]
                    local rkLay = Instance.new("UIListLayout")
                    rkLay.Padding = UDim.new(0, 5)
                    rkLay.SortOrder = Enum.SortOrder.LayoutOrder
                    rkLay.Parent = rkWrap

                    local function renderRanking()
                        for _, c in ipairs(rkWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                        if not rkCache or type(rkCache[rkCat]) ~= "table" or #rkCache[rkCat] == 0 then
                            UI.addActionCard(rkWrap, "Ranking Global TempoHub", "Nenhum dado ainda nesta categoria. Clique em Atualizar!", "TOP 10", function() end)
                            return
                        end
                        local unitMap = { minutes = " min online", songs = " musicas no piano", msgs = " msgs no chat" }
                        local medals = { "🥇 #1", "🥈 #2", "🥉 #3" }
                        for i, row in ipairs(rkCache[rkCat]) do
                            local tag = medals[i] or ("#" .. tostring(i))
                            local valStr = tostring(math.floor((tonumber(row.v) or 0) * 10 + 0.5) / 10) .. (unitMap[rkCat] or "")
                            UI.addActionCard(rkWrap, tag .. "  •  " .. tostring(row.user or "?"), valStr, tag, function() end)
                        end
                    end

                    local function fetchAndRenderRanking()
                        if not CloudMod then return end
                        task.spawn(function()
                            rkCache = CloudMod.fetchRanking()
                            renderRanking()
                        end)
                    end

                    local catCard
                    local catLabels = { minutes = "Tempo Online (min)", songs = "Musicas no Piano", msgs = "Mensagens no Chat" }
                    catCard = UI.addActionCard(cSubs["Ranking Top 10"], "Categoria: Tempo Online (min)", "Alterna entre Tempo Online, Piano e Chat Global", "Trocar >", function()
                        if rkCat == "minutes" then rkCat = "songs"
                        elseif rkCat == "songs" then rkCat = "msgs"
                        else rkCat = "minutes" end
                        if catCard then
                            for _, ch in ipairs(catCard:GetChildren()) do
                                if ch:IsA("TextLabel") and ch.Text:sub(1, 10) == "Categoria:" then
                                    ch.Text = "Categoria: " .. catLabels[rkCat]
                                    break
                                end
                            end
                        end
                        renderRanking()
                    end)
                    UI.addActionCard(cSubs["Ranking Top 10"], "Atualizar Ranking Top 10", "Puxa os lideres ao vivo do servidor TempoHub", "Atualizar >", fetchAndRenderRanking)
                    fetchAndRenderRanking()
                end

                -- Sub: Portal de Jogos (Grid 2 colunas!)
                local pGrid = UI.createGrid(cSubs["Portal de Jogos"], 56)
                for _, item in ipairs(GameDetector.Catalog) do
                    local isHere = (game.PlaceId == item.placeId) or (Detected.profile == item.id)
                    UI.addGridCard(pGrid, item.name, item.category .. " • " .. item.features, isHere and "AQUI" or "IR >", isHere, function()
                        if isHere then switchTab(Detected.tabName) else universal:joinPlace(item.placeId, item.name) end
                    end)
                end
            end

            -- 7. ABA PERFIL (CARTAO PREMIUM COM AVATAR + BARRA DE XP ANIMADA + GRID DE CONQUISTAS)
            do
                local lp = Util.Services.Players.LocalPlayer
                local isStr = (profiles.data.streamerMode == true)
                local lvl, curXp, needXp = stats and stats:getLevel() or 1, 0, 100
                if stats then lvl, curXp, needXp = stats:getLevel() end

                local hero = Instance.new("Frame")
                hero.Size = UDim2.new(1, 0, 0, 96)
                hero.BackgroundColor3 = THEME.Card
                hero.BackgroundTransparency = 0.24
                hero.ZIndex = 7
                hero.Parent = pageProfile
                Util.corner(hero, 10)
                Util.stroke(hero, THEME.Accent, 1.4, 0.25)

                local av = Instance.new("ImageLabel")
                av.Size = UDim2.new(0, 62, 0, 62)
                av.Position = UDim2.new(0, 16, 0.5, -31)
                av.BackgroundColor3 = THEME.Input
                av.ZIndex = 8
                av.Parent = hero
                Util.corner(av, 31)
                Util.stroke(av, THEME.Accent, 2)
                task.spawn(function()
                    pcall(function() av.Image = Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)
                end)

                local nameL = Instance.new("TextLabel")
                nameL.Size = UDim2.new(1, -100, 0, 20)
                nameL.Position = UDim2.new(0, 92, 0, 14)
                nameL.BackgroundTransparency = 1
                nameL.Text = (isStr and "STREAMER" or account.username) .. "  •  " .. account.tier
                nameL.Font = Enum.Font.GothamBold
                nameL.TextSize = 14
                nameL.TextColor3 = THEME.Text
                nameL.TextXAlignment = Enum.TextXAlignment.Left
                nameL.ZIndex = 8
                nameL.Parent = hero

                local subL = Instance.new("TextLabel")
                subL.Size = UDim2.new(1, -100, 0, 15)
                subL.Position = UDim2.new(0, 92, 0, 36)
                subL.BackgroundTransparency = 1
                subL.Text = "Nivel " .. tostring(lvl) .. " (" .. tostring(curXp) .. "/" .. tostring(needXp) .. " XP)  •  Licenca: " .. Util.formatRemaining(account.expiresAt)
                subL.Font = Enum.Font.Gotham
                subL.TextSize = 10
                subL.TextColor3 = THEME.SubText
                subL.TextXAlignment = Enum.TextXAlignment.Left
                subL.ZIndex = 8
                subL.Parent = hero

                local xpBg = Instance.new("Frame")
                xpBg.Size = UDim2.new(1, -110, 0, 7)
                xpBg.Position = UDim2.new(0, 92, 0, 64)
                xpBg.BackgroundColor3 = THEME.Input
                xpBg.ZIndex = 8
                xpBg.Parent = hero
                Util.corner(xpBg, 4)

                local xpFill = Instance.new("Frame")
                xpFill.Size = UDim2.new(0, 0, 1, 0)
                xpFill.BackgroundColor3 = THEME.Accent
                xpFill.BorderSizePixel = 0
                xpFill.ZIndex = 9
                xpFill.Parent = xpBg
                Util.corner(xpFill, 4)
                Util.tween(xpFill, 0.7, { Size = UDim2.new(math.clamp(curXp / math.max(1, needXp), 0.04, 1), 0, 1, 0) })

                if stats then
                    UI.addActionCard(pageProfile, "Copiar Cartao de Perfil", "Compartilhe seu Nivel, XP e Conquistas no Discord", "Copiar >", function()
                        if setclipboard then pcall(setclipboard, stats:buildShareCard(account, Detected)) end
                        notify("Perfil", "Cartao copiado!", "ok")
                    end)
                    UI.addSection(pageProfile, "Conquistas")
                    local aGrid = UI.createGrid(pageProfile, 54)
                    for _, ach in ipairs(stats:getAchievementsList()) do
                        UI.addGridCard(aGrid, (ach.done and "★ " or "○ ") .. ach.name, ach.desc, ach.done and "OK" or "LOCK", ach.done, function() end)
                    end
                end
            end

            -- 8. ABA CONFIG (5 SUB-ABAS ULTRA-LIMPAS: INTERFACE | WALLPAPERS | TEMAS | ATALHOS | NUVEM)
            local capturingBind = nil
            do
                local cfgSubs = UI.createSubTabs(pageConfig, { "Interface", "Wallpapers", "Temas", "Atalhos", "Nuvem" })

                -- Sub: Interface
                local NAV_EN = {
                    ["Favoritos"] = "Favorites", ["Visuais"] = "Visuals", ["Universal"] = "Universal",
                    ["Musica"] = "Music", ["Piano"] = "Piano", ["Comunidade"] = "Community",
                    ["Perfil"] = "Profile", ["Config"] = "Settings", ["Admin"] = "Admin"
                }
                local function applyLanguage(code)
                    profiles.data.lang = code
                    profiles:save()
                    for key, nav in pairs(navButtons) do
                        nav.lbl.Text = (code == "EN" and NAV_EN[key]) or key
                    end
                    quickSearch.PlaceholderText = (code == "EN") and "Search feature..." or "Buscar funcao..."
                end
                if profiles.data.lang == "EN" then applyLanguage("EN") end

                local langCard
                langCard = UI.addActionCard(cfgSubs["Interface"], "Idioma / Language: " .. (profiles.data.lang == "EN" and "EN-US" or "PT-BR"), "Alterna entre Portugues (PT-BR) e Ingles (EN-US)", "Trocar >", function()
                    local nextL = (profiles.data.lang == "EN") and "PT" or "EN"
                    applyLanguage(nextL)
                    if langCard then
                        for _, ch in ipairs(langCard:GetChildren()) do
                            if ch:IsA("TextLabel") and ch.Text:sub(1, 6) == "Idioma" then
                                ch.Text = "Idioma / Language: " .. (nextL == "EN" and "EN-US" or "PT-BR")
                                break
                            end
                        end
                    end
                    notify("Language", nextL == "EN" and "Switched to English (EN-US)" or "Idioma alterado para PT-BR", "ok")
                end)

                UI.addSlider(cfgSubs["Interface"], "Escala do Menu (Tamanho UI)", 80, 120, math.floor((tonumber(profiles.data.uiScale) or 1.0) * 100 + 0.5), 5, "%", function(v)
                    local sc = v / 100
                    mainScale.Scale = sc
                    profiles.data.uiScale = sc
                    profiles:save()
                end)
                UI.addToggle(cfgSubs["Interface"], "Modo Janela Compacta (Mini-Hub)", "Deixa o menu menor (620x390) para nao tampar o jogo", false, function(v)
                    isCompact = v
                    if v then isExpanded = false end
                    if not isMinimized then
                        Util.tween(main, 0.24, { Size = currentOpenSize() }, Enum.EasingStyle.Quint)
                    end
                end)
                UI.addToggle(cfgSubs["Interface"], "Lista de Funcoes Ativas (Active HUD)", "Mostra no canto direito so o que esta ligado agora", profiles.data.activeHud ~= false, function(v)
                    profiles.data.activeHud = v profiles:save() if activeList then activeList.setVisible(v) end
                end)
                UI.addToggle(cfgSubs["Interface"], "Voz de Boas-Vindas ao Abrir", "Velych AI fala boas-vindas com voz neural humana ao entrar", profiles.data.welcomeVoice ~= false, function(v)
                    profiles.data.welcomeVoice = v profiles:save()
                end)
                UI.addToggle(cfgSubs["Interface"], "HUD Flutuante (FPS / Ping)", "Barra discreta no topo da tela", profiles.data.watermark ~= false, function(v)
                    profiles.data.watermark = v profiles:save() if watermark then watermark.setVisible(v) end
                end)
                UI.addToggle(cfgSubs["Interface"], "Mini-Player Flutuante", "Barra compacta de musica no canto", profiles.data.miniPlayer ~= false, function(v)
                    profiles.data.miniPlayer = v profiles:save() if miniPlayer then miniPlayer.setVisible(v) end
                end)
                UI.addToggle(cfgSubs["Interface"], "Modo Streamer (Privacidade)", "Oculta Nick, Key e HWID", profiles.data.streamerMode == true, function(v)
                    profiles.data.streamerMode = v profiles:save() notify("Privacidade", v and "Modo Streamer ATIVADO!" or "Desativado.", "ok")
                end)
                UI.addToggle(cfgSubs["Interface"], "Modo Piano Universal", "Mostra/oculta a aba Piano em qualquer jogo", pianoVisible, function(v)
                    pianoVisible = v if pianoNavBtn then pianoNavBtn.Visible = v end
                end)
                UI.addToggle(cfgSubs["Interface"], "Sons de Interface (UI SFX)", "Cliques sutis nos botoes", profiles.data.uiSfx ~= false, function(v)
                    profiles.data.uiSfx = v profiles:save()
                end)
                local fxCard
                fxCard = UI.addActionCard(cfgSubs["Interface"], "Efeito de Fundo: " .. bgEffect, "Alterna Neve / Brasas / Estrelas / Fogos / Nenhum", "Trocar >", function()
                    local order = { "Neve", "Brasas", "Estrelas", "Fogos", "Nenhum" }
                    local ni = 1
                    for i, m in ipairs(order) do if m == bgEffect then ni = (i % #order) + 1 break end end
                    bgEffect = order[ni] profiles.data.bgEffect = bgEffect profiles:save()
                    if fxCard then
                        for _, ch in ipairs(fxCard:GetChildren()) do
                            if ch:IsA("TextLabel") and ch.Text:sub(1, 16) == "Efeito de Fundo:" then
                                ch.Text = "Efeito de Fundo: " .. bgEffect
                                break
                            end
                        end
                    end
                    notify("Efeito", "Ativo: " .. bgEffect, "ok")
                end)
                UI.addSlider(cfgSubs["Interface"], "Transparencia do Wallpaper", 25, 85, 48, 2, "%", function(v)
                    glassDim = v / 100 refreshWallpaper()
                end)

                UI.addSection(cfgSubs["Interface"], "Cor Principal (Accent Glow)")
                local accGrid = UI.createGrid(cfgSubs["Interface"], 44)
                for _, sw in ipairs({
                    { n = "Laranja Velych", c = Color3.fromRGB(255, 112, 67) },
                    { n = "Ciano Neon", c = Color3.fromRGB(56, 204, 255) },
                    { n = "Violeta Cyber", c = Color3.fromRGB(168, 107, 255) },
                    { n = "Esmeralda", c = Color3.fromRGB(64, 214, 140) },
                    { n = "Carmesim", c = Color3.fromRGB(242, 74, 96) },
                    { n = "Ouro Real", c = Color3.fromRGB(248, 202, 78) }
                }) do
                    UI.addGridCard(accGrid, sw.n, "Muda o brilho e destaque do menu", "USAR", false, function()
                        THEME.Accent = sw.c
                        for _, fn in ipairs(themeHooks) do pcall(fn) end
                        notify("Accent", "Cor " .. sw.n .. " aplicada!", "ok")
                    end)
                end

                -- Sub: Wallpapers
                local wpGrid = UI.createGrid(cfgSubs["Wallpapers"], 54)
                for _, wp in ipairs(Themes.Wallpapers) do
                    UI.addGridCard(wpGrid, wp.name, wp.desc, (currentWallpaper == wp.name) and "ATIVO" or "USAR", currentWallpaper == wp.name, function()
                        currentWallpaper = wp.name auth.savedWallpaper = wp.name auth:save() refreshWallpaper()
                        notify("Wallpaper", wp.name .. " aplicado!", "ok")
                    end)
                end

                -- Sub: Temas
                local thGrid = UI.createGrid(cfgSubs["Temas"], 54)
                for _, tName in ipairs({ "Natal (Christmas)", "Velych Dark", "Crimson Flame", "Obsidian Gold", "Cyber Violet", "Halloween", "Ano Novo", "Carnaval" }) do
                    local preset = Themes.Presets[tName]
                    UI.addGridCard(thGrid, tName, "Paleta + borda + efeito", "USAR", auth.savedTheme == tName, function()
                        for k, v in pairs(preset) do THEME[k] = v end
                        if preset.DefaultEffect then bgEffect = preset.DefaultEffect profiles.data.bgEffect = bgEffect profiles:save() end
                        if preset.DefaultWallpaper then currentWallpaper = preset.DefaultWallpaper auth.savedWallpaper = currentWallpaper end
                        auth.savedTheme = tName auth:save()
                        for _, fn in ipairs(themeHooks) do pcall(fn) end
                        notify("Tema", tName .. " aplicado!", "ok")
                    end)
                end

                -- Sub: Atalhos
                for _, bd in ipairs({
                    { id = "ToggleMenu", label = "Ocultar / Exibir Menu" },
                    { id = "PanicHide", label = "Tecla de Panico (Esconder TUDO)" },
                    { id = "SelfDestruct", label = "Auto-Destruicao (Apagar Menu Completo)" },
                    { id = "AutoClick", label = "Auto Clicker" },
                    { id = "Fly", label = "Fly [VIP]" },
                    { id = "Noclip", label = "Noclip [VIP]" },
                    { id = "PlayerEsp", label = "ESP Master" }
                }) do
                    local _, curN = profiles:getKeybind(bd.id)
                    local bindCard
                    bindCard = UI.addActionCard(cfgSubs["Atalhos"], "Atalho: " .. bd.label, "Clique e pressione a nova tecla", "[" .. curN .. "]", function()
                        capturingBind = { id = bd.id, card = bindCard }
                        notify("Keybind", "Pressione uma tecla para " .. bd.label .. "...", "warn")
                    end)
                end
                UI.addActionCard(cfgSubs["Atalhos"], "Auto-Destruicao Agora (Apagar Tudo)", "Encerra o menu, IA, ESP, HUDs e todos os loops imediatamente", "APAGAR", function()
                    fullCleanup()
                end)

                -- Sub: Nuvem & Backup
                if CloudMod then
                    UI.addToggle(cfgSubs["Nuvem"], "Auto-Backup na Nuvem ao Fechar", "Salva suas configs automaticamente quando voce fecha o menu", profiles.data.autoCloudBackup == true, function(v)
                        profiles.data.autoCloudBackup = v profiles:save()
                    end)
                    UI.addActionCard(cfgSubs["Nuvem"], "Backup na Nuvem: Salvar", "Salva suas configs na sua conta (Cloudflare D1)", "Salvar >", function()
                        task.spawn(function()
                            local okC, errC = CloudMod.saveCloudConfig(account, { profile = profiles.data, theme = auth.savedTheme, wallpaper = currentWallpaper })
                            notify("Nuvem", okC and "Backup salvo na nuvem!" or tostring(errC), okC and "ok" or "err")
                        end)
                    end)
                    UI.addActionCard(cfgSubs["Nuvem"], "Backup na Nuvem: Carregar", "Restaura suas configs de outro PC ou celular", "Carregar >", function()
                        task.spawn(function()
                            local okC, data, errC = CloudMod.loadCloudConfig(account)
                            if okC and type(data) == "table" then
                                if type(data.profile) == "table" then for k, v in pairs(data.profile) do profiles.data[k] = v end profiles:save() end
                                if velychAI and velychAI.refreshSavedScripts then velychAI.refreshSavedScripts() end
                                if data.wallpaper then currentWallpaper = data.wallpaper auth.savedWallpaper = data.wallpaper auth:save() refreshWallpaper() end
                                if data.profile and data.profile.bgEffect then bgEffect = data.profile.bgEffect end
                                notify("Nuvem", "Configuracoes restauradas!", "ok")
                            else
                                notify("Nuvem", tostring(errC or "Sem backup."), "warn")
                            end
                        end)
                    end)
                end
                local cfgBox = UI.addInput(cfgSubs["Nuvem"], "Codigo VELYCH1-... para importar/exportar...")
                UI.addActionCard(cfgSubs["Nuvem"], "Exportar Codigo Local", "Copia codigo VELYCH1-... para compartilhar", "Copiar >", function()
                    local code = profiles:exportCode({ theme = auth.savedTheme, wallpaper = currentWallpaper })
                    cfgBox.Text = code if setclipboard then pcall(setclipboard, code) end
                    notify("Config", "Codigo copiado!", "ok")
                end)
                UI.addActionCard(cfgSubs["Nuvem"], "Importar Codigo Local", "Aplica o codigo colado acima (suporta temas criados no Site!)", "Importar >", function()
                    local okI, meta = profiles:importCode(cfgBox.Text)
                    if okI then
                        if type(meta) == "table" then
                            if meta.wallpaper then
                                currentWallpaper = meta.wallpaper
                                auth.savedWallpaper = meta.wallpaper
                                auth:save()
                                refreshWallpaper()
                            end
                            if type(meta.customTheme) == "table" then
                                local ct = meta.customTheme
                                local function toC3(arr) return (type(arr) == "table" and #arr == 3) and Color3.fromRGB(arr[1], arr[2], arr[3]) or nil end
                                if toC3(ct.Bg) then THEME.Bg = toC3(ct.Bg) end
                                if toC3(ct.Sidebar) then THEME.Sidebar = toC3(ct.Sidebar) end
                                if toC3(ct.Card) then THEME.Card = toC3(ct.Card) end
                                if toC3(ct.Border) then THEME.Border = toC3(ct.Border) end
                                if toC3(ct.Accent) then THEME.Accent = toC3(ct.Accent) end
                                if ct.glassDim then glassDim = tonumber(ct.glassDim) or glassDim end
                                for _, fn in ipairs(themeHooks) do pcall(fn) end
                            end
                        end
                        notify("Config", "Restaurada com sucesso!", "ok")
                    else notify("Erro", tostring(meta), "err") end
                end)
            end

            -- 9. ABA ADMIN COMPLETA IN-GAME (EXCLUSIVA DO DONO — CONECTADA AO WORKER)
            if pageAdmin and account.isOwner then
                do
                    local aSubs = UI.createSubTabs(pageAdmin, { "Controle", "Online", "Moderacao" })

                    UI.addToggle(aSubs["Controle"], "Simular Modo Free (Preview)", "Testa bloqueios [VIP]", false, function(v) previewFreeMode = v end)
                    local annIn = UI.addInput(aSubs["Controle"], "Texto do novo anuncio ao vivo...")
                    UI.addActionCard(aSubs["Controle"], "Enviar Anuncio Global", "Exibe Toast ao vivo para todos os usuarios", "Enviar >", function()
                        if not CloudMod or annIn.Text:gsub("%s+", "") == "" then return end
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "anuncio", { texto = annIn.Text })
                            annIn.Text = ""
                            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
                        end)
                    end)
                    local radT = UI.addInput(aSubs["Controle"], "Nome da musica na Radio...")
                    local radS = UI.addInput(aSubs["Controle"], "Roblox Audio ID ou link .mp3...")
                    UI.addActionCard(aSubs["Controle"], "Atualizar Radio TempoHub", "Toca a faixa para todos em Modo Radio", "Tocar >", function()
                        if not CloudMod or radS.Text:gsub("%s+", "") == "" then return end
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "radio", { titulo = radT.Text ~= "" and radT.Text or "Radio", fonte = radS.Text })
                            notify("Radio", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
                        end)
                    end)
                    UI.addActionCard(aSubs["Controle"], "Pausar Hub (Manutencao ON)", "Trava acesso de usuarios comuns", "Pausar", function()
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "manutencao", { ativo = true })
                            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "warn" or "err")
                        end)
                    end)
                    UI.addActionCard(aSubs["Controle"], "Liberar Hub (Manutencao OFF)", "Reativa o TempoHub para todos", "Liberar", function()
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "manutencao", { ativo = false })
                            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
                        end)
                    end)

                    -- Sub: Online Agora
                    local onWrap = Instance.new("Frame")
                    onWrap.Size = UDim2.new(1, 0, 0, 0)
                    onWrap.AutomaticSize = Enum.AutomaticSize.Y
                    onWrap.BackgroundTransparency = 1
                    onWrap.LayoutOrder = 50
                    onWrap.ZIndex = 7
                    onWrap.Parent = aSubs["Online"]
                    local onLay = Instance.new("UIListLayout")
                    onLay.Padding = UDim.new(0, 6)
                    onLay.Parent = onWrap

                    UI.addActionCard(aSubs["Online"], "Atualizar Lista de Usuarios Online", "Busca quem esta com o TempoHub aberto agora", "Atualizar >", function()
                        if not CloudMod then return end
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerOverview(account)
                            for _, c in ipairs(onWrap:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                            if not ok or not dec then notify("Admin", tostring(err or "Erro"), "err") return end
                            local list = dec.online or {}
                            if #list == 0 then notify("Online", "0 usuarios ativos nos ultimos 5 min.", "ok") return end
                            for _, s in ipairs(list) do
                                UI.addActionCard(onWrap, tostring(s.hub_user) .. " (" .. tostring(s.roblox) .. ")", tostring(s.game) .. " • " .. tostring(s.executor), "v" .. tostring(s.version or "?"), function() end)
                            end
                        end)
                    end)

                    -- Sub: Moderacao & JobId
                    local modTarget = UI.addInput(aSubs["Moderacao"], "Usuario KeyAuth ou HWID para banir/mutar...")
                    UI.addActionCard(aSubs["Moderacao"], "Banir Usuario / HWID", "Adiciona a Blacklist global imediatamente", "Banir", function()
                        if not CloudMod or modTarget.Text:gsub("%s+", "") == "" then return end
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "banir", { alvo = modTarget.Text })
                            notify("Moderacao", ok and tostring(dec.message) or tostring(err), ok and "warn" or "err")
                        end)
                    end)
                    UI.addActionCard(aSubs["Moderacao"], "Desbanir Usuario / HWID", "Remove da Blacklist", "Desbanir", function()
                        if not CloudMod or modTarget.Text:gsub("%s+", "") == "" then return end
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "desbanir", { alvo = modTarget.Text })
                            notify("Moderacao", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
                        end)
                    end)
                    UI.addActionCard(aSubs["Moderacao"], "Limpar Chat Privado", "Apaga todas as mensagens do Chat TempoHub", "Limpar", function()
                        task.spawn(function()
                            local ok, dec, err = CloudMod.ownerAction(account, "limparchat", {})
                            notify("Chat", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
                        end)
                    end)
                    local jidIn = UI.addInput(aSubs["Moderacao"], "Cole um JobId para entrar no servidor...")
                    UI.addActionCard(aSubs["Moderacao"], "Entrar no Servidor (JobId)", "Teleporta para a instancia informada", "Entrar >", function()
                        local j = jidIn.Text:gsub("%s+", "")
                        if j ~= "" and Util.Services.TeleportService then pcall(function() Util.Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, j, Util.Services.Players.LocalPlayer) end) end
                    end)
                end
            end

            -- Arrastar ou clicar no Botao Flutuante da Logo
            do
                local dragging, moved, dragStart, startPos
                floatBtn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = true moved = false dragStart = inp.Position startPos = floatBtn.Position
                    end
                end)
                local fc1 = Util.Services.UserInputService.InputChanged:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        local d = inp.Position - dragStart
                        if d.Magnitude > 5 then moved = true end
                        floatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                    end
                end)
                local fc2 = Util.Services.UserInputService.InputEnded:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                        dragging = false
                        if not moved then
                            playSfx("click")
                            if main.Visible then
                                Util.tween(main, 0.14, { Size = UDim2.new(0, 640, 0, 405) })
                                task.delay(0.14, function() main.Visible = false end)
                            else
                                main.Size = UDim2.new(0, 640, 0, 405)
                                main.Visible = true
                                Util.tween(main, 0.24, { Size = currentOpenSize() }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                            end
                        end
                    end
                end)
                table.insert(gameCleanup, function()
                    pcall(function() fc1:Disconnect() end)
                    pcall(function() fc2:Disconnect() end)
                end)
            end

            -- Controles da Janela com Animacoes Fluidas
            btnMin.MouseButton1Click:Connect(function()
                isMinimized = not isMinimized
                body.Visible = not isMinimized
                Util.tween(main, 0.22, { Size = isMinimized and UDim2.new(0, 300, 0, 38) or currentOpenSize() }, Enum.EasingStyle.Quint)
            end)
            btnMax.MouseButton1Click:Connect(function()
                if isMinimized then isMinimized = false body.Visible = true end
                isExpanded = not isExpanded
                if isExpanded then isCompact = false end
                Util.tween(main, 0.24, { Size = currentOpenSize() }, Enum.EasingStyle.Quint)
            end)

            local keyConn
            fullCleanup = function()
                hubAlive = false
                if CloudMod and profiles.data.autoCloudBackup == true then
                    pcall(function()
                        CloudMod.saveCloudConfig(account, { profile = profiles.data, theme = auth.savedTheme, wallpaper = currentWallpaper })
                    end)
                end
                if keyConn then keyConn:Disconnect() keyConn = nil end
                if mouseConn then mouseConn:Disconnect() mouseConn = nil end
                if watermark then watermark.destroy() end
                if miniPlayer then miniPlayer.destroy() end
                if toastMgr then toastMgr.destroy() end
                if radar2d then radar2d.destroy() end
                if activeList then activeList.destroy() end
                if autopilot then autopilot:destroy() end
                if velychAI then velychAI.destroy() end
                if floatBtn and floatBtn.Parent then floatBtn:Destroy() end
                if macro then macro:destroy() end
                if pianoRec then pianoRec:destroy() end
                if visuals then visuals:destroy() end
                universal:stopSpectate(true)
                engine:stop()
                music:destroy()
                universal:destroy()
                for _, fn in ipairs(gameCleanup) do pcall(fn) end
                if screenGui and screenGui.Parent then screenGui:Destroy() end
                local gEnv = (getgenv and getgenv()) or _G
                gEnv.TempoHubCleanup = nil
            end

            btnClose.MouseButton1Click:Connect(function()
                local tw = Util.tween(main, 0.18, { Size = UDim2.new(0, 640, 0, 405), BackgroundTransparency = 1 })
                if tw then tw.Completed:Wait() end
                fullCleanup()
            end)

            local panicHidden = false
            local panicSaved = {}
            keyConn = Util.Services.UserInputService.InputBegan:Connect(function(inp, gp)
                if gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if capturingBind then
                    local tId = type(capturingBind) == "table" and capturingBind.id or capturingBind
                    local tCard = type(capturingBind) == "table" and capturingBind.card or nil
                    capturingBind = nil
                    profiles:setKeybind(tId, inp.KeyCode)
                    if tCard then
                        for _, ch in ipairs(tCard:GetChildren()) do
                            if ch:IsA("TextLabel") and ch.Text:sub(1, 1) == "[" then
                                ch.Text = "[" .. inp.KeyCode.Name .. "]"
                                break
                            end
                        end
                    end
                    notify("Keybind", tId .. " -> " .. inp.KeyCode.Name, "ok")
                    return
                end
                local kc = inp.KeyCode
                if kc == profiles:getKeybind("SelfDestruct") then
                    fullCleanup()
                    return
                elseif kc == profiles:getKeybind("PanicHide") then
                    panicHidden = not panicHidden
                    if panicHidden then
                        panicSaved = {
                            main = main.Visible,
                            wm = watermark and watermark.frame.Visible,
                            mp = miniPlayer and miniPlayer.frame.Visible,
                            r2 = radar2d and radar2d.frame.Visible,
                            al = activeList and activeList.frame.Visible
                        }
                        main.Visible = false
                        if floatBtn then floatBtn.Visible = false end
                        if watermark then watermark.setVisible(false) end
                        if miniPlayer then miniPlayer.setVisible(false) end
                        if radar2d then radar2d.setVisible(false) end
                        if activeList then activeList.setVisible(false) end
                        if velychAI then velychAI.setVisible(false) end
                    else
                        main.Visible = panicSaved.main ~= false
                        if floatBtn then floatBtn.Visible = true end
                        if watermark and panicSaved.wm then watermark.setVisible(true) end
                        if miniPlayer and panicSaved.mp then miniPlayer.setVisible(true) end
                        if radar2d and panicSaved.r2 then radar2d.setVisible(true) end
                        if activeList and panicSaved.al then activeList.setVisible(true) end
                        if velychAI then velychAI.setVisible(true) end
                    end
                elseif kc == profiles:getKeybind("ToggleMenu") then
                    if main.Visible then
                        Util.tween(main, 0.14, { Size = UDim2.new(0, 640, 0, 405) })
                        task.delay(0.14, function() main.Visible = false end)
                    else
                        main.Size = UDim2.new(0, 640, 0, 405)
                        main.Visible = true
                        Util.tween(main, 0.24, { Size = currentOpenSize() }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    end
                elseif kc == profiles:getKeybind("AutoClick") then
                    universal:setAutoClick(not universal.autoClick)
                    notify("Auto Clicker", universal.autoClick and "Ativado" or "Desativado", universal.autoClick and "ok" or "warn")
                elseif kc == profiles:getKeybind("Fly") and hasPremium() then
                    universal:setFly(not universal.fly)
                    notify("Fly", universal.fly and "Ativado" or "Desativado", universal.fly and "ok" or "warn")
                elseif kc == profiles:getKeybind("Noclip") and hasPremium() then
                    universal.noclip = not universal.noclip
                    notify("Noclip", universal.noclip and "Ativado" or "Desativado", universal.noclip and "ok" or "warn")
                elseif kc == profiles:getKeybind("PlayerEsp") and visuals then
                    visuals.cfg.enabled = not visuals.cfg.enabled
                    notify("ESP", visuals.cfg.enabled and "Ativado" or "Desativado", visuals.cfg.enabled and "ok" or "warn")
                end
            end)

            local env = (getgenv and getgenv()) or _G
            env.TempoHubCleanup = fullCleanup

            -- Watchdog (Sessao + Heartbeat + Anuncio + Radio + Push Urgente)
            local lastAnn = tostring(RemoteConfig.announcement or "")
            local lastRadioTs = (type(RemoteConfig.radio) == "table" and tonumber(RemoteConfig.radio.updatedAt)) or 0
            local lastUrgentId = (type(RemoteConfig.urgentAlert) == "table" and tonumber(RemoteConfig.urgentAlert.id)) or 0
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
                        local lc = FetchConfig()
                        if lc then
                            if type(lc.urgentAlert) == "table" and tonumber(lc.urgentAlert.id) and tonumber(lc.urgentAlert.id) > lastUrgentId and tostring(lc.urgentAlert.message or "") ~= "" then
                                lastUrgentId = tonumber(lc.urgentAlert.id)
                                playSfx("toast")
                                if toastMgr then toastMgr.show("🚨 " .. tostring(lc.urgentAlert.title or "URGENTE"), tostring(lc.urgentAlert.message), "warn", 8.0) end
                            end
                            if lc.announcement and tostring(lc.announcement) ~= lastAnn and tostring(lc.announcement) ~= "" then
                                lastAnn = tostring(lc.announcement)
                                playSfx("toast")
                                notify("Anuncio TempoHub", lastAnn, "ok")
                            end
                            if profiles.data.radioSync == true and type(lc.radio) == "table" and lc.radio.source and lc.radio.source ~= "" then
                                local rTs = tonumber(lc.radio.updatedAt) or 0
                                if rTs > lastRadioTs then
                                    lastRadioTs = rTs
                                    music:playTrackObject({ title = lc.radio.title or "Radio", source = lc.radio.source, kind = "Radio" })
                                    notify("Radio TempoHub", "Tocando: " .. tostring(lc.radio.title), "ok")
                                end
                            end
                        end
                    end
                end
            end)

            -- Inicializa Velych AI (Bolinha Flutuante + Memoria + Raio-X + Controle de Personagem + Voz Feminina + Executor Lua)
            if VelychAIMod and CloudMod then
                velychAI = VelychAIMod.create({
                    ScreenGui = screenGui,
                    Theme = THEME,
                    Account = account,
                    Detected = Detected,
                    CloudMod = CloudMod,
                    Profiles = profiles,
                    Autopilot = autopilot,
                    Notify = notify,
                    GetContext = function()
                        local plrs = Util.Services.Players:GetPlayers()
                        local pNames = {}
                        local lp = Util.Services.Players.LocalPlayer
                        for _, p in ipairs(plrs) do
                            if p ~= lp and #pNames < 12 then
                                table.insert(pNames, p.DisplayName .. "(@" .. p.Name .. ")")
                            end
                        end
                        local prof = profiles:getGameProfile(game.PlaceId)
                        local wpNames = {}
                        for _, w in ipairs(prof.waypoints or {}) do
                            if #wpNames < 8 then table.insert(wpNames, tostring(w.name)) end
                        end
                        local itemInfo = "0"
                        if visuals and visuals.scanAllWorkspaceItems then
                            local okI, list = pcall(function() return visuals:scanAllWorkspaceItems() end)
                            if okI and type(list) == "table" then
                                local topI = {}
                                for i = 1, math.min(6, #list) do table.insert(topI, list[i].name) end
                                itemInfo = tostring(#list) .. (#topI > 0 and (" (" .. table.concat(topI, ", ") .. ")") or "")
                            end
                        end
                        return string.format(
                            "Jogadores=%d [%s]; Waypoints=[%s]; ItensRadar=%s; Autopilot=%s",
                            #plrs, table.concat(pNames, ", "), table.concat(wpNames, ", "), itemInfo,
                            tostring((autopilot and autopilot.status) or "parado")
                        )
                    end,
                    OnActions = function(actions)
                        for _, act in ipairs(actions) do
                            local tp, val = tostring(act.type or ""):lower(), act.value
                            if visuals then
                                if tp == "esp" then visuals.cfg.enabled = (val == true) if val then visuals.cfg.box = true visuals.cfg.name = true end
                                elseif tp == "box" then visuals.cfg.box = (val == true) visuals.cfg.enabled = true
                                elseif tp == "skeleton" then visuals.cfg.skeleton = (val == true) visuals.cfg.enabled = true
                                elseif tp == "chinahat" then visuals.cfg.chinaHat = (val == true)
                                elseif tp == "itemradar" then visuals:setItemRadar(val == true)
                                elseif tp == "freecam" then visuals:setFreecam(val == true)
                                elseif tp == "xray" then visuals:setXRay(val == true)
                                elseif tp == "shader" and type(val) == "string" then visuals:applyShaderPreset(val) end
                            end
                            if autopilot then
                                if tp == "walk_to_player" and type(val) == "string" then
                                    local okA, mA = autopilot:walkToPlayer(val)
                                    notify("Velych Autopilot", tostring(mA), okA and "ok" or "warn")
                                elseif tp == "follow_player" and type(val) == "string" then
                                    local okA, mA = autopilot:followPlayer(val)
                                    notify("Velych Autopilot", tostring(mA), okA and "ok" or "warn")
                                elseif tp == "walk_to_waypoint" and type(val) == "string" then
                                    local prof = profiles:getGameProfile(game.PlaceId)
                                    local okA, mA = autopilot:walkToWaypoint(prof.waypoints, val)
                                    notify("Velych Autopilot", tostring(mA), okA and "ok" or "warn")
                                elseif tp == "start_route" then
                                    local prof = profiles:getGameProfile(game.PlaceId)
                                    local okA, mA = autopilot:startRoute(prof.waypoints, autopilot.routePause, autopilot.routeUseWalk)
                                    notify("Velych Autopilot", tostring(mA), okA and "ok" or "warn")
                                elseif tp == "stop_route" or tp == "stop_autopilot" then
                                    autopilot:stop()
                                    notify("Velych Autopilot", "Controle do personagem parado.", "warn")
                                elseif tp == "jump_times" and tonumber(val) then autopilot:jump(tonumber(val))
                                elseif tp == "sit" then autopilot:sit(val == true)
                                elseif tp == "spin" then autopilot:spin(val == true)
                                elseif tp == "wander" then autopilot:wander(val == true)
                                elseif tp == "emote" and type(val) == "string" then autopilot:emote(val) end
                            end
                            if tp == "radar2d" and radar2d then radar2d.setVisible(val == true)
                            elseif tp == "speed" and tonumber(val) then universal.walkSpeed = tonumber(val) universal.lockSpeed = (tonumber(val) > 16)
                            elseif tp == "jump" and tonumber(val) then universal.jumpPower = tonumber(val) universal.lockJump = (tonumber(val) > 50)
                            elseif tp == "fly" and hasPremium() then universal:setFly(val == true)
                            elseif tp == "noclip" and hasPremium() then universal.noclip = (val == true)
                            elseif tp == "autoclick" then universal:setAutoClick(val == true)
                            elseif tp == "autosprint" then universal:setAutoSprint(val == true)
                            elseif tp == "infjump" then universal.infJump = (val == true)
                            elseif tp == "clicktp" then universal:setClickTp(val == true)
                            elseif tp == "airwalk" then universal:setAirWalk(val == true)
                            elseif tp == "gravity" and tonumber(val) then universal:setGravity(tonumber(val))
                            elseif tp == "antifling" then universal:setAntiFling(val == true)
                            elseif tp == "antivoid" then universal:setAntiVoid(val == true)
                            elseif tp == "instant_e" then universal:setInstantInteract(val == true)
                            elseif tp == "afk_eco" then universal:setAfkEcoMode(val == true, screenGui)
                            elseif tp == "mute_game" then universal:setMuteGameAudio(val == true)
                            elseif tp == "fps_boost" then universal:applyFpsBoost()
                            elseif tp == "ultra_fps" then universal:applyUltraFps()
                            elseif tp == "effect" and type(val) == "string" then bgEffect = val profiles.data.bgEffect = val profiles:save()
                            elseif tp == "theme" and Themes.Presets[tostring(val)] then
                                local preset = Themes.Presets[tostring(val)]
                                for k, v in pairs(preset) do THEME[k] = v end
                                for _, fn in ipairs(themeHooks) do pcall(fn) end
                            elseif tp == "piano" and type(val) == "string" then
                                local q = val:lower()
                                for _, s in ipairs(SongLibrary.Songs) do
                                    if s.title:lower():find(q, 1, true) then engine:play(s) break end
                                end
                            end
                        end
                    end
                })
            end

            switchTab(initialTab or Detected.tabName)
            notify("TempoHub v" .. HubVersion, "Bem-vindo, " .. account.username .. "!", "ok")
        end

        showAuthStage()
    end

    return HubUI
end
