return function(ctx)
    local Util = ctx.Util
    local Themes = ctx.Themes
    local Auth = ctx.Auth
    local GameDetector = ctx.GameDetector
    local Detected = ctx.Detected
    local PianoMod = ctx.PianoMod
    local SongLibrary = ctx.SongLibrary
    local PlaylistMgr = ctx.PlaylistMgr
    local UniversalMod = ctx.UniversalMod
    local ImportFn = ctx.ImportFn

    local HubUI = {}

    local function createBaseScreen()
        local sg = Instance.new("ScreenGui")
        sg.Name = "TempoHub_Velych"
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

    -- Constrói Wallpaper + Grade Tática + Bokeh Natalino
    local function buildBackdrop(parent, THEME, currentWallpaperFn)
        local layer = Instance.new("Frame")
        layer.Size = UDim2.new(1, 0, 1, 0)
        layer.BackgroundColor3 = THEME.Bg
        layer.BackgroundTransparency = 0
        layer.ClipsDescendants = true
        layer.ZIndex = 1
        layer.Parent = parent

        local baseGrad = Instance.new("UIGradient")
        baseGrad.Rotation = 135
        baseGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Bg),
            ColorSequenceKeypoint.new(1, THEME.Sidebar)
        })
        baseGrad.Parent = layer

        local gameArt = Instance.new("ImageLabel")
        gameArt.Size = UDim2.new(1, 0, 1, 0)
        gameArt.BackgroundTransparency = 1
        gameArt.ScaleType = Enum.ScaleType.Crop
        gameArt.ImageTransparency = 0.84
        gameArt.Image = (game.PlaceId and game.PlaceId > 0) and ("rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=512&h=512") or ""
        gameArt.ZIndex = 1
        gameArt.Parent = layer

        local vignette = Instance.new("Frame")
        vignette.Size = UDim2.new(1, 0, 1, 0)
        vignette.BackgroundColor3 = THEME.Bg
        vignette.BackgroundTransparency = 0.25
        vignette.BorderSizePixel = 0
        vignette.ZIndex = 1
        vignette.Parent = layer

        -- Grade Tática (estilo GTA RP / FiveM Launcher)
        local gridHolder = Instance.new("Frame")
        gridHolder.Size = UDim2.new(1, 0, 1, 0)
        gridHolder.BackgroundTransparency = 1
        gridHolder.ZIndex = 2
        gridHolder.Parent = layer

        for i = 1, 14 do
            local line = Instance.new("Frame")
            line.Size = UDim2.new(0, 1, 1, 0)
            line.Position = UDim2.new(i / 15, 0, 0, 0)
            line.BackgroundColor3 = THEME.Border
            line.BackgroundTransparency = 0.65
            line.BorderSizePixel = 0
            line.ZIndex = 2
            line.Parent = gridHolder
        end
        for i = 1, 9 do
            local line = Instance.new("Frame")
            line.Size = UDim2.new(1, 0, 0, 1)
            line.Position = UDim2.new(0, 0, i / 10, 0)
            line.BackgroundColor3 = THEME.Border
            line.BackgroundTransparency = 0.65
            line.BorderSizePixel = 0
            line.ZIndex = 2
            line.Parent = gridHolder
        end

        -- Glow / Bokeh de ambiente
        local orb1 = Instance.new("Frame")
        orb1.Size = UDim2.new(0, 280, 0, 280)
        orb1.Position = UDim2.new(1, -180, 0, -90)
        orb1.BackgroundColor3 = THEME.Accent
        orb1.BackgroundTransparency = 0.88
        orb1.BorderSizePixel = 0
        orb1.ZIndex = 2
        orb1.Parent = layer
        Util.corner(orb1, 140)

        local orb2 = Instance.new("Frame")
        orb2.Size = UDim2.new(0, 240, 0, 240)
        orb2.Position = UDim2.new(0, -80, 1, -130)
        orb2.BackgroundColor3 = THEME.Accent2 or THEME.Success
        orb2.BackgroundTransparency = 0.9
        orb2.BorderSizePixel = 0
        orb2.ZIndex = 2
        orb2.Parent = layer
        Util.corner(orb2, 120)

        local function refreshWallpaper()
            local wp = currentWallpaperFn()
            layer.BackgroundColor3 = THEME.Bg
            vignette.BackgroundColor3 = THEME.Bg
            baseGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, THEME.Bg),
                ColorSequenceKeypoint.new(1, THEME.Sidebar)
            })
            orb1.BackgroundColor3 = THEME.Accent
            orb2.BackgroundColor3 = THEME.Accent2 or THEME.Success

            if wp == "Jogo Atual (Live)" then
                gameArt.Visible = true
                gameArt.ImageTransparency = 0.78
                gridHolder.Visible = false
                orb1.BackgroundTransparency = 0.90
                orb2.BackgroundTransparency = 0.92
            elseif wp == "Natal Bokeh" then
                gameArt.Visible = false
                gridHolder.Visible = false
                orb1.BackgroundTransparency = 0.82
                orb2.BackgroundTransparency = 0.84
            elseif wp == "Launcher Tatico" then
                gameArt.Visible = true
                gameArt.ImageTransparency = 0.90
                gridHolder.Visible = true
                orb1.BackgroundTransparency = 0.88
                orb2.BackgroundTransparency = 0.90
            else -- Minimalista
                gameArt.Visible = false
                gridHolder.Visible = false
                orb1.BackgroundTransparency = 0.94
                orb2.BackgroundTransparency = 0.95
            end
        end

        refreshWallpaper()
        return layer, refreshWallpaper
    end

    -- Camada de Neve visível e suave (não bloqueia cliques)
    local function startSnowfall(parent, isActiveFn, isAliveFn)
        local snowLayer = Instance.new("Frame")
        snowLayer.Size = UDim2.new(1, 0, 1, 0)
        snowLayer.BackgroundTransparency = 1
        snowLayer.ClipsDescendants = true
        snowLayer.ZIndex = 25
        snowLayer.Parent = parent

        task.spawn(function()
            while isAliveFn() do
                snowLayer.Visible = isActiveFn()
                if snowLayer.Visible and parent.Visible then
                    local flake = Instance.new("Frame")
                    local sz = math.random(3, 6)
                    local sx = math.random(4, 96) / 100
                    flake.Size = UDim2.new(0, sz, 0, sz)
                    flake.Position = UDim2.new(sx, 0, 0, -10)
                    flake.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
                    flake.BackgroundTransparency = math.random(15, 45) / 100
                    flake.BorderSizePixel = 0
                    flake.ZIndex = 25
                    flake.Parent = snowLayer
                    Util.corner(flake, sz)

                    local drift = math.random(-45, 45)
                    local dur = math.random(28, 52) / 10
                    Util.tween(flake, dur, {
                        Position = UDim2.new(sx, drift, 1, 14),
                        BackgroundTransparency = 1
                    }, Enum.EasingStyle.Linear)
                    task.delay(dur + 0.1, function()
                        if flake and flake.Parent then flake:Destroy() end
                    end)
                end
                task.wait(0.14)
            end
        end)
        return snowLayer
    end

    function HubUI.start()
        local screenGui = createBaseScreen()
        local auth = Auth.new()

        local themeName = (auth.savedTheme and Themes.Presets[auth.savedTheme]) and auth.savedTheme or Themes.getDefault().Name
        local THEME = {}
        for k, v in pairs(Themes.Presets[themeName]) do THEME[k] = v end
        local currentWallpaper = auth.savedWallpaper or THEME.DefaultWallpaper or "Natal Bokeh"

        -- Toasts
        local toastHolder = Instance.new("Frame")
        toastHolder.Size = UDim2.new(0, 300, 0, 260)
        toastHolder.Position = UDim2.new(1, -316, 1, -276)
        toastHolder.BackgroundTransparency = 1
        toastHolder.ZIndex = 70
        toastHolder.Parent = screenGui
        local toastLay = Instance.new("UIListLayout")
        toastLay.VerticalAlignment = Enum.VerticalAlignment.Bottom
        toastLay.Padding = UDim.new(0, 8)
        toastLay.Parent = toastHolder

        local function notify(title, msg, kind)
            local col = THEME.Accent
            if kind == "ok" then col = THEME.Success
            elseif kind == "warn" then col = THEME.Warn
            elseif kind == "err" then col = THEME.Danger end

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 56)
            card.BackgroundColor3 = THEME.Bg
            card.BackgroundTransparency = 0.02
            card.ClipsDescendants = true
            card.ZIndex = 71
            card.Parent = toastHolder
            Util.corner(card, 7)
            Util.stroke(card, THEME.Border, 1)

            local strip = Instance.new("Frame")
            strip.Size = UDim2.new(0, 3, 1, -14)
            strip.Position = UDim2.new(0, 8, 0, 7)
            strip.BackgroundColor3 = col
            strip.BorderSizePixel = 0
            strip.ZIndex = 72
            strip.Parent = card
            Util.corner(strip, 2)

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, -26, 0, 18)
            tLbl.Position = UDim2.new(0, 20, 0, 8)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = title
            tLbl.Font = Enum.Font.GothamBold
            tLbl.TextSize = 12
            tLbl.TextColor3 = THEME.Text
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.ZIndex = 72
            tLbl.Parent = card

            local mLbl = Instance.new("TextLabel")
            mLbl.Size = UDim2.new(1, -26, 0, 20)
            mLbl.Position = UDim2.new(0, 20, 0, 27)
            mLbl.BackgroundTransparency = 1
            mLbl.Text = msg
            mLbl.Font = Enum.Font.Gotham
            mLbl.TextSize = 11
            mLbl.TextColor3 = THEME.SubText
            mLbl.TextXAlignment = Enum.TextXAlignment.Left
            mLbl.TextTruncate = Enum.TextTruncate.AtEnd
            mLbl.ZIndex = 72
            mLbl.Parent = card

            card.Position = UDim2.new(0, 320, 0, 0)
            Util.tween(card, 0.24, { Position = UDim2.new(0, 0, 0, 0) })
            task.delay(3.4, function()
                if card and card.Parent then
                    local tw = Util.tween(card, 0.22, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
                    if tw then tw.Completed:Wait() end
                    if card and card.Parent then card:Destroy() end
                end
            end)
        end

        local launchMainHub

        -- =================================================================
        -- TELA DE LOGIN ESTILO LAUNCHER GTA-RP / VELYCH (2 COLUNAS)
        -- =================================================================
        local function showAuth()
            local authAlive = true
            local authCard = Instance.new("Frame")
            authCard.Size = UDim2.new(0, 590, 0, 380)
            authCard.Position = UDim2.new(0.5, -295, 0.5, -190)
            authCard.BackgroundColor3 = THEME.Bg
            authCard.BackgroundTransparency = 0.01
            authCard.ClipsDescendants = true
            authCard.Active = true
            authCard.Parent = screenGui
            Util.corner(authCard, 10)
            Util.stroke(authCard, THEME.Border, 1.6)
            local authTopAccent = Instance.new("Frame")
            authTopAccent.Size = UDim2.new(1, 0, 0, 2)
            authTopAccent.BackgroundColor3 = THEME.Accent
            authTopAccent.BorderSizePixel = 0
            authTopAccent.ZIndex = 12
            authTopAccent.Parent = authCard
            makeDraggable(authCard, authCard)

            buildBackdrop(authCard, THEME, function() return currentWallpaper end)
            startSnowfall(authCard, function() return THEME.Snow == true end, function() return authAlive and authCard.Parent ~= nil end)

            -- Painel Esquerdo (Hero Launcher)
            local hero = Instance.new("Frame")
            hero.Size = UDim2.new(0, 215, 1, 0)
            hero.BackgroundColor3 = THEME.Sidebar
            hero.BackgroundTransparency = 0.2
            hero.BorderSizePixel = 0
            hero.ZIndex = 5
            hero.Parent = authCard

            local heroSep = Instance.new("Frame")
            heroSep.Size = UDim2.new(0, 1, 1, 0)
            heroSep.Position = UDim2.new(1, -1, 0, 0)
            heroSep.BackgroundColor3 = THEME.Border
            heroSep.BorderSizePixel = 0
            heroSep.ZIndex = 6
            heroSep.Parent = hero

            local tagBox = Instance.new("Frame")
            tagBox.Size = UDim2.new(0, 128, 0, 22)
            tagBox.Position = UDim2.new(0, 18, 0, 22)
            tagBox.BackgroundColor3 = THEME.Accent
            tagBox.BackgroundTransparency = 0.82
            tagBox.ZIndex = 6
            tagBox.Parent = hero
            Util.corner(tagBox, 11)
            Util.stroke(tagBox, THEME.Accent, 1, 0.4)

            local tagTxt = Instance.new("TextLabel")
            tagTxt.Size = UDim2.new(1, 0, 1, 0)
            tagTxt.BackgroundTransparency = 1
            tagTxt.Text = "VELYCH LAUNCHER"
            tagTxt.Font = Enum.Font.GothamBold
            tagTxt.TextSize = 10
            tagTxt.TextColor3 = THEME.Accent
            tagTxt.ZIndex = 7
            tagTxt.Parent = tagBox

            local heroTitle = Instance.new("TextLabel")
            heroTitle.Size = UDim2.new(1, -32, 0, 56)
            heroTitle.Position = UDim2.new(0, 18, 0, 56)
            heroTitle.BackgroundTransparency = 1
            heroTitle.Text = "TempoHub\nEdition"
            heroTitle.Font = Enum.Font.GothamBold
            heroTitle.TextSize = 24
            heroTitle.TextColor3 = THEME.Text
            heroTitle.TextXAlignment = Enum.TextXAlignment.Left
            heroTitle.TextYAlignment = Enum.TextYAlignment.Top
            heroTitle.ZIndex = 6
            heroTitle.Parent = hero

            local heroDesc = Instance.new("TextLabel")
            heroDesc.Size = UDim2.new(1, -32, 0, 52)
            heroDesc.Position = UDim2.new(0, 18, 0, 118)
            heroDesc.BackgroundTransparency = 1
            heroDesc.Text = "Portal multi-jogos com deteccao automatica, auto-farm e piano de concerto.\n\nAo entrar, usuario, jogo e HWID sao registrados para seguranca da licenca."
            heroDesc.Font = Enum.Font.Gotham
            heroDesc.TextSize = 11
            heroDesc.TextColor3 = THEME.SubText
            heroDesc.TextWrapped = true
            heroDesc.TextXAlignment = Enum.TextXAlignment.Left
            heroDesc.TextYAlignment = Enum.TextYAlignment.Top
            heroDesc.ZIndex = 6
            heroDesc.Parent = hero

            -- Card do Jogo Atual dentro do Hero
            local gameCard = Instance.new("Frame")
            gameCard.Size = UDim2.new(1, -32, 0, 74)
            gameCard.Position = UDim2.new(0, 16, 1, -124)
            gameCard.BackgroundColor3 = THEME.Card
            gameCard.BackgroundTransparency = 0.15
            gameCard.ZIndex = 6
            gameCard.Parent = hero
            Util.corner(gameCard, 7)
            Util.stroke(gameCard, THEME.Border, 1)

            local gIcon = Instance.new("ImageLabel")
            gIcon.Size = UDim2.new(0, 44, 0, 44)
            gIcon.Position = UDim2.new(0, 10, 0.5, -22)
            gIcon.BackgroundColor3 = THEME.Input
            gIcon.Image = (game.PlaceId and game.PlaceId > 0) and ("rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=150&h=150") or ""
            gIcon.ZIndex = 7
            gIcon.Parent = gameCard
            Util.corner(gIcon, 6)

            local gLbl = Instance.new("TextLabel")
            gLbl.Size = UDim2.new(1, -68, 0, 16)
            gLbl.Position = UDim2.new(0, 62, 0, 14)
            gLbl.BackgroundTransparency = 1
            gLbl.Text = "JOGO DETECTADO"
            gLbl.Font = Enum.Font.GothamBold
            gLbl.TextSize = 9
            gLbl.TextColor3 = THEME.Success
            gLbl.TextXAlignment = Enum.TextXAlignment.Left
            gLbl.ZIndex = 7
            gLbl.Parent = gameCard

            local gName = Instance.new("TextLabel")
            gName.Size = UDim2.new(1, -68, 0, 30)
            gName.Position = UDim2.new(0, 62, 0, 30)
            gName.BackgroundTransparency = 1
            gName.Text = Detected.gameName
            gName.Font = Enum.Font.GothamSemibold
            gName.TextSize = 11
            gName.TextColor3 = THEME.Text
            gName.TextWrapped = true
            gName.TextTruncate = Enum.TextTruncate.AtEnd
            gName.TextXAlignment = Enum.TextXAlignment.Left
            gName.TextYAlignment = Enum.TextYAlignment.Top
            gName.ZIndex = 7
            gName.Parent = gameCard

            local statusFoot = Instance.new("TextLabel")
            statusFoot.Size = UDim2.new(1, -32, 0, 18)
            statusFoot.Position = UDim2.new(0, 18, 1, -32)
            statusFoot.BackgroundTransparency = 1
            statusFoot.Text = "● KeyAuth Server: ONLINE"
            statusFoot.Font = Enum.Font.GothamMedium
            statusFoot.TextSize = 10
            statusFoot.TextColor3 = THEME.Success
            statusFoot.TextXAlignment = Enum.TextXAlignment.Left
            statusFoot.ZIndex = 6
            statusFoot.Parent = hero

            -- Painel Direito (Formulário)
            local form = Instance.new("Frame")
            form.Size = UDim2.new(1, -215, 1, 0)
            form.Position = UDim2.new(0, 215, 0, 0)
            form.BackgroundTransparency = 1
            form.ZIndex = 5
            form.Parent = authCard

            local closeB = Instance.new("TextButton")
            closeB.Size = UDim2.new(0, 28, 0, 28)
            closeB.Position = UDim2.new(1, -36, 0, 10)
            closeB.BackgroundTransparency = 1
            closeB.Text = "×"
            closeB.Font = Enum.Font.Gotham
            closeB.TextSize = 18
            closeB.TextColor3 = THEME.SubText
            closeB.ZIndex = 6
            closeB.Parent = form
            closeB.MouseButton1Click:Connect(function()
                authAlive = false
                screenGui:Destroy()
            end)

            local formHdr = Instance.new("TextLabel")
            formHdr.Size = UDim2.new(1, -60, 0, 22)
            formHdr.Position = UDim2.new(0, 24, 0, 20)
            formHdr.BackgroundTransparency = 1
            formHdr.Text = "Autenticacao"
            formHdr.Font = Enum.Font.GothamBold
            formHdr.TextSize = 16
            formHdr.TextColor3 = THEME.Text
            formHdr.TextXAlignment = Enum.TextXAlignment.Left
            formHdr.ZIndex = 6
            formHdr.Parent = form

            local seg = Instance.new("Frame")
            seg.Size = UDim2.new(1, -48, 0, 34)
            seg.Position = UDim2.new(0, 24, 0, 56)
            seg.BackgroundColor3 = THEME.Sidebar
            seg.ZIndex = 6
            seg.Parent = form
            Util.corner(seg, 7)
            Util.stroke(seg, THEME.Border, 1)

            local segPill = Instance.new("Frame")
            segPill.Size = UDim2.new(0.5, -4, 1, -6)
            segPill.Position = UDim2.new(0, 3, 0, 3)
            segPill.BackgroundColor3 = THEME.Card
            segPill.ZIndex = 7
            segPill.Parent = seg
            Util.corner(segPill, 5)

            local tabLogin = Instance.new("TextButton")
            tabLogin.Size = UDim2.new(0.5, 0, 1, 0)
            tabLogin.BackgroundTransparency = 1
            tabLogin.Text = "Entrar"
            tabLogin.Font = Enum.Font.GothamSemibold
            tabLogin.TextSize = 12
            tabLogin.TextColor3 = THEME.Text
            tabLogin.ZIndex = 8
            tabLogin.Parent = seg

            local tabReg = Instance.new("TextButton")
            tabReg.Size = UDim2.new(0.5, 0, 1, 0)
            tabReg.Position = UDim2.new(0.5, 0, 0, 0)
            tabReg.BackgroundTransparency = 1
            tabReg.Text = "Registrar (1º Acesso)"
            tabReg.Font = Enum.Font.GothamSemibold
            tabReg.TextSize = 12
            tabReg.TextColor3 = THEME.SubText
            tabReg.ZIndex = 8
            tabReg.Parent = seg

            local function makeInput(ph, yPos)
                local box = Instance.new("TextBox")
                box.Size = UDim2.new(1, -48, 0, 38)
                box.Position = UDim2.new(0, 24, 0, yPos)
                box.BackgroundColor3 = THEME.Input
                box.PlaceholderText = ph
                box.Text = ""
                box.Font = Enum.Font.Gotham
                box.TextSize = 12
                box.TextColor3 = THEME.Text
                box.PlaceholderColor3 = THEME.SubText
                box.ClearTextOnFocus = false
                box.ZIndex = 6
                box.Parent = form
                Util.corner(box, 6)
                local st = Util.stroke(box, THEME.Border, 1)
                Util.pad(box, 0, 12, 0, 12)
                box.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent }) end)
                box.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = THEME.Border }) end)
                return box
            end

            local userIn = makeInput("Usuario", 110)
            if auth.lastUser ~= "" then userIn.Text = auth.lastUser end
            local passIn = makeInput("Senha", 156)
            local keyIn = makeInput("Key de Ativacao (KeyAuth)", 202)

            local statusLbl = Instance.new("TextLabel")
            statusLbl.Size = UDim2.new(1, -48, 0, 18)
            statusLbl.Position = UDim2.new(0, 24, 0, 248)
            statusLbl.BackgroundTransparency = 1
            statusLbl.Text = ""
            statusLbl.Font = Enum.Font.GothamMedium
            statusLbl.TextSize = 11
            statusLbl.TextColor3 = THEME.Danger
            statusLbl.TextXAlignment = Enum.TextXAlignment.Left
            statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
            statusLbl.ZIndex = 6
            statusLbl.Parent = form

            local submitBtn = Instance.new("TextButton")
            submitBtn.Size = UDim2.new(1, -48, 0, 40)
            submitBtn.Position = UDim2.new(0, 24, 1, -56)
            submitBtn.BackgroundColor3 = THEME.Accent
            submitBtn.Text = "Entrar"
            submitBtn.Font = Enum.Font.GothamBold
            submitBtn.TextSize = 13
            submitBtn.TextColor3 = Color3.fromRGB(16, 18, 22)
            submitBtn.ZIndex = 6
            submitBtn.Parent = form
            Util.corner(submitBtn, 7)

            local mode = auth:hasRegisteredAccount() and "login" or "register"
            local function setMode(m)
                mode = m
                statusLbl.Text = ""
                if mode == "login" then
                    Util.tween(segPill, 0.2, { Position = UDim2.new(0, 3, 0, 3) })
                    tabLogin.TextColor3 = THEME.Text
                    tabReg.TextColor3 = THEME.SubText
                    keyIn.Visible = false
                    submitBtn.Text = "Conectar ao Hub"
                    Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 24, 0, 204) })
                else
                    Util.tween(segPill, 0.2, { Position = UDim2.new(0.5, 1, 0, 3) })
                    tabLogin.TextColor3 = THEME.SubText
                    tabReg.TextColor3 = THEME.Text
                    keyIn.Visible = true
                    submitBtn.Text = "Registrar e Ativar Key"
                    Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 24, 0, 248) })
                end
            end

            tabLogin.MouseButton1Click:Connect(function() setMode("login") end)
            tabReg.MouseButton1Click:Connect(function() setMode("register") end)
            setMode(mode)

            local busy = false
            submitBtn.MouseButton1Click:Connect(function()
                if busy then return end
                busy = true
                statusLbl.TextColor3 = THEME.Accent
                statusLbl.Text = "Conectando ao KeyAuth..."
                submitBtn.Text = "Autenticando..."

                task.spawn(function()
                    local ok, res
                    if mode == "login" then
                        ok, res = auth:login(userIn.Text, passIn.Text, Detected)
                    else
                        ok, res = auth:register(userIn.Text, passIn.Text, keyIn.Text, Detected)
                    end

                    if ok then
                        authAlive = false
                        passIn.Text = ""
                        keyIn.Text = ""
                        statusLbl.TextColor3 = THEME.Success
                        statusLbl.Text = "Acesso liberado! Iniciando..."
                        Util.tween(authCard, 0.24, { Size = UDim2.new(0, 520, 0, 320), BackgroundTransparency = 1 })
                        task.delay(0.24, function()
                            if authCard and authCard.Parent then authCard:Destroy() end
                            launchMainHub(res)
                        end)
                    else
                        busy = false
                        submitBtn.Text = (mode == "login") and "Conectar ao Hub" or "Registrar e Ativar Key"
                        statusLbl.TextColor3 = THEME.Danger
                        statusLbl.Text = tostring(res)
                        local orig = authCard.Position
                        Util.tween(authCard, 0.05, { Position = orig + UDim2.new(0, -6, 0, 0) })
                        task.delay(0.05, function() Util.tween(authCard, 0.05, { Position = orig + UDim2.new(0, 6, 0, 0) }) end)
                        task.delay(0.10, function() Util.tween(authCard, 0.06, { Position = orig }) end)
                    end
                end)
            end)
        end

        -- =================================================================
        -- HUB PRINCIPAL (LAUNCHER + MÓDULOS POR CONTEXTO + NEVE)
        -- =================================================================
        launchMainHub = function(account)
            local engine = PianoMod.PianoEngine.new()
            local playlists = PlaylistMgr.new()
            local universal = UniversalMod.new()
            universal:setNotify(notify)

            local gameCleanup = {}
            local hubAlive = true
            local pianoVisible = Detected.isPiano

            local NORMAL_SIZE = UDim2.new(0, 780, 0, 510)
            local EXPANDED_SIZE = UDim2.new(0, 920, 0, 590)
            local isExpanded, isMinimized = false, false

            local main = Instance.new("Frame")
            main.Size = UDim2.new(0, 720, 0, 460)
            main.Position = UDim2.new(0.5, -390, 0.5, -255)
            main.BackgroundColor3 = THEME.Bg
            main.BackgroundTransparency = 0.01
            main.ClipsDescendants = true
            main.Active = true
            main.Parent = screenGui
            Util.corner(main, 10)
            local mainStroke = Util.stroke(main, THEME.Border, 1.8)
            local mainTopAccent = Instance.new("Frame")
            mainTopAccent.Size = UDim2.new(1, 0, 0, 2)
            mainTopAccent.BackgroundColor3 = THEME.Accent
            mainTopAccent.BorderSizePixel = 0
            mainTopAccent.ZIndex = 15
            mainTopAccent.Parent = main
            Util.tween(main, 0.26, { Size = NORMAL_SIZE })

            local _, refreshWallpaper = buildBackdrop(main, THEME, function() return currentWallpaper end)
            startSnowfall(main, function() return (THEME.Snow == true) and not isMinimized end, function() return hubAlive end)

            -- Topbar
            local topbar = Instance.new("Frame")
            topbar.Size = UDim2.new(1, 0, 0, 42)
            topbar.BackgroundColor3 = THEME.Sidebar
            topbar.BackgroundTransparency = 0.12
            topbar.BorderSizePixel = 0
            topbar.ZIndex = 6
            topbar.Parent = main
            makeDraggable(topbar, main)

            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 1)
            topLine.Position = UDim2.new(0, 0, 1, -1)
            topLine.BackgroundColor3 = THEME.Border
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 6
            topLine.Parent = topbar

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -145, 1, 0)
            titleLbl.Position = UDim2.new(0, 16, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.RichText = true
            titleLbl.Text = string.format("Velych // TempoHub  <font color='#8E93A2'>•  %s  •  %s</font>", Detected.badge, account.tier)
            titleLbl.Font = Enum.Font.GothamMedium
            titleLbl.TextSize = 13
            titleLbl.TextColor3 = THEME.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.ZIndex = 7
            titleLbl.Parent = topbar

            local function makeWinBtn(txt, rightOffset, isClose)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, 36, 0, 32)
                b.Position = UDim2.new(1, rightOffset, 0.5, -16)
                b.BackgroundColor3 = isClose and THEME.Danger or THEME.Card
                b.BackgroundTransparency = 1
                b.Text = txt
                b.Font = Enum.Font.Gotham
                b.TextSize = 14
                b.TextColor3 = THEME.SubText
                b.ZIndex = 7
                b.Parent = topbar
                Util.corner(b, 5)
                b.MouseEnter:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = isClose and 0.15 or 0.35, TextColor3 = THEME.Text }) end)
                b.MouseLeave:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = 1, TextColor3 = THEME.SubText }) end)
                return b
            end

            local btnMin = makeWinBtn("—", -114, false)
            local btnMax = makeWinBtn("□", -76, false)
            local btnClose = makeWinBtn("×", -38, true)

            -- Body (Altura se adapta automaticamente se o Dock do Piano estiver oculto!)
            local body = Instance.new("Frame")
            body.Size = pianoVisible and UDim2.new(1, 0, 1, -102) or UDim2.new(1, 0, 1, -42)
            body.Position = UDim2.new(0, 0, 0, 42)
            body.BackgroundTransparency = 1
            body.ZIndex = 5
            body.Parent = main

            local sidebar = Instance.new("ScrollingFrame")
            sidebar.Size = UDim2.new(0, 186, 1, 0)
            sidebar.BackgroundColor3 = THEME.Sidebar
            sidebar.BackgroundTransparency = 0.18
            sidebar.BorderSizePixel = 0
            sidebar.ScrollBarThickness = 2
            sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
            sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
            sidebar.ZIndex = 6
            sidebar.Parent = body
            Util.pad(sidebar, 10, 8, 10, 8)

            local sideDivider = Instance.new("Frame")
            sideDivider.Size = UDim2.new(0, 1, 1, 0)
            sideDivider.Position = UDim2.new(0, 186, 0, 0)
            sideDivider.BackgroundColor3 = THEME.Border
            sideDivider.BorderSizePixel = 0
            sideDivider.ZIndex = 6
            sideDivider.Parent = body

            local sideList = Instance.new("Frame")
            sideList.Size = UDim2.new(1, 0, 0, 0)
            sideList.AutomaticSize = Enum.AutomaticSize.Y
            sideList.BackgroundTransparency = 1
            sideList.ZIndex = 7
            sideList.Parent = sidebar
            local sideLayout = Instance.new("UIListLayout")
            sideLayout.Padding = UDim.new(0, 4)
            sideLayout.Parent = sideList

            local activePill = Instance.new("Frame")
            activePill.Size = UDim2.new(0, 3, 0, 18)
            activePill.Position = UDim2.new(0, 2, 0, 8)
            activePill.BackgroundColor3 = THEME.Accent
            activePill.BorderSizePixel = 0
            activePill.ZIndex = 10
            activePill.Parent = sidebar
            Util.corner(activePill, 2)

            local contentArea = Instance.new("Frame")
            contentArea.Size = UDim2.new(1, -187, 1, 0)
            contentArea.Position = UDim2.new(0, 187, 0, 0)
            contentArea.BackgroundTransparency = 1
            contentArea.ClipsDescendants = true
            contentArea.ZIndex = 6
            contentArea.Parent = body

            -- Dock Inferior (Oculto quando não é jogo de Piano!)
            local dock = Instance.new("Frame")
            dock.Size = UDim2.new(1, 0, 0, 60)
            dock.Position = UDim2.new(0, 0, 1, -60)
            dock.BackgroundColor3 = THEME.Sidebar
            dock.BackgroundTransparency = 0.08
            dock.BorderSizePixel = 0
            dock.Visible = pianoVisible
            dock.ZIndex = 6
            dock.Parent = main

            local dockLine = Instance.new("Frame")
            dockLine.Size = UDim2.new(1, 0, 0, 1)
            dockLine.BackgroundColor3 = THEME.Border
            dockLine.BorderSizePixel = 0
            dockLine.ZIndex = 6
            dockLine.Parent = dock

            local eqFrame = Instance.new("Frame")
            eqFrame.Size = UDim2.new(0, 20, 0, 22)
            eqFrame.Position = UDim2.new(0, 14, 0, 13)
            eqFrame.BackgroundTransparency = 1
            eqFrame.ZIndex = 7
            eqFrame.Parent = dock

            local eqBars = {}
            for i = 1, 4 do
                local bar = Instance.new("Frame")
                bar.Size = UDim2.new(0, 3, 0, 6)
                bar.AnchorPoint = Vector2.new(0, 1)
                bar.Position = UDim2.new(0, (i - 1) * 5, 1, 0)
                bar.BackgroundColor3 = THEME.Accent
                bar.BorderSizePixel = 0
                bar.ZIndex = 7
                bar.Parent = eqFrame
                Util.corner(bar, 2)
                table.insert(eqBars, bar)
            end

            local nowTitle = Instance.new("TextLabel")
            nowTitle.Size = UDim2.new(0, 240, 0, 18)
            nowTitle.Position = UDim2.new(0, 42, 0, 9)
            nowTitle.BackgroundTransparency = 1
            nowTitle.Text = "Nenhuma musica tocando"
            nowTitle.Font = Enum.Font.GothamBold
            nowTitle.TextSize = 12
            nowTitle.TextColor3 = THEME.Text
            nowTitle.TextXAlignment = Enum.TextXAlignment.Left
            nowTitle.TextTruncate = Enum.TextTruncate.AtEnd
            nowTitle.ZIndex = 7
            nowTitle.Parent = dock

            local nowSub = Instance.new("TextLabel")
            nowSub.Size = UDim2.new(0, 240, 0, 15)
            nowSub.Position = UDim2.new(0, 42, 0, 26)
            nowSub.BackgroundTransparency = 1
            nowSub.Text = "Selecione uma partitura"
            nowSub.Font = Enum.Font.Gotham
            nowSub.TextSize = 10
            nowSub.TextColor3 = THEME.SubText
            nowSub.TextXAlignment = Enum.TextXAlignment.Left
            nowSub.TextTruncate = Enum.TextTruncate.AtEnd
            nowSub.ZIndex = 7
            nowSub.Parent = dock

            local function makeDockBtn(txt, xOff, w, isAccent)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, w or 30, 0, 28)
                b.Position = UDim2.new(0.5, xOff, 0, 10)
                b.BackgroundColor3 = isAccent and THEME.Accent or THEME.Card
                b.Text = txt
                b.Font = Enum.Font.GothamBold
                b.TextSize = 12
                b.TextColor3 = isAccent and Color3.fromRGB(16, 18, 22) or THEME.Text
                b.ZIndex = 7
                b.Parent = dock
                Util.corner(b, 6)
                return b
            end

            local dPrev = makeDockBtn("|<", -68, 28, false)
            local dPlay = makeDockBtn("Play", -36, 48, true)
            local dStop = makeDockBtn("Stop", 16, 42, false)
            local dNext = makeDockBtn(">|", 62, 28, false)
            local dLoop = makeDockBtn("Loop: Off", 96, 68, false)

            local timeLbl = Instance.new("TextLabel")
            timeLbl.Size = UDim2.new(0, 96, 0, 16)
            timeLbl.Position = UDim2.new(1, -110, 0, 16)
            timeLbl.BackgroundTransparency = 1
            timeLbl.Text = "0:00 / 0:00"
            timeLbl.Font = Enum.Font.GothamMedium
            timeLbl.TextSize = 11
            timeLbl.TextColor3 = THEME.SubText
            timeLbl.TextXAlignment = Enum.TextXAlignment.Right
            timeLbl.ZIndex = 7
            timeLbl.Parent = dock

            local progBg = Instance.new("TextButton")
            progBg.Size = UDim2.new(1, -28, 0, 5)
            progBg.Position = UDim2.new(0, 14, 1, -10)
            progBg.BackgroundColor3 = THEME.Card
            progBg.Text = ""
            progBg.AutoButtonColor = false
            progBg.ZIndex = 7
            progBg.Parent = dock
            Util.corner(progBg, 3)

            local progFill = Instance.new("Frame")
            progFill.Size = UDim2.new(0, 0, 1, 0)
            progFill.BackgroundColor3 = THEME.Accent
            progFill.BorderSizePixel = 0
            progFill.ZIndex = 7
            progFill.Parent = progBg
            Util.corner(progFill, 3)

            local themeHooks = {}
            local function hookTheme(fn) table.insert(themeHooks, fn) end

            hookTheme(function()
                Util.tween(main, 0.25, { BackgroundColor3 = THEME.Bg })
                Util.tween(mainStroke, 0.25, { Color = THEME.Border })
                Util.tween(topbar, 0.25, { BackgroundColor3 = THEME.Sidebar })
                Util.tween(topLine, 0.25, { BackgroundColor3 = THEME.Border })
                Util.tween(sidebar, 0.25, { BackgroundColor3 = THEME.Sidebar })
                Util.tween(sideDivider, 0.25, { BackgroundColor3 = THEME.Border })
                Util.tween(dock, 0.25, { BackgroundColor3 = THEME.Sidebar })
                Util.tween(dockLine, 0.25, { BackgroundColor3 = THEME.Border })
                activePill.BackgroundColor3 = THEME.Accent
                mainTopAccent.BackgroundColor3 = THEME.Accent
                progFill.BackgroundColor3 = THEME.Accent
                dPlay.BackgroundColor3 = THEME.Accent
                for _, b in ipairs(eqBars) do b.BackgroundColor3 = THEME.Accent end
                refreshWallpaper()
            end)

            local pages, navButtons = {}, {}
            local currentTab = nil
            local pianoTabs = {}

            local function createPage(name, titleText)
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
                Util.pad(p, 16, 18, 16, 18)

                local lay = Instance.new("UIListLayout")
                lay.Padding = UDim.new(0, 8)
                lay.Parent = p

                local hdr = Instance.new("TextLabel")
                hdr.Size = UDim2.new(1, 0, 0, 32)
                hdr.BackgroundTransparency = 1
                hdr.Text = titleText or name
                hdr.Font = Enum.Font.GothamBold
                hdr.TextSize = 22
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
                        page.Position = UDim2.new(0, 14, 0, 0)
                        Util.tween(page, 0.2, { Position = UDim2.new(0, 0, 0, 0) })
                    else
                        page.Visible = false
                    end
                end
                for k, btn in pairs(navButtons) do
                    local active = (k == name)
                    Util.tween(btn.frame, 0.16, { BackgroundTransparency = active and 0.15 or 1 })
                    btn.label.TextColor3 = active and THEME.Text or THEME.SubText
                    if btn.icon:IsA("ImageLabel") then
                        Util.tween(btn.icon, 0.16, { ImageTransparency = active and 0.02 or 0.34 })
                    else
                        btn.icon.TextColor3 = active and THEME.Accent or THEME.SubText
                    end
                    if active and btn.frame.Visible then
                        task.defer(function()
                            if btn.frame.Parent then
                                local relY = btn.frame.AbsolutePosition.Y - sideList.AbsolutePosition.Y + 8
                                Util.tween(activePill, 0.22, { Position = UDim2.new(0, 2, 0, math.max(8, relY)) })
                            end
                        end)
                    end
                end
            end

            local function addNav(name, iconAssetOrChar, dotColor, isPianoTab)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 34)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 1
                b.Text = ""
                b.AutoButtonColor = false
                b.Visible = (not isPianoTab) or pianoVisible
                b.ZIndex = 8
                b.Parent = sideList
                Util.corner(b, 6)

                local ic
                if type(iconAssetOrChar) == "string" and iconAssetOrChar:sub(1, 13) == "rbxassetid://" then
                    ic = Instance.new("ImageLabel")
                    ic.Size = UDim2.new(0, 16, 0, 16)
                    ic.Position = UDim2.new(0, 12, 0.5, -8)
                    ic.BackgroundTransparency = 1
                    ic.Image = iconAssetOrChar
                    ic.ImageColor3 = Color3.new(1, 1, 1)
                    ic.ImageTransparency = 0.34
                    ic.ZIndex = 8
                    ic.Parent = b
                else
                    ic = Instance.new("TextLabel")
                    ic.Size = UDim2.new(0, 22, 1, 0)
                    ic.Position = UDim2.new(0, 10, 0, 0)
                    ic.BackgroundTransparency = 1
                    ic.Text = iconAssetOrChar
                    ic.Font = Enum.Font.GothamBold
                    ic.TextSize = 13
                    ic.TextColor3 = THEME.SubText
                    ic.ZIndex = 8
                    ic.Parent = b
                end

                local lb = Instance.new("TextLabel")
                lb.Size = UDim2.new(1, -42, 1, 0)
                lb.Position = UDim2.new(0, 36, 0, 0)
                lb.BackgroundTransparency = 1
                lb.Text = name
                lb.Font = Enum.Font.GothamMedium
                lb.TextSize = 12
                lb.TextColor3 = THEME.SubText
                lb.TextXAlignment = Enum.TextXAlignment.Left
                lb.TextTruncate = Enum.TextTruncate.AtEnd
                lb.ZIndex = 8
                lb.Parent = b

                if dotColor then
                    local dot = Instance.new("Frame")
                    dot.Size = UDim2.new(0, 6, 0, 6)
                    dot.Position = UDim2.new(1, -12, 0.5, -3)
                    dot.BackgroundColor3 = dotColor
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 8
                    dot.Parent = b
                    Util.corner(dot, 3)
                end

                b.MouseEnter:Connect(function()
                    if currentTab ~= name then
                        Util.tween(b, 0.12, { BackgroundTransparency = 0.5 })
                        if ic:IsA("ImageLabel") then Util.tween(ic, 0.12, { ImageTransparency = 0.12 }) end
                    end
                end)
                b.MouseLeave:Connect(function()
                    if currentTab ~= name then
                        Util.tween(b, 0.12, { BackgroundTransparency = 1 })
                        if ic:IsA("ImageLabel") then Util.tween(ic, 0.12, { ImageTransparency = 0.34 }) end
                    end
                end)
                b.MouseButton1Click:Connect(function() switchTab(name) end)

                hookTheme(function()
                    b.BackgroundColor3 = THEME.Card
                    if currentTab == name and ic:IsA("TextLabel") then ic.TextColor3 = THEME.Accent end
                end)
                navButtons[name] = { frame = b, icon = ic, label = lb }
                if isPianoTab then
                    pianoTabs[name] = b
                end
            end

            local function setPianoVisible(show)
                pianoVisible = show
                for _, btnFrame in pairs(pianoTabs) do
                    btnFrame.Visible = show
                end
                dock.Visible = show
                body.Size = show and UDim2.new(1, 0, 1, -102) or UDim2.new(1, 0, 1, -42)
                if not show and pianoTabs[currentTab] then
                    switchTab("Portal")
                end
            end

            -- Builders UI com Suporte a Recursos Premium e Bordas Reforcadas
            local previewFreeMode = false
            local function hasPremium()
                if previewFreeMode then return false end
                return (account.isOwner == true) or (account.isPremium == true)
            end

            local UIBuilder = {}

            function UIBuilder.addToggle(parent, title, subtitle, defaultVal, callback, opts)
                local isPrem = opts and opts.premium
                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 54)
                row.BackgroundColor3 = THEME.Card
                row.Text = ""
                row.AutoButtonColor = false
                row.ZIndex = 7
                row.Parent = parent
                Util.corner(row, 6)
                local st = Util.stroke(row, THEME.Border, 1.2)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -120, 0, 18)
                t.Position = UDim2.new(0, 14, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = isPrem and (title .. "  [PREMIUM]") or title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = row

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -72, 0, 15)
                s.Position = UDim2.new(0, 14, 0, 28)
                s.BackgroundTransparency = 1
                s.Text = subtitle
                s.Font = Enum.Font.Gotham
                s.TextSize = 11
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.ZIndex = 7
                s.Parent = row

                local state = defaultVal and true or false
                local track = Instance.new("Frame")
                track.Size = UDim2.new(0, 38, 0, 20)
                track.Position = UDim2.new(1, -52, 0.5, -10)
                track.BackgroundColor3 = state and THEME.Accent or THEME.Input
                track.ZIndex = 7
                track.Parent = row
                Util.corner(track, 10)
                local trSt = Util.stroke(track, THEME.Border, 1)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 14, 0, 14)
                knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
                knob.BackgroundColor3 = state and Color3.fromRGB(16, 18, 22) or THEME.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 7
                knob.Parent = track
                Util.corner(knob, 7)

                row.MouseEnter:Connect(function()
                    Util.tween(row, 0.12, { BackgroundColor3 = THEME.CardHover })
                    Util.tween(st, 0.12, { Color = THEME.Accent })
                end)
                row.MouseLeave:Connect(function()
                    Util.tween(row, 0.12, { BackgroundColor3 = THEME.Card })
                    Util.tween(st, 0.12, { Color = THEME.Border })
                end)
                row.MouseButton1Click:Connect(function()
                    if isPrem and not hasPremium() then
                        notify("Premium", "Recurso exclusivo VIP / Dono. Adquira uma Key Premium!", "warn")
                        return
                    end
                    state = not state
                    Util.tween(track, 0.18, { BackgroundColor3 = state and THEME.Accent or THEME.Input })
                    Util.tween(knob, 0.18, {
                        Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                        BackgroundColor3 = state and Color3.fromRGB(16, 18, 22) or THEME.Text
                    })
                    if callback then callback(state) end
                end)

                hookTheme(function()
                    row.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                    trSt.Color = THEME.Border
                    track.BackgroundColor3 = state and THEME.Accent or THEME.Input
                end)
            end

            function UIBuilder.addSlider(parent, title, minVal, maxVal, defaultVal, step, suffix, callback, opts)
                local isPrem = opts and opts.premium
                local box = Instance.new("Frame")
                box.Size = UDim2.new(1, 0, 0, 58)
                box.BackgroundColor3 = THEME.Card
                box.ZIndex = 7
                box.Parent = parent
                Util.corner(box, 6)
                local st = Util.stroke(box, THEME.Border, 1.2)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -90, 0, 18)
                t.Position = UDim2.new(0, 14, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = isPrem and (title .. "  [PREMIUM]") or title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = box

                local valLbl = Instance.new("TextLabel")
                valLbl.Size = UDim2.new(0, 72, 0, 18)
                valLbl.Position = UDim2.new(1, -86, 0, 8)
                valLbl.BackgroundTransparency = 1
                valLbl.Text = tostring(defaultVal) .. (suffix or "")
                valLbl.Font = Enum.Font.GothamBold
                valLbl.TextSize = 12
                valLbl.TextColor3 = THEME.Accent
                valLbl.TextXAlignment = Enum.TextXAlignment.Right
                valLbl.ZIndex = 7
                valLbl.Parent = box

                local track = Instance.new("TextButton")
                track.Size = UDim2.new(1, -28, 0, 6)
                track.Position = UDim2.new(0, 14, 0, 38)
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
                knob.Size = UDim2.new(0, 14, 0, 14)
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Position = UDim2.new(initR, 0, 0.5, 0)
                knob.BackgroundColor3 = THEME.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 7
                knob.Parent = track
                Util.corner(knob, 7)

                local dragging = false
                local function updateAt(xPos)
                    local absX, absW = track.AbsolutePosition.X, track.AbsoluteSize.X
                    if absW <= 0 then return end
                    local r = math.clamp((xPos - absX) / absW, 0, 1)
                    local raw = minVal + r * (maxVal - minVal)
                    local snapped = math.floor((raw / step) + 0.5) * step
                    snapped = math.clamp(math.floor(snapped * 100 + 0.5) / 100, minVal, maxVal)
                    local fr = (snapped - minVal) / (maxVal - minVal)
                    fill.Size = UDim2.new(fr, 0, 1, 0)
                    knob.Position = UDim2.new(fr, 0, 0.5, 0)
                    valLbl.Text = tostring(snapped) .. (suffix or "")
                    if callback then callback(snapped) end
                end

                track.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        if isPrem and not hasPremium() then
                            notify("Premium", "Ajuste exclusivo VIP / Dono.", "warn")
                            return
                        end
                        dragging = true
                        updateAt(inp.Position.X)
                    end
                end)
                Util.Services.UserInputService.InputChanged:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        updateAt(inp.Position.X)
                    end
                end)
                Util.Services.UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)

                hookTheme(function()
                    box.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                    track.BackgroundColor3 = THEME.Input
                    fill.BackgroundColor3 = THEME.Accent
                    valLbl.TextColor3 = THEME.Accent
                end)
            end

            function UIBuilder.addActionCard(parent, title, subtitle, actionText, callback, opts)
                local isPrem = opts and opts.premium
                local card = Instance.new("TextButton")
                card.Size = UDim2.new(1, 0, 0, 54)
                card.BackgroundColor3 = THEME.Card
                card.Text = ""
                card.AutoButtonColor = false
                card.ZIndex = 7
                card.Parent = parent
                Util.corner(card, 6)
                local st = Util.stroke(card, THEME.Border, 1.2)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -110, 0, 18)
                t.Position = UDim2.new(0, 14, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = isPrem and (title .. "  [PREMIUM]") or title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 7
                t.Parent = card

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -110, 0, 15)
                s.Position = UDim2.new(0, 14, 0, 28)
                s.BackgroundTransparency = 1
                s.Text = subtitle
                s.Font = Enum.Font.Gotham
                s.TextSize = 11
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.ZIndex = 7
                s.Parent = card

                local chev = Instance.new("TextLabel")
                chev.Size = UDim2.new(0, 84, 0, 24)
                chev.Position = UDim2.new(1, -96, 0.5, -12)
                chev.BackgroundTransparency = 1
                chev.Text = actionText or ">"
                chev.Font = Enum.Font.GothamBold
                chev.TextSize = 12
                chev.TextColor3 = THEME.SubText
                chev.TextXAlignment = Enum.TextXAlignment.Right
                chev.ZIndex = 7
                chev.Parent = card

                card.MouseEnter:Connect(function()
                    Util.tween(card, 0.12, { BackgroundColor3 = THEME.CardHover })
                    Util.tween(st, 0.12, { Color = THEME.Accent })
                    Util.tween(chev, 0.12, { TextColor3 = THEME.Accent })
                end)
                card.MouseLeave:Connect(function()
                    Util.tween(card, 0.12, { BackgroundColor3 = THEME.Card })
                    Util.tween(st, 0.12, { Color = THEME.Border })
                    Util.tween(chev, 0.12, { TextColor3 = THEME.SubText })
                end)
                card.MouseButton1Click:Connect(function()
                    if isPrem and not hasPremium() then
                        notify("Premium", "Recurso exclusivo VIP / Dono.", "warn")
                        return
                    end
                    if callback then callback() end
                end)

                hookTheme(function()
                    card.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                end)
            end

            -- Criação das Abas com Icones Lucide Brancos Semi-Transparentes
            local pagePortal = createPage("Portal", "Portal de Jogos")
            local pageProfile = createPage("Perfil", "Seu Perfil")
            local pageGame = createPage(Detected.tabName, Detected.tabName)
            local pageUniversal = createPage("Universal", "Universal")
            local pageSettings = createPage("Temas & Config", "Temas & Config")
            local pageAdmin = account.isOwner and createPage("Admin (Dono)", "Painel do Dono") or nil

            local pageMain = createPage("Piano", "Piano Studio")
            local pageNatal = createPage("Natal", "Especial de Natal")
            local pageDesenhos = createPage("Desenhos", "Desenhos")
            local pageSad = createPage("Melancólicas", "Melancólicas")
            local pageAnime = createPage("Anime & Jogos", "Anime & Jogos")
            local pageClassic = createPage("Clássicas", "Clássicas")
            local pageLists = createPage("Listas", "Listas")
            local pageCustom = createPage("Custom", "Custom")

            addNav("Portal", Util.Icons.Globe, THEME.Accent, false)
            addNav("Perfil", Util.Icons.User, nil, false)
            addNav(Detected.tabName, Util.Icons.Gamepad, THEME.Success, false)
            if account.isOwner then
                addNav("Admin (Dono)", Util.Icons.Crown, THEME.Warn, false)
            end
            addNav("Piano", Util.Icons.Music, nil, true)
            addNav("Natal", "❄", THEME.Warn, true)
            addNav("Desenhos", Util.Icons.Music, nil, true)
            addNav("Melancólicas", Util.Icons.Music, nil, true)
            addNav("Anime & Jogos", Util.Icons.Music, nil, true)
            addNav("Clássicas", Util.Icons.Music, nil, true)
            addNav("Listas", "≡", nil, true)
            addNav("Custom", "+", nil, true)
            addNav("Universal", Util.Icons.Shield, nil, false)
            addNav("Temas & Config", Util.Icons.Settings, nil, false)

            -- =============================================================
            -- ABA PORTAL DE JOGOS (Estilo GTA-RP / Launcher Fontes Clicáveis)
            -- =============================================================
            do
                local pSearch = Instance.new("TextBox")
                pSearch.Size = UDim2.new(1, 0, 0, 34)
                pSearch.BackgroundColor3 = THEME.Input
                pSearch.PlaceholderText = "Buscar servidor / jogo no catalogo..."
                pSearch.Text = ""
                pSearch.Font = Enum.Font.Gotham
                pSearch.TextSize = 12
                pSearch.TextColor3 = THEME.Text
                pSearch.PlaceholderColor3 = THEME.SubText
                pSearch.ClearTextOnFocus = false
                pSearch.ZIndex = 7
                pSearch.Parent = pagePortal
                Util.corner(pSearch, 6)
                Util.stroke(pSearch, THEME.Border, 1)
                Util.pad(pSearch, 0, 12, 0, 12)

                local pList = Instance.new("Frame")
                pList.Size = UDim2.new(1, 0, 0, 0)
                pList.AutomaticSize = Enum.AutomaticSize.Y
                pList.BackgroundTransparency = 1
                pList.ZIndex = 7
                pList.Parent = pagePortal
                local pLay = Instance.new("UIListLayout")
                pLay.Padding = UDim.new(0, 8)
                pLay.Parent = pList

                local function renderCatalog(q)
                    for _, c in ipairs(pList:GetChildren()) do
                        if c:IsA("Frame") then c:Destroy() end
                    end
                    local ql = (q or ""):lower()
                    for _, item in ipairs(GameDetector.Catalog) do
                        if ql == "" or item.name:lower():find(ql, 1, true) or item.category:lower():find(ql, 1, true) then
                            local isHere = (game.PlaceId == item.placeId) or (Detected.profile == item.id)
                            local card = Instance.new("Frame")
                            card.Size = UDim2.new(1, 0, 0, 74)
                            card.BackgroundColor3 = THEME.Card
                            card.ZIndex = 7
                            card.Parent = pList
                            Util.corner(card, 7)
                            local st = Util.stroke(card, isHere and THEME.Success or THEME.Border, 1)

                            local icon = Instance.new("ImageLabel")
                            icon.Size = UDim2.new(0, 52, 0, 52)
                            icon.Position = UDim2.new(0, 11, 0.5, -26)
                            icon.BackgroundColor3 = THEME.Input
                            icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(item.placeId) .. "&w=150&h=150"
                            icon.ZIndex = 8
                            icon.Parent = card
                            Util.corner(icon, 6)

                            local title = Instance.new("TextLabel")
                            title.Size = UDim2.new(1, -210, 0, 18)
                            title.Position = UDim2.new(0, 74, 0, 11)
                            title.BackgroundTransparency = 1
                            title.Text = item.name .. "   [" .. item.category .. "]"
                            title.Font = Enum.Font.GothamBold
                            title.TextSize = 13
                            title.TextColor3 = THEME.Text
                            title.TextXAlignment = Enum.TextXAlignment.Left
                            title.TextTruncate = Enum.TextTruncate.AtEnd
                            title.ZIndex = 8
                            title.Parent = card

                            local desc = Instance.new("TextLabel")
                            desc.Size = UDim2.new(1, -210, 0, 32)
                            desc.Position = UDim2.new(0, 74, 0, 31)
                            desc.BackgroundTransparency = 1
                            desc.Text = item.features
                            desc.Font = Enum.Font.Gotham
                            desc.TextSize = 11
                            desc.TextColor3 = THEME.SubText
                            desc.TextWrapped = true
                            desc.TextXAlignment = Enum.TextXAlignment.Left
                            desc.TextYAlignment = Enum.TextYAlignment.Top
                            desc.ZIndex = 8
                            desc.Parent = card

                            if item.isPiano then
                                local pHere = Instance.new("TextButton")
                                pHere.Size = UDim2.new(0, 86, 0, 26)
                                pHere.Position = UDim2.new(1, -196, 0.5, -13)
                                pHere.BackgroundColor3 = THEME.Sidebar
                                pHere.Text = pianoVisible and "Ocultar Aqui" or "Abrir Aqui"
                                pHere.Font = Enum.Font.GothamSemibold
                                pHere.TextSize = 11
                                pHere.TextColor3 = THEME.Text
                                pHere.ZIndex = 8
                                pHere.Parent = card
                                Util.corner(pHere, 6)
                                Util.stroke(pHere, THEME.Border, 1)
                                pHere.MouseButton1Click:Connect(function()
                                    setPianoVisible(not pianoVisible)
                                    pHere.Text = pianoVisible and "Ocultar Aqui" or "Abrir Aqui"
                                    if pianoVisible then switchTab("Piano") end
                                end)
                            end

                            local joinB = Instance.new("TextButton")
                            joinB.Size = UDim2.new(0, 94, 0, 30)
                            joinB.Position = UDim2.new(1, -104, 0.5, -15)
                            joinB.BackgroundColor3 = isHere and THEME.Success or THEME.Accent
                            joinB.Text = isHere and "Jogando" or "Conectar >"
                            joinB.Font = Enum.Font.GothamBold
                            joinB.TextSize = 11
                            joinB.TextColor3 = Color3.fromRGB(16, 18, 22)
                            joinB.ZIndex = 8
                            joinB.Parent = card
                            Util.corner(joinB, 6)
                            joinB.MouseButton1Click:Connect(function()
                                if isHere then
                                    switchTab(Detected.tabName)
                                else
                                    universal:joinPlace(item.placeId, item.name)
                                end
                            end)

                            hookTheme(function()
                                card.BackgroundColor3 = THEME.Card
                                st.Color = isHere and THEME.Success or THEME.Border
                                if not isHere then joinB.BackgroundColor3 = THEME.Accent end
                            end)
                        end
                    end
                end

                pSearch:GetPropertyChangedSignal("Text"):Connect(function() renderCatalog(pSearch.Text) end)
                renderCatalog("")
            end

            -- =============================================================
            -- ABA PERFIL
            -- =============================================================
            do
                local lp = Util.Services.Players.LocalPlayer
                local profCard = Instance.new("Frame")
                profCard.Size = UDim2.new(1, 0, 0, 96)
                profCard.BackgroundColor3 = THEME.Card
                profCard.ZIndex = 7
                profCard.Parent = pageProfile
                Util.corner(profCard, 8)
                local pSt = Util.stroke(profCard, THEME.Border, 1)

                local avatar = Instance.new("ImageLabel")
                avatar.Size = UDim2.new(0, 68, 0, 68)
                avatar.Position = UDim2.new(0, 14, 0.5, -34)
                avatar.BackgroundColor3 = THEME.Sidebar
                avatar.ZIndex = 8
                avatar.Parent = profCard
                Util.corner(avatar, 34)
                Util.stroke(avatar, THEME.Accent, 1.5)

                task.spawn(function()
                    pcall(function()
                        local thumb = Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                        if avatar and avatar.Parent then avatar.Image = thumb end
                    end)
                end)

                local pName = Instance.new("TextLabel")
                pName.Size = UDim2.new(1, -110, 0, 22)
                pName.Position = UDim2.new(0, 96, 0, 14)
                pName.BackgroundTransparency = 1
                pName.Text = account.username .. "   [" .. tostring(account.tier) .. "]"
                pName.Font = Enum.Font.GothamBold
                pName.TextSize = 15
                pName.TextColor3 = THEME.Text
                pName.TextXAlignment = Enum.TextXAlignment.Left
                pName.ZIndex = 8
                pName.Parent = profCard

                local pRoblox = Instance.new("TextLabel")
                pRoblox.Size = UDim2.new(1, -110, 0, 16)
                pRoblox.Position = UDim2.new(0, 96, 0, 38)
                pRoblox.BackgroundTransparency = 1
                pRoblox.Text = "Roblox: " .. lp.Name .. "  (ID " .. tostring(lp.UserId) .. ")"
                pRoblox.Font = Enum.Font.Gotham
                pRoblox.TextSize = 11
                pRoblox.TextColor3 = THEME.SubText
                pRoblox.TextXAlignment = Enum.TextXAlignment.Left
                pRoblox.ZIndex = 8
                pRoblox.Parent = profCard

                local pExp = Instance.new("TextLabel")
                pExp.Size = UDim2.new(1, -110, 0, 16)
                pExp.Position = UDim2.new(0, 96, 0, 58)
                pExp.BackgroundTransparency = 1
                pExp.Text = "Validade da Key: " .. Util.formatRemaining(account.expiresAt)
                pExp.Font = Enum.Font.GothamSemibold
                pExp.TextSize = 11
                pExp.TextColor3 = THEME.Accent
                pExp.TextXAlignment = Enum.TextXAlignment.Left
                pExp.ZIndex = 8
                pExp.Parent = profCard

                task.spawn(function()
                    while hubAlive do
                        if pExp and pExp.Parent then
                            pExp.Text = "Validade da Key: " .. Util.formatRemaining(account.expiresAt)
                        end
                        task.wait(1)
                    end
                end)

                hookTheme(function()
                    profCard.BackgroundColor3 = THEME.Card
                    pSt.Color = THEME.Border
                    pExp.TextColor3 = THEME.Accent
                end)

                local rawK = tostring(account.key or "KEYAUTH")
                local maskedKey = (#rawK >= 10) and (rawK:sub(1, 6) .. "****" .. rawK:sub(-4)) or rawK
                UIBuilder.addActionCard(pageProfile, "Licenca Vinculada: " .. maskedKey, "Ativada em: " .. os.date("%d/%m/%Y %H:%M", account.activatedAt or os.time()), account.tier, function() end)
                UIBuilder.addActionCard(pageProfile, "Jogo Detectado: " .. Detected.gameName, "PlaceId: " .. tostring(Detected.placeId) .. "  •  Perfil: " .. Detected.tabName, "Abrir >", function()
                    switchTab(Detected.tabName)
                end)
                if auth.announcement ~= "" then
                    UIBuilder.addActionCard(pageProfile, "Status do Launcher", auth.announcement, "Online", function() end)
                end
            end

            -- =============================================================
            -- ABA DO JOGO DETECTADO (Dinâmica!)
            -- =============================================================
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
                    else
                        UIBuilder.addActionCard(pageGame, "Erro ao carregar modulo", tostring(modFn), "Info", function() end)
                    end
                else
                    UIBuilder.addActionCard(pageGame, "Jogo: " .. Detected.gameName, "Use a aba Universal ou Portal de Jogos", "Portal >", function()
                        switchTab("Portal")
                    end)
                end
            end

            -- =============================================================
            -- ABAS DE PIANO (Só visíveis se for jogo de Piano ou Modo Piano ON)
            -- =============================================================
            do
                local pianoBox = Instance.new("Frame")
                pianoBox.Size = UDim2.new(1, 0, 0, 84)
                pianoBox.BackgroundColor3 = THEME.Sidebar
                pianoBox.ZIndex = 7
                pianoBox.Parent = pageMain
                Util.corner(pianoBox, 6)
                Util.stroke(pianoBox, THEME.Border, 1)
                Util.pad(pianoBox, 6, 6, 6, 6)

                local keysHolder = Instance.new("Frame")
                keysHolder.Size = UDim2.new(1, 0, 1, 0)
                keysHolder.BackgroundTransparency = 1
                keysHolder.ZIndex = 7
                keysHolder.Parent = pianoBox

                local keyVisuals = {}
                local whiteIdx, wWidth = 0, 1 / 36
                for midi = 36, 96 do
                    local info = PianoMod.NoteMapper.midiToKeyInfo(midi)
                    if info and not info.isBlack then
                        local wk = Instance.new("Frame")
                        wk.Size = UDim2.new(wWidth, -1, 1, 0)
                        wk.Position = UDim2.new(whiteIdx * wWidth, 0, 0, 0)
                        wk.BackgroundColor3 = Color3.fromRGB(230, 234, 242)
                        wk.BorderSizePixel = 0
                        wk.ZIndex = 7
                        wk.Parent = keysHolder
                        Util.corner(wk, 2)
                        keyVisuals[midi] = { frame = wk, default = wk.BackgroundColor3 }
                        whiteIdx = whiteIdx + 1
                    elseif info and info.isBlack then
                        local bk = Instance.new("Frame")
                        bk.Size = UDim2.new(wWidth * 0.65, 0, 0.58, 0)
                        bk.Position = UDim2.new((whiteIdx * wWidth) - (wWidth * 0.325), 0, 0, 0)
                        bk.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
                        bk.BorderSizePixel = 0
                        bk.ZIndex = 8
                        bk.Parent = keysHolder
                        Util.corner(bk, 2)
                        keyVisuals[midi] = { frame = bk, default = bk.BackgroundColor3 }
                    end
                end

                engine.onNoteHit = function(keyInfo)
                    local kv = keyVisuals[keyInfo.midi]
                    if kv then kv.frame.BackgroundColor3 = THEME.Accent end
                    for _, bar in ipairs(eqBars) do
                        Util.tween(bar, 0.08, { Size = UDim2.new(0, 3, 0, math.random(8, 22)) })
                    end
                end
                engine.onNoteRelease = function(keyInfo)
                    local kv = keyVisuals[keyInfo.midi]
                    if kv then Util.tween(kv.frame, 0.18, { BackgroundColor3 = kv.default }) end
                end

                UIBuilder.addSlider(pageMain, "Velocidade de Execucao", 0.4, 2.5, 1.0, 0.1, "x", function(v) engine.speed = v end)
                UIBuilder.addSlider(pageMain, "Transposicao de Tom", -12, 12, 0, 1, " st", function(v) engine.transpose = v end)
                UIBuilder.addSlider(pageMain, "Chord Roll (Arpeggiando)", 0, 40, 14, 2, " ms", function(v) engine.chordRollMs = v end)
                UIBuilder.addSlider(pageMain, "Sustain / Legato", 30, 130, 92, 5, "%", function(v) engine.sustainScale = v / 100 end)
                UIBuilder.addSlider(pageMain, "Humanizacao (Rubato)", 0, 24, 6, 2, " ms", function(v) engine.humanizeMs = v end)
            end

            local listPicker = Instance.new("Frame")
            listPicker.Size = UDim2.new(0, 260, 0, 260)
            listPicker.Position = UDim2.new(0.5, -130, 0.5, -130)
            listPicker.BackgroundColor3 = THEME.Bg
            listPicker.Visible = false
            listPicker.ZIndex = 40
            listPicker.Parent = main
            Util.corner(listPicker, 8)
            Util.stroke(listPicker, THEME.Accent, 1.2)
            Util.pad(listPicker, 12, 12, 12, 12)

            local pickerHdr = Instance.new("TextLabel")
            pickerHdr.Size = UDim2.new(1, -28, 0, 22)
            pickerHdr.BackgroundTransparency = 1
            pickerHdr.Text = "Adicionar a Lista"
            pickerHdr.Font = Enum.Font.GothamBold
            pickerHdr.TextSize = 13
            pickerHdr.TextColor3 = THEME.Text
            pickerHdr.TextXAlignment = Enum.TextXAlignment.Left
            pickerHdr.ZIndex = 41
            pickerHdr.Parent = listPicker

            local pickerClose = Instance.new("TextButton")
            pickerClose.Size = UDim2.new(0, 24, 0, 24)
            pickerClose.Position = UDim2.new(1, -24, 0, 0)
            pickerClose.BackgroundColor3 = THEME.Card
            pickerClose.Text = "×"
            pickerClose.Font = Enum.Font.GothamBold
            pickerClose.TextSize = 14
            pickerClose.TextColor3 = THEME.Text
            pickerClose.ZIndex = 41
            pickerClose.Parent = listPicker
            Util.corner(pickerClose, 5)
            pickerClose.MouseButton1Click:Connect(function() listPicker.Visible = false end)

            local pickerList = Instance.new("ScrollingFrame")
            pickerList.Size = UDim2.new(1, 0, 1, -32)
            pickerList.Position = UDim2.new(0, 0, 0, 32)
            pickerList.BackgroundTransparency = 1
            pickerList.ScrollBarThickness = 3
            pickerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
            pickerList.CanvasSize = UDim2.new(0, 0, 0, 0)
            pickerList.ZIndex = 41
            pickerList.Parent = listPicker
            local pLay = Instance.new("UIListLayout")
            pLay.Padding = UDim.new(0, 6)
            pLay.Parent = pickerList

            local refreshPlaylistsUI
            local function openPlaylistPicker(song)
                for _, c in ipairs(pickerList:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                pickerHdr.Text = "Lista: " .. song.title
                for idx, pl in ipairs(playlists.playlists) do
                    local has = playlists:isSongInPlaylist(idx, song.id)
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(1, 0, 0, 32)
                    b.BackgroundColor3 = has and THEME.Accent or THEME.Card
                    b.Text = (has and "[✓] " or "[+] ") .. pl.name
                    b.Font = Enum.Font.GothamMedium
                    b.TextSize = 12
                    b.TextColor3 = has and Color3.fromRGB(16, 18, 22) or THEME.Text
                    b.ZIndex = 42
                    b.Parent = pickerList
                    Util.corner(b, 6)
                    b.MouseButton1Click:Connect(function()
                        local added = playlists:toggleSongInPlaylist(idx, song.id)
                        b.BackgroundColor3 = added and THEME.Accent or THEME.Card
                        b.TextColor3 = added and Color3.fromRGB(16, 18, 22) or THEME.Text
                        b.Text = (added and "[✓] " or "[+] ") .. pl.name
                        if refreshPlaylistsUI then refreshPlaylistsUI() end
                    end)
                end
                listPicker.Visible = true
            end

            local function playSong(song, fromList)
                if not fromList then playlists.activePlaylistIndex = nil end
                engine:play(song)
                nowTitle.Text = song.title
                nowSub.Text = song.artist .. "  •  " .. song.class .. "  •  " .. tostring(song.bpm) .. " BPM"
                notify("Tocando Agora", song.title, "ok")
            end

            local function populateMusicPage(page, className)
                local searchBox = Instance.new("TextBox")
                searchBox.Size = UDim2.new(1, 0, 0, 34)
                searchBox.BackgroundColor3 = THEME.Input
                searchBox.PlaceholderText = "Filtrar em " .. className .. "..."
                searchBox.Text = ""
                searchBox.Font = Enum.Font.Gotham
                searchBox.TextSize = 12
                searchBox.TextColor3 = THEME.Text
                searchBox.PlaceholderColor3 = THEME.SubText
                searchBox.ClearTextOnFocus = false
                searchBox.ZIndex = 7
                searchBox.Parent = page
                Util.corner(searchBox, 6)
                Util.stroke(searchBox, THEME.Border, 1)
                Util.pad(searchBox, 0, 12, 0, 12)

                local listContainer = Instance.new("Frame")
                listContainer.Size = UDim2.new(1, 0, 0, 0)
                listContainer.AutomaticSize = Enum.AutomaticSize.Y
                listContainer.BackgroundTransparency = 1
                listContainer.ZIndex = 7
                listContainer.Parent = page
                local lay = Instance.new("UIListLayout")
                lay.Padding = UDim.new(0, 7)
                lay.Parent = listContainer

                local function render(filter)
                    for _, c in ipairs(listContainer:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    local q = (filter or ""):lower()
                    for _, song in ipairs(SongLibrary.Songs) do
                        if song.class == className and (q == "" or song.title:lower():find(q, 1, true) or song.artist:lower():find(q, 1, true)) then
                            local card = Instance.new("TextButton")
                            card.Size = UDim2.new(1, 0, 0, 56)
                            card.BackgroundColor3 = THEME.Card
                            card.Text = ""
                            card.AutoButtonColor = false
                            card.ZIndex = 7
                            card.Parent = listContainer
                            Util.corner(card, 6)
                            local st = Util.stroke(card, THEME.Border, 1)

                            local t = Instance.new("TextLabel")
                            t.Size = UDim2.new(1, -170, 0, 18)
                            t.Position = UDim2.new(0, 14, 0, 10)
                            t.BackgroundTransparency = 1
                            t.Text = song.title
                            t.Font = Enum.Font.GothamSemibold
                            t.TextSize = 13
                            t.TextColor3 = THEME.Text
                            t.TextXAlignment = Enum.TextXAlignment.Left
                            t.TextTruncate = Enum.TextTruncate.AtEnd
                            t.ZIndex = 7
                            t.Parent = card

                            local sub = Instance.new("TextLabel")
                            sub.Size = UDim2.new(1, -170, 0, 15)
                            sub.Position = UDim2.new(0, 14, 0, 30)
                            sub.BackgroundTransparency = 1
                            sub.Text = song.artist .. "  •  " .. tostring(song.bpm) .. " BPM  •  " .. (song.difficulty or "Piano")
                            sub.Font = Enum.Font.Gotham
                            sub.TextSize = 11
                            sub.TextColor3 = THEME.SubText
                            sub.TextXAlignment = Enum.TextXAlignment.Left
                            sub.ZIndex = 7
                            sub.Parent = card

                            local addListB = Instance.new("TextButton")
                            addListB.Size = UDim2.new(0, 48, 0, 26)
                            addListB.Position = UDim2.new(1, -142, 0.5, -13)
                            addListB.BackgroundColor3 = THEME.Sidebar
                            addListB.Text = "+Lista"
                            addListB.Font = Enum.Font.GothamMedium
                            addListB.TextSize = 11
                            addListB.TextColor3 = THEME.SubText
                            addListB.ZIndex = 8
                            addListB.Parent = card
                            Util.corner(addListB, 5)
                            addListB.MouseButton1Click:Connect(function() openPlaylistPicker(song) end)

                            local queueB = Instance.new("TextButton")
                            queueB.Size = UDim2.new(0, 44, 0, 26)
                            queueB.Position = UDim2.new(1, -88, 0.5, -13)
                            queueB.BackgroundColor3 = THEME.Sidebar
                            queueB.Text = "+Fila"
                            queueB.Font = Enum.Font.GothamMedium
                            queueB.TextSize = 11
                            queueB.TextColor3 = THEME.SubText
                            queueB.ZIndex = 8
                            queueB.Parent = card
                            Util.corner(queueB, 5)
                            queueB.MouseButton1Click:Connect(function()
                                playlists:enqueue(song)
                                notify("Fila", song.title .. " adicionada.", "ok")
                            end)

                            local chev = Instance.new("TextLabel")
                            chev.Size = UDim2.new(0, 22, 0, 22)
                            chev.Position = UDim2.new(1, -34, 0.5, -11)
                            chev.BackgroundTransparency = 1
                            chev.Text = ">"
                            chev.Font = Enum.Font.GothamBold
                            chev.TextSize = 14
                            chev.TextColor3 = THEME.SubText
                            chev.ZIndex = 7
                            chev.Parent = card

                            card.MouseEnter:Connect(function()
                                Util.tween(card, 0.14, { BackgroundColor3 = THEME.CardHover })
                                Util.tween(st, 0.14, { Color = THEME.Accent })
                                Util.tween(chev, 0.14, { TextColor3 = THEME.Accent, Position = UDim2.new(1, -30, 0.5, -11) })
                            end)
                            card.MouseLeave:Connect(function()
                                Util.tween(card, 0.14, { BackgroundColor3 = THEME.Card })
                                Util.tween(st, 0.14, { Color = THEME.Border })
                                Util.tween(chev, 0.14, { TextColor3 = THEME.SubText, Position = UDim2.new(1, -34, 0.5, -11) })
                            end)
                            card.MouseButton1Click:Connect(function() playSong(song) end)
                            hookTheme(function()
                                card.BackgroundColor3 = THEME.Card
                                st.Color = THEME.Border
                            end)
                        end
                    end
                end

                searchBox:GetPropertyChangedSignal("Text"):Connect(function() render(searchBox.Text) end)
                render("")
            end

            populateMusicPage(pageNatal, "Natal")
            populateMusicPage(pageDesenhos, "Desenhos")
            populateMusicPage(pageSad, "Melancólicas")
            populateMusicPage(pageAnime, "Anime & Jogos")
            populateMusicPage(pageClassic, "Clássicas")

            -- ABA LISTAS
            do
                local bar = Instance.new("Frame")
                bar.Size = UDim2.new(1, 0, 0, 36)
                bar.BackgroundTransparency = 1
                bar.ZIndex = 7
                bar.Parent = pageLists

                local newIn = Instance.new("TextBox")
                newIn.Size = UDim2.new(1, -116, 1, 0)
                newIn.BackgroundColor3 = THEME.Input
                newIn.PlaceholderText = "Nome da nova lista..."
                newIn.Text = ""
                newIn.Font = Enum.Font.Gotham
                newIn.TextSize = 12
                newIn.TextColor3 = THEME.Text
                newIn.PlaceholderColor3 = THEME.SubText
                newIn.ZIndex = 7
                newIn.Parent = bar
                Util.corner(newIn, 6)
                Util.stroke(newIn, THEME.Border, 1)
                Util.pad(newIn, 0, 12, 0, 12)

                local addPl = Instance.new("TextButton")
                addPl.Size = UDim2.new(0, 108, 1, 0)
                addPl.Position = UDim2.new(1, -108, 0, 0)
                addPl.BackgroundColor3 = THEME.Accent
                addPl.Text = "Criar Lista"
                addPl.Font = Enum.Font.GothamBold
                addPl.TextSize = 12
                addPl.TextColor3 = Color3.fromRGB(16, 18, 22)
                addPl.ZIndex = 7
                addPl.Parent = bar
                Util.corner(addPl, 6)

                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 0)
                wrap.AutomaticSize = Enum.AutomaticSize.Y
                wrap.BackgroundTransparency = 1
                wrap.ZIndex = 7
                wrap.Parent = pageLists
                local lay = Instance.new("UIListLayout")
                lay.Padding = UDim.new(0, 8)
                lay.Parent = wrap

                refreshPlaylistsUI = function()
                    for _, c in ipairs(wrap:GetChildren()) do
                        if c:IsA("Frame") then c:Destroy() end
                    end
                    for idx, pl in ipairs(playlists.playlists) do
                        local card = Instance.new("Frame")
                        card.Size = UDim2.new(1, 0, 0, 62)
                        card.BackgroundColor3 = THEME.Card
                        card.ZIndex = 7
                        card.Parent = wrap
                        Util.corner(card, 6)
                        Util.stroke(card, THEME.Border, 1)

                        local title = Instance.new("TextLabel")
                        title.Size = UDim2.new(1, -155, 0, 18)
                        title.Position = UDim2.new(0, 14, 0, 10)
                        title.BackgroundTransparency = 1
                        title.Text = pl.name .. "  (" .. #pl.songs .. " musicas)"
                        title.Font = Enum.Font.GothamSemibold
                        title.TextSize = 13
                        title.TextColor3 = THEME.Text
                        title.TextXAlignment = Enum.TextXAlignment.Left
                        title.ZIndex = 7
                        title.Parent = card

                        local names = {}
                        for i = 1, math.min(3, #pl.songs) do
                            local s = playlists:findSongById(pl.songs[i])
                            if s then table.insert(names, s.title) end
                        end

                        local sub = Instance.new("TextLabel")
                        sub.Size = UDim2.new(1, -155, 0, 18)
                        sub.Position = UDim2.new(0, 14, 0, 32)
                        sub.BackgroundTransparency = 1
                        sub.Text = (#names > 0) and table.concat(names, "  •  ") or "Lista vazia"
                        sub.Font = Enum.Font.Gotham
                        sub.TextSize = 11
                        sub.TextColor3 = THEME.SubText
                        sub.TextXAlignment = Enum.TextXAlignment.Left
                        sub.TextTruncate = Enum.TextTruncate.AtEnd
                        sub.ZIndex = 7
                        sub.Parent = card

                        local playB = Instance.new("TextButton")
                        playB.Size = UDim2.new(0, 86, 0, 30)
                        playB.Position = UDim2.new(1, -98, 0.5, -15)
                        playB.BackgroundColor3 = THEME.Accent
                        playB.Text = "Tocar"
                        playB.Font = Enum.Font.GothamBold
                        playB.TextSize = 12
                        playB.TextColor3 = Color3.fromRGB(16, 18, 22)
                        playB.ZIndex = 7
                        playB.Parent = card
                        Util.corner(playB, 6)
                        playB.MouseButton1Click:Connect(function()
                            if #pl.songs == 0 then return end
                            playlists.activePlaylistIndex = idx
                            playlists.activePlaylistCursor = 1
                            local s = playlists:findSongById(pl.songs[1])
                            if s then playSong(s, true) end
                        end)

                        if idx > 1 then
                            local delB = Instance.new("TextButton")
                            delB.Size = UDim2.new(0, 32, 0, 30)
                            delB.Position = UDim2.new(1, -136, 0.5, -15)
                            delB.BackgroundColor3 = THEME.Input
                            delB.Text = "×"
                            delB.Font = Enum.Font.GothamBold
                            delB.TextSize = 14
                            delB.TextColor3 = THEME.Danger
                            delB.ZIndex = 7
                            delB.Parent = card
                            Util.corner(delB, 6)
                            delB.MouseButton1Click:Connect(function()
                                playlists:deletePlaylist(idx)
                                refreshPlaylistsUI()
                            end)
                        end
                    end
                end

                addPl.MouseButton1Click:Connect(function()
                    if playlists:createPlaylist(newIn.Text) then
                        newIn.Text = ""
                        refreshPlaylistsUI()
                        notify("Listas", "Lista criada.", "ok")
                    end
                end)
                refreshPlaylistsUI()
            end

            -- ABA CUSTOM
            do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 34)
                row.BackgroundTransparency = 1
                row.ZIndex = 7
                row.Parent = pageCustom

                local titleIn = Instance.new("TextBox")
                titleIn.Size = UDim2.new(0.68, -4, 1, 0)
                titleIn.BackgroundColor3 = THEME.Input
                titleIn.PlaceholderText = "Titulo da partitura..."
                titleIn.Text = ""
                titleIn.Font = Enum.Font.Gotham
                titleIn.TextSize = 12
                titleIn.TextColor3 = THEME.Text
                titleIn.PlaceholderColor3 = THEME.SubText
                titleIn.ZIndex = 7
                titleIn.Parent = row
                Util.corner(titleIn, 6)
                Util.stroke(titleIn, THEME.Border, 1)
                Util.pad(titleIn, 0, 10, 0, 10)

                local bpmIn = Instance.new("TextBox")
                bpmIn.Size = UDim2.new(0.32, -4, 1, 0)
                bpmIn.Position = UDim2.new(0.68, 4, 0, 0)
                bpmIn.BackgroundColor3 = THEME.Input
                bpmIn.PlaceholderText = "BPM"
                bpmIn.Text = "110"
                bpmIn.Font = Enum.Font.Gotham
                bpmIn.TextSize = 12
                bpmIn.TextColor3 = THEME.Text
                bpmIn.PlaceholderColor3 = THEME.SubText
                bpmIn.ZIndex = 7
                bpmIn.Parent = row
                Util.corner(bpmIn, 6)
                Util.stroke(bpmIn, THEME.Border, 1)
                Util.pad(bpmIn, 0, 10, 0, 10)

                local sheetBox = Instance.new("TextBox")
                sheetBox.Size = UDim2.new(1, 0, 0, 110)
                sheetBox.BackgroundColor3 = THEME.Input
                sheetBox.PlaceholderText = "Cole sua sheet do Virtual Piano ([tuo] a s - [ypd]) ou notacao TempoHub..."
                sheetBox.Text = ""
                sheetBox.Font = Enum.Font.Code
                sheetBox.TextSize = 12
                sheetBox.TextColor3 = THEME.Text
                sheetBox.PlaceholderColor3 = THEME.SubText
                sheetBox.MultiLine = true
                sheetBox.TextWrapped = true
                sheetBox.TextXAlignment = Enum.TextXAlignment.Left
                sheetBox.TextYAlignment = Enum.TextYAlignment.Top
                sheetBox.ClearTextOnFocus = false
                sheetBox.ZIndex = 7
                sheetBox.Parent = pageCustom
                Util.corner(sheetBox, 6)
                Util.stroke(sheetBox, THEME.Border, 1)
                Util.pad(sheetBox, 8, 10, 8, 10)

                local btnRow = Instance.new("Frame")
                btnRow.Size = UDim2.new(1, 0, 0, 34)
                btnRow.BackgroundTransparency = 1
                btnRow.ZIndex = 7
                btnRow.Parent = pageCustom

                local fmt = "vp"
                local fmtBtn = Instance.new("TextButton")
                fmtBtn.Size = UDim2.new(0, 150, 1, 0)
                fmtBtn.BackgroundColor3 = THEME.Card
                fmtBtn.Text = "Formato: VP Sheet"
                fmtBtn.Font = Enum.Font.GothamMedium
                fmtBtn.TextSize = 11
                fmtBtn.TextColor3 = THEME.Text
                fmtBtn.ZIndex = 7
                fmtBtn.Parent = btnRow
                Util.corner(fmtBtn, 6)
                Util.stroke(fmtBtn, THEME.Border, 1)
                fmtBtn.MouseButton1Click:Connect(function()
                    fmt = (fmt == "vp") and "musical" or "vp"
                    fmtBtn.Text = (fmt == "vp") and "Formato: VP Sheet" or "Formato: TempoHub"
                end)

                local savePlay = Instance.new("TextButton")
                savePlay.Size = UDim2.new(1, -158, 1, 0)
                savePlay.Position = UDim2.new(0, 158, 0, 0)
                savePlay.BackgroundColor3 = THEME.Accent
                savePlay.Text = "Salvar e Tocar Partitura"
                savePlay.Font = Enum.Font.GothamBold
                savePlay.TextSize = 12
                savePlay.TextColor3 = Color3.fromRGB(16, 18, 22)
                savePlay.ZIndex = 7
                savePlay.Parent = btnRow
                Util.corner(savePlay, 6)

                local customWrap = Instance.new("Frame")
                customWrap.Size = UDim2.new(1, 0, 0, 0)
                customWrap.AutomaticSize = Enum.AutomaticSize.Y
                customWrap.BackgroundTransparency = 1
                customWrap.ZIndex = 7
                customWrap.Parent = pageCustom
                local cLay = Instance.new("UIListLayout")
                cLay.Padding = UDim.new(0, 6)
                cLay.Parent = customWrap

                local function refreshCustom()
                    for _, c in ipairs(customWrap:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for _, s in ipairs(SongLibrary.Songs) do
                        if s.class == "Custom" then
                            UIBuilder.addActionCard(customWrap, s.title, s.artist .. " • " .. tostring(s.bpm) .. " BPM", "Tocar >", function()
                                playSong(s)
                            end)
                        end
                    end
                end

                savePlay.MouseButton1Click:Connect(function()
                    if sheetBox.Text:gsub("%s+", "") == "" then return end
                    local t = (titleIn.Text ~= "" and titleIn.Text) or ("Custom #" .. tostring(#playlists.customSongs + 1))
                    local s = playlists:addCustomSong(t, account.username, bpmIn.Text, sheetBox.Text, fmt)
                    titleIn.Text = ""
                    sheetBox.Text = ""
                    refreshCustom()
                    playSong(s)
                end)
                refreshCustom()
            end

            -- =============================================================
            -- ABA UNIVERSAL (Movimento, Auto Click, Visual, Servidor)
            -- =============================================================
            do
                UIBuilder.addToggle(pageUniversal, "Auto Clicker Universal (Atalho: F6)", "Clica automaticamente em qualquer jogo", false, function(v)
                    universal:setAutoClick(v)
                end)
                UIBuilder.addSlider(pageUniversal, "Velocidade do Auto Click", 1, 60, 18, 1, " CPS", function(v)
                    universal.autoClickCps = v
                end)
                UIBuilder.addToggle(pageUniversal, "Travar Velocidade (WalkSpeed)", "Mantem a velocidade escolhida", false, function(v) universal.lockSpeed = v end)
                UIBuilder.addSlider(pageUniversal, "Velocidade de Caminhada", 16, 120, 16, 1, "", function(v) universal.walkSpeed = v end)
                UIBuilder.addToggle(pageUniversal, "Travar Forca do Pulo", "Mantem o JumpPower escolhido", false, function(v) universal.lockJump = v end)
                UIBuilder.addSlider(pageUniversal, "Forca do Pulo", 50, 200, 50, 5, "", function(v) universal.jumpPower = v end)
                UIBuilder.addToggle(pageUniversal, "Fly (WASD + Space/Ctrl)", "Voo suave controlado pela camera", false, function(v) universal:setFly(v) end, { premium = true })
                UIBuilder.addSlider(pageUniversal, "Velocidade do Fly", 20, 150, 60, 5, "", function(v) universal.flySpeed = v end, { premium = true })
                UIBuilder.addToggle(pageUniversal, "Pulo Infinito", "Permite pular no ar", false, function(v) universal.infJump = v end)
                UIBuilder.addToggle(pageUniversal, "Noclip", "Atravessa paredes e obstaculos", false, function(v) universal.noclip = v end, { premium = true })
                UIBuilder.addToggle(pageUniversal, "Fullbright", "Remove escuridao e neblina", false, function(v) universal:setFullbright(v) end)
                UIBuilder.addToggle(pageUniversal, "Player ESP", "Destaca todos os jogadores", false, function(v) universal:setPlayerEsp(v) end, { premium = true })
                UIBuilder.addToggle(pageUniversal, "Anti-AFK", "Evita desconexao por ociosidade", true, function(v) universal.antiAfk = v end)
                UIBuilder.addActionCard(pageUniversal, "FPS Boost (Reduzir Lag)", "Desativa sombras e particulas pesadas", "Otimizar >", function() universal:applyFpsBoost() end)
                UIBuilder.addActionCard(pageUniversal, "Rejoin Servidor", "Reconecta na instancia atual", "Rejoin >", function() universal:rejoin() end)
                UIBuilder.addActionCard(pageUniversal, "Server Hop", "Troca para outro servidor publico", "Hop >", function() universal:serverHop() end, { premium = true })
            end

            -- =============================================================
            -- ABA TEMAS, WALLPAPERS & CONFIGURAÇÕES
            -- =============================================================
            do
                UIBuilder.addToggle(pageSettings, "Modo Piano Universal", "Mostra/oculta as abas de Piano e Player mesmo fora de jogos de piano", pianoVisible, function(v)
                    setPianoVisible(v)
                end)

                for _, wpName in ipairs(Themes.Wallpapers) do
                    UIBuilder.addActionCard(pageSettings, "Wallpaper: " .. wpName, "Plano de fundo dinamico do hub", "Usar >", function()
                        currentWallpaper = wpName
                        auth.savedWallpaper = wpName
                        auth:save()
                        refreshWallpaper()
                        notify("Wallpaper", wpName .. " aplicado.", "ok")
                    end)
                end

                local orderedThemes = { "Natal (Christmas)", "Velych Tactical", "Midnight Violet", "Obsidian Gold", "Emerald Cyber" }
                for _, tName in ipairs(orderedThemes) do
                    local preset = Themes.Presets[tName]
                    UIBuilder.addActionCard(pageSettings, "Tema: " .. tName, preset.Banner or "Paleta completa + acento animado", "Aplicar >", function()
                        for k, v in pairs(preset) do THEME[k] = v end
                        if preset.DefaultWallpaper then
                            currentWallpaper = preset.DefaultWallpaper
                            auth.savedWallpaper = currentWallpaper
                        end
                        auth.savedTheme = tName
                        auth:save()
                        for _, fn in ipairs(themeHooks) do pcall(fn) end
                        notify("Tema Aplicado", tName, "ok")
                    end)
                end

                UIBuilder.addActionCard(pageSettings, "Copiar Loadstring do TempoHub", "Copia o comando para seu executor", "Copiar >", function()
                    if setclipboard then
                        pcall(setclipboard, 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/Loader.lua"))()')
                        notify("Clipboard", "Loadstring copiado!", "ok")
                    end
                end)
            end

            -- =============================================================
            -- ABA ADMIN (EXCLUSIVA DO DONO: TELEMETRIA, HWID, JOGADORES, SERVER)
            -- =============================================================
            if pageAdmin and account.isOwner then
                local lp = Util.Services.Players.LocalPlayer

                UIBuilder.addActionCard(pageAdmin, "Status de Dono Ativo", "Todos os recursos Premium liberados • HWID: " .. Util.getHwid():sub(1, 14) .. "...", "OWNER", function()
                    if setclipboard then
                        pcall(setclipboard, Util.getHwid())
                        notify("HWID", "Seu HWID completo foi copiado.", "ok")
                    end
                end)

                UIBuilder.addToggle(pageAdmin, "Simular Usuario Free (Preview)", "Testa como usuarios comuns veem os bloqueios [PREMIUM]", false, function(v)
                    previewFreeMode = v
                    notify("Admin Preview", v and "Simulando modo Free" or "Modo Dono restaurado", "ok")
                end)

                -- Webhook Discord para rastrear quem usa em qualquer jogo/servidor
                local whBox = Instance.new("TextBox")
                whBox.Size = UDim2.new(1, 0, 0, 36)
                whBox.BackgroundColor3 = THEME.Input
                whBox.PlaceholderText = "Cole sua Discord Webhook URL para receber logs de quem usar o Hub..."
                whBox.Text = auth.webhookUrl or ""
                whBox.Font = Enum.Font.Gotham
                whBox.TextSize = 11
                whBox.TextColor3 = THEME.Text
                whBox.PlaceholderColor3 = THEME.SubText
                whBox.ClearTextOnFocus = false
                whBox.ZIndex = 7
                whBox.Parent = pageAdmin
                Util.corner(whBox, 6)
                Util.stroke(whBox, THEME.Border, 1.2)
                Util.pad(whBox, 0, 12, 0, 12)

                UIBuilder.addActionCard(pageAdmin, "Salvar & Testar Discord Webhook", "Envia um log de teste com Nick, Jogo, PlaceId, JobId e HWID", "Testar >", function()
                    auth.webhookUrl = whBox.Text
                    auth:save()
                    task.spawn(function()
                        local ok = auth:sendTelemetry("Teste Admin Webhook", account, Detected, "Webhook configurada pelo Dono.")
                        notify("Webhook", ok and "Log enviado para seu Discord!" or "Informe uma Webhook valida.", ok and "ok" or "err")
                    end)
                end)

                -- Entrar no servidor de um jogador via PlaceId + JobId
                local srvRow = Instance.new("Frame")
                srvRow.Size = UDim2.new(1, 0, 0, 36)
                srvRow.BackgroundTransparency = 1
                srvRow.ZIndex = 7
                srvRow.Parent = pageAdmin

                local pidIn = Instance.new("TextBox")
                pidIn.Size = UDim2.new(0.35, -4, 1, 0)
                pidIn.BackgroundColor3 = THEME.Input
                pidIn.PlaceholderText = "PlaceId"
                pidIn.Text = tostring(game.PlaceId)
                pidIn.Font = Enum.Font.Gotham
                pidIn.TextSize = 11
                pidIn.TextColor3 = THEME.Text
                pidIn.PlaceholderColor3 = THEME.SubText
                pidIn.ZIndex = 7
                pidIn.Parent = srvRow
                Util.corner(pidIn, 6)
                Util.stroke(pidIn, THEME.Border, 1.2)
                Util.pad(pidIn, 0, 8, 0, 8)

                local jidIn = Instance.new("TextBox")
                jidIn.Size = UDim2.new(0.65, -4, 1, 0)
                jidIn.Position = UDim2.new(0.35, 4, 0, 0)
                jidIn.BackgroundColor3 = THEME.Input
                jidIn.PlaceholderText = "Cole o JobId do servidor (do log no Discord)..."
                jidIn.Text = ""
                jidIn.Font = Enum.Font.Gotham
                jidIn.TextSize = 11
                jidIn.TextColor3 = THEME.Text
                jidIn.PlaceholderColor3 = THEME.SubText
                jidIn.ZIndex = 7
                jidIn.Parent = srvRow
                Util.corner(jidIn, 6)
                Util.stroke(jidIn, THEME.Border, 1.2)
                Util.pad(jidIn, 0, 8, 0, 8)

                UIBuilder.addActionCard(pageAdmin, "Entrar na Instancia (Join Server)", "Teleporta voce direto para o servidor (PlaceId + JobId) acima", "Entrar >", function()
                    local pid = tonumber(pidIn.Text)
                    local jid = (jidIn.Text or ""):gsub("%s+", "")
                    if pid and jid ~= "" and Util.Services.TeleportService then
                        notify("Admin Teleport", "Conectando ao servidor alvo...", "ok")
                        pcall(function()
                            Util.Services.TeleportService:TeleportToPlaceInstance(pid, jid, lp)
                        end)
                    else
                        notify("Admin Teleport", "Preencha PlaceId e JobId validos.", "warn")
                    end
                end)

                -- Scanner de Jogadores no Servidor Atual (TP + Espectar)
                local playersWrap = Instance.new("Frame")
                playersWrap.Size = UDim2.new(1, 0, 0, 0)
                playersWrap.AutomaticSize = Enum.AutomaticSize.Y
                playersWrap.BackgroundTransparency = 1
                playersWrap.ZIndex = 7
                playersWrap.Parent = pageAdmin
                local plLay = Instance.new("UIListLayout")
                plLay.Padding = UDim.new(0, 6)
                plLay.Parent = playersWrap

                local function refreshServerPlayers()
                    for _, c in ipairs(playersWrap:GetChildren()) do
                        if c:IsA("Frame") then c:Destroy() end
                    end
                    for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                        local card = Instance.new("Frame")
                        card.Size = UDim2.new(1, 0, 0, 46)
                        card.BackgroundColor3 = THEME.Card
                        card.ZIndex = 7
                        card.Parent = playersWrap
                        Util.corner(card, 6)
                        Util.stroke(card, THEME.Border, 1)

                        local infoL = Instance.new("TextLabel")
                        infoL.Size = UDim2.new(1, -155, 1, 0)
                        infoL.Position = UDim2.new(0, 12, 0, 0)
                        infoL.BackgroundTransparency = 1
                        infoL.Text = plr.Name .. " (ID " .. tostring(plr.UserId) .. ") • " .. tostring(plr.AccountAge) .. "d"
                        infoL.Font = Enum.Font.GothamMedium
                        infoL.TextSize = 11
                        infoL.TextColor3 = (plr == lp) and THEME.Accent or THEME.Text
                        infoL.TextXAlignment = Enum.TextXAlignment.Left
                        infoL.TextTruncate = Enum.TextTruncate.AtEnd
                        infoL.ZIndex = 7
                        infoL.Parent = card

                        local specB = Instance.new("TextButton")
                        specB.Size = UDim2.new(0, 66, 0, 26)
                        specB.Position = UDim2.new(1, -142, 0.5, -13)
                        specB.BackgroundColor3 = THEME.Sidebar
                        specB.Text = "Espectar"
                        specB.Font = Enum.Font.GothamMedium
                        specB.TextSize = 10
                        specB.TextColor3 = THEME.Text
                        specB.ZIndex = 8
                        specB.Parent = card
                        Util.corner(specB, 5)
                        specB.MouseButton1Click:Connect(function()
                            local cam = workspace.CurrentCamera
                            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                            if cam and hum then cam.CameraSubject = hum end
                        end)

                        local tpB = Instance.new("TextButton")
                        tpB.Size = UDim2.new(0, 60, 0, 26)
                        tpB.Position = UDim2.new(1, -70, 0.5, -13)
                        tpB.BackgroundColor3 = THEME.Accent
                        tpB.Text = "TP"
                        tpB.Font = Enum.Font.GothamBold
                        tpB.TextSize = 10
                        tpB.TextColor3 = Color3.fromRGB(16, 18, 22)
                        tpB.ZIndex = 8
                        tpB.Parent = card
                        Util.corner(tpB, 5)
                        tpB.MouseButton1Click:Connect(function()
                            local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                            if hrp then universal:teleportTo(hrp.Position + Vector3.new(0, 3, 0)) end
                        end)
                    end
                end

                UIBuilder.addActionCard(pageAdmin, "Atualizar Jogadores do Servidor", "Lista players da instancia atual + TP / Espectar", "Atualizar >", refreshServerPlayers)
                UIBuilder.addActionCard(pageAdmin, "Restaurar Camera no Meu Personagem", "Sai do modo espectar", "Voltar >", function()
                    local cam = workspace.CurrentCamera
                    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                    if cam and hum then cam.CameraSubject = hum end
                end)

                refreshServerPlayers()

                -- Logs recentes de Sessão & WRAD/HWID
                for i = 1, math.min(6, #auth.securityLogs) do
                    local lg = auth.securityLogs[i]
                    UIBuilder.addActionCard(pageAdmin, "[" .. tostring(lg.time) .. "] " .. tostring(lg.event), tostring(lg.detail), "Log", function() end)
                end
            end

            -- =============================================================
            -- EVENTOS PLAYER & JANELA
            -- =============================================================
            local function fmtTime(sec)
                sec = math.max(0, math.floor(sec + 0.5))
                return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
            end

            engine.onProgress = function(elapsed, total)
                local r = (total > 0) and math.clamp(elapsed / total, 0, 1) or 0
                progFill.Size = UDim2.new(r, 0, 1, 0)
                timeLbl.Text = fmtTime(elapsed) .. " / " .. fmtTime(total)
            end

            engine.onStateChanged = function()
                dPlay.Text = (engine.isPlaying and not engine.isPaused) and "Pause" or "Play"
                if not engine.isPlaying or engine.isPaused then
                    for _, bar in ipairs(eqBars) do Util.tween(bar, 0.16, { Size = UDim2.new(0, 3, 0, 5) }) end
                end
            end

            local function playNext()
                local q = playlists:popQueue()
                if q then playSong(q, playlists.activePlaylistIndex ~= nil) return end
                if playlists.activePlaylistIndex then
                    local pl = playlists.playlists[playlists.activePlaylistIndex]
                    if pl and #pl.songs > 0 then
                        playlists.activePlaylistCursor = playlists.activePlaylistCursor + 1
                        if playlists.activePlaylistCursor > #pl.songs then
                            if engine.loopMode == "list" then playlists.activePlaylistCursor = 1
                            else playlists.activePlaylistIndex = nil return end
                        end
                        local ns = playlists:findSongById(pl.songs[playlists.activePlaylistCursor])
                        if ns then playSong(ns, true) end
                    end
                elseif engine.loopMode == "song" and engine.currentSong then
                    engine:play(engine.currentSong)
                end
            end

            engine.onSongFinished = function()
                if engine.loopMode == "song" and engine.currentSong then
                    engine:play(engine.currentSong)
                else
                    playNext()
                end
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
                if engine.loopMode == "none" then
                    engine.loopMode = "song"
                    dLoop.Text = "Loop: 1x"
                elseif engine.loopMode == "song" then
                    engine.loopMode = "list"
                    dLoop.Text = "Loop: All"
                else
                    engine.loopMode = "none"
                    dLoop.Text = "Loop: Off"
                end
            end)

            progBg.MouseButton1Down:Connect(function(x)
                local w = progBg.AbsoluteSize.X
                if w > 0 then engine:seekPercent((x - progBg.AbsolutePosition.X) / w) end
            end)

            btnMin.MouseButton1Click:Connect(function()
                isMinimized = not isMinimized
                body.Visible = not isMinimized
                dock.Visible = (not isMinimized) and pianoVisible
                local targetSize = isMinimized and UDim2.new(0, 350, 0, 42) or (isExpanded and EXPANDED_SIZE or NORMAL_SIZE)
                Util.tween(main, 0.22, { Size = targetSize })
            end)

            btnMax.MouseButton1Click:Connect(function()
                if isMinimized then
                    isMinimized = false
                    body.Visible = true
                    dock.Visible = pianoVisible
                end
                isExpanded = not isExpanded
                Util.tween(main, 0.24, { Size = isExpanded and EXPANDED_SIZE or NORMAL_SIZE })
            end)

            local keyConn
            local function fullCleanup()
                hubAlive = false
                if keyConn then keyConn:Disconnect() keyConn = nil end
                engine:stop()
                universal:destroy()
                for _, fn in ipairs(gameCleanup) do pcall(fn) end
                if screenGui and screenGui.Parent then screenGui:Destroy() end
            end

            btnClose.MouseButton1Click:Connect(function()
                local tw = Util.tween(main, 0.2, { BackgroundTransparency = 1, Size = UDim2.new(0, 660, 0, 400) })
                if tw then tw.Completed:Wait() end
                fullCleanup()
            end)

            keyConn = Util.Services.UserInputService.InputBegan:Connect(function(inp, gp)
                if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
                    main.Visible = not main.Visible
                end
            end)

            local env = (getgenv and getgenv()) or _G
            env.TempoHubCleanup = fullCleanup

            task.spawn(function()
                while hubAlive do
                    task.wait(120)
                    if not hubAlive then break end
                    local valid, reason = auth:verifyActiveSession()
                    if not valid then
                        notify("Licenca", tostring(reason), "err")
                        task.wait(1.6)
                        fullCleanup()
                        break
                    end
                end
            end)

            -- Abre direto na aba mais útil do contexto!
            if Detected.isPiano then
                switchTab("Piano")
            elseif Detected.profile ~= "UNIVERSAL" then
                switchTab(Detected.tabName)
            else
                switchTab("Portal")
            end

            notify("Velych // TempoHub", "Bem-vindo, " .. account.username .. " • " .. Detected.badge, "ok")
        end

        showAuth()
    end

    return HubUI
end
