return function(ctx)
    local Util = ctx.Util
    local Themes = ctx.Themes
    local Auth = ctx.Auth
    local Detected = ctx.Detected
    local PianoMod = ctx.PianoMod
    local SongLibrary = ctx.SongLibrary
    local PlaylistMgr = ctx.PlaylistMgr
    local UniversalMod = ctx.UniversalMod
    local ImportFn = ctx.ImportFn

    local HubUI = {}

    local function createBaseScreen()
        local sg = Instance.new("ScreenGui")
        sg.Name = "TempoHub_V2"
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

    function HubUI.start()
        local screenGui = createBaseScreen()
        local auth = Auth.new()

        local themeName = (auth.savedTheme and Themes.Presets[auth.savedTheme]) and auth.savedTheme or Themes.getDefault().Name
        local THEME = {}
        for k, v in pairs(Themes.Presets[themeName]) do THEME[k] = v end

        -- Toast Notifications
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
            card.BackgroundTransparency = 0.05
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

        local launchMainHub -- forward

        -- =================================================================
        -- TELA DE AUTENTICAÇÃO (LOGIN + REGISTRO COM EXPIRAÇÃO)
        -- =================================================================
        local function showAuth()
            local authCard = Instance.new("Frame")
            authCard.Size = UDim2.new(0, 390, 0, 366)
            authCard.Position = UDim2.new(0.5, -195, 0.5, -183)
            authCard.BackgroundColor3 = THEME.Bg
            authCard.BackgroundTransparency = 1
            authCard.Active = true
            authCard.Parent = screenGui
            Util.corner(authCard, 10)
            Util.stroke(authCard, THEME.Border, 1.2)
            makeDraggable(authCard, authCard)

            local closeB = Instance.new("TextButton")
            closeB.Size = UDim2.new(0, 28, 0, 28)
            closeB.Position = UDim2.new(1, -36, 0, 10)
            closeB.BackgroundTransparency = 1
            closeB.Text = "×"
            closeB.Font = Enum.Font.Gotham
            closeB.TextSize = 18
            closeB.TextColor3 = THEME.SubText
            closeB.Parent = authCard
            closeB.MouseButton1Click:Connect(function() screenGui:Destroy() end)

            local brand = Instance.new("TextLabel")
            brand.Size = UDim2.new(1, -60, 0, 24)
            brand.Position = UDim2.new(0, 24, 0, 18)
            brand.BackgroundTransparency = 1
            brand.Text = "TempoHub v2"
            brand.Font = Enum.Font.GothamBold
            brand.TextSize = 19
            brand.TextColor3 = THEME.Text
            brand.TextXAlignment = Enum.TextXAlignment.Left
            brand.Parent = authCard

            local sub = Instance.new("TextLabel")
            sub.Size = UDim2.new(1, -48, 0, 16)
            sub.Position = UDim2.new(0, 24, 0, 42)
            sub.BackgroundTransparency = 1
            sub.Text = THEME.Banner or ("Detectado: " .. Detected.badge)
            sub.Font = Enum.Font.Gotham
            sub.TextSize = 11
            sub.TextColor3 = THEME.SubText
            sub.TextXAlignment = Enum.TextXAlignment.Left
            sub.Parent = authCard

            local seg = Instance.new("Frame")
            seg.Size = UDim2.new(1, -48, 0, 34)
            seg.Position = UDim2.new(0, 24, 0, 72)
            seg.BackgroundColor3 = THEME.Sidebar
            seg.Parent = authCard
            Util.corner(seg, 7)
            Util.stroke(seg, THEME.Border, 1)

            local segPill = Instance.new("Frame")
            segPill.Size = UDim2.new(0.5, -4, 1, -6)
            segPill.Position = UDim2.new(0, 3, 0, 3)
            segPill.BackgroundColor3 = THEME.Card
            segPill.ZIndex = 2
            segPill.Parent = seg
            Util.corner(segPill, 5)

            local tabLogin = Instance.new("TextButton")
            tabLogin.Size = UDim2.new(0.5, 0, 1, 0)
            tabLogin.BackgroundTransparency = 1
            tabLogin.Text = "Entrar"
            tabLogin.Font = Enum.Font.GothamSemibold
            tabLogin.TextSize = 12
            tabLogin.TextColor3 = THEME.Text
            tabLogin.ZIndex = 3
            tabLogin.Parent = seg

            local tabReg = Instance.new("TextButton")
            tabReg.Size = UDim2.new(0.5, 0, 1, 0)
            tabReg.Position = UDim2.new(0.5, 0, 0, 0)
            tabReg.BackgroundTransparency = 1
            tabReg.Text = "Registrar (1º Acesso)"
            tabReg.Font = Enum.Font.GothamSemibold
            tabReg.TextSize = 12
            tabReg.TextColor3 = THEME.SubText
            tabReg.ZIndex = 3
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
                box.Parent = authCard
                Util.corner(box, 6)
                local st = Util.stroke(box, THEME.Border, 1)
                Util.pad(box, 0, 12, 0, 12)
                box.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent }) end)
                box.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = THEME.Border }) end)
                return box
            end

            local userIn = makeInput("Usuario", 122)
            if auth.lastUser ~= "" then userIn.Text = auth.lastUser end
            local passIn = makeInput("Senha", 168)
            local keyIn = makeInput("Key de Ativacao (KeyAuth)", 214)

            local statusLbl = Instance.new("TextLabel")
            statusLbl.Size = UDim2.new(1, -48, 0, 18)
            statusLbl.Position = UDim2.new(0, 24, 0, 258)
            statusLbl.BackgroundTransparency = 1
            statusLbl.Text = ""
            statusLbl.Font = Enum.Font.GothamMedium
            statusLbl.TextSize = 11
            statusLbl.TextColor3 = THEME.Danger
            statusLbl.TextXAlignment = Enum.TextXAlignment.Left
            statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
            statusLbl.Parent = authCard

            local submitBtn = Instance.new("TextButton")
            submitBtn.Size = UDim2.new(1, -48, 0, 40)
            submitBtn.Position = UDim2.new(0, 24, 1, -58)
            submitBtn.BackgroundColor3 = THEME.Accent
            submitBtn.Text = "Entrar"
            submitBtn.Font = Enum.Font.GothamBold
            submitBtn.TextSize = 13
            submitBtn.TextColor3 = Color3.fromRGB(16, 18, 22)
            submitBtn.Parent = authCard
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
                    submitBtn.Text = "Entrar na Conta"
                    Util.tween(authCard, 0.22, { Size = UDim2.new(0, 390, 0, 318), Position = UDim2.new(0.5, -195, 0.5, -159) })
                    Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 24, 0, 214) })
                else
                    Util.tween(segPill, 0.2, { Position = UDim2.new(0.5, 1, 0, 3) })
                    tabLogin.TextColor3 = THEME.SubText
                    tabReg.TextColor3 = THEME.Text
                    keyIn.Visible = true
                    submitBtn.Text = "Registrar e Ativar Key"
                    Util.tween(authCard, 0.22, { Size = UDim2.new(0, 390, 0, 366), Position = UDim2.new(0.5, -195, 0.5, -183) })
                    Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 24, 0, 258) })
                end
            end

            tabLogin.MouseButton1Click:Connect(function() setMode("login") end)
            tabReg.MouseButton1Click:Connect(function() setMode("register") end)
            setMode(mode)
            Util.tween(authCard, 0.26, { BackgroundTransparency = 0.05 })

            local busy = false
            submitBtn.MouseButton1Click:Connect(function()
                if busy then return end
                busy = true
                statusLbl.TextColor3 = THEME.Accent
                statusLbl.Text = "Validando licenca e perfil..."
                submitBtn.Text = "Aguarde..."

                task.spawn(function()
                    local ok, res
                    if mode == "login" then
                        ok, res = auth:login(userIn.Text, passIn.Text)
                    else
                        ok, res = auth:register(userIn.Text, passIn.Text, keyIn.Text)
                    end

                    if ok then
                        passIn.Text = ""
                        keyIn.Text = ""
                        statusLbl.TextColor3 = THEME.Success
                        statusLbl.Text = "Bem-vindo, " .. res.username .. "!"
                        Util.tween(authCard, 0.24, { BackgroundTransparency = 1, Size = UDim2.new(0, 340, 0, 280) })
                        task.delay(0.24, function()
                            if authCard and authCard.Parent then authCard:Destroy() end
                            launchMainHub(res)
                        end)
                    else
                        busy = false
                        submitBtn.Text = (mode == "login") and "Entrar na Conta" or "Registrar e Ativar Key"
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
        -- HUB PRINCIPAL MODULAR
        -- =================================================================
        launchMainHub = function(account)
            local engine = PianoMod.PianoEngine.new()
            local playlists = PlaylistMgr.new()
            local universal = UniversalMod.new()
            universal:setNotify(notify)
            local gameCleanup = {}
            local hubAlive = true

            local NORMAL_SIZE = UDim2.new(0, 760, 0, 495)
            local EXPANDED_SIZE = UDim2.new(0, 900, 0, 580)
            local isExpanded, isMinimized = false, false

            local main = Instance.new("Frame")
            main.Size = UDim2.new(0, 710, 0, 450)
            main.Position = UDim2.new(0.5, -380, 0.5, -248)
            main.BackgroundColor3 = THEME.Bg
            main.BackgroundTransparency = 1
            main.ClipsDescendants = true
            main.Active = true
            main.Parent = screenGui
            Util.corner(main, 10)
            local mainStroke = Util.stroke(main, THEME.Border, 1.2)
            Util.tween(main, 0.28, { Size = NORMAL_SIZE, BackgroundTransparency = 0.05 })

            -- Camada de Neve Animada (para o tema de Natal!)
            local snowLayer = Instance.new("Frame")
            snowLayer.Size = UDim2.new(1, 0, 1, 0)
            snowLayer.BackgroundTransparency = 1
            snowLayer.ClipsDescendants = true
            snowLayer.ZIndex = 2
            snowLayer.Visible = (THEME.Snow == true)
            snowLayer.Parent = main

            task.spawn(function()
                while hubAlive do
                    if snowLayer.Visible and main.Visible and not isMinimized then
                        local flake = Instance.new("Frame")
                        local sz = math.random(2, 5)
                        local startX = math.random(5, 95) / 100
                        flake.Size = UDim2.new(0, sz, 0, sz)
                        flake.Position = UDim2.new(startX, 0, 0, -10)
                        flake.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
                        flake.BackgroundTransparency = math.random(25, 55) / 100
                        flake.BorderSizePixel = 0
                        flake.ZIndex = 2
                        flake.Parent = snowLayer
                        Util.corner(flake, sz)

                        local drift = math.random(-35, 35)
                        local dur = math.random(35, 65) / 10
                        local tw = Util.tween(flake, dur, {
                            Position = UDim2.new(startX, drift, 1, 14),
                            BackgroundTransparency = 1
                        }, Enum.EasingStyle.Linear)
                        task.delay(dur + 0.1, function()
                            if flake and flake.Parent then flake:Destroy() end
                        end)
                    end
                    task.wait(0.22)
                end
            end)

            -- Topbar
            local topbar = Instance.new("Frame")
            topbar.Size = UDim2.new(1, 0, 0, 42)
            topbar.BackgroundColor3 = THEME.Sidebar
            topbar.BackgroundTransparency = 0.08
            topbar.BorderSizePixel = 0
            topbar.ZIndex = 5
            topbar.Parent = main
            makeDraggable(topbar, main)

            local topLine = Instance.new("Frame")
            topLine.Size = UDim2.new(1, 0, 0, 1)
            topLine.Position = UDim2.new(0, 0, 1, -1)
            topLine.BackgroundColor3 = THEME.Border
            topLine.BorderSizePixel = 0
            topLine.ZIndex = 5
            topLine.Parent = topbar

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -145, 1, 0)
            titleLbl.Position = UDim2.new(0, 16, 0, 0)
            titleLbl.BackgroundTransparency = 1
            titleLbl.RichText = true
            titleLbl.Text = string.format("TempoHub  <font color='#8E93A2'>•  %s  •  %s</font>", Detected.badge, account.tier)
            titleLbl.Font = Enum.Font.GothamMedium
            titleLbl.TextSize = 13
            titleLbl.TextColor3 = THEME.Text
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.ZIndex = 6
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
                b.ZIndex = 6
                b.Parent = topbar
                Util.corner(b, 5)
                b.MouseEnter:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = isClose and 0.15 or 0.4, TextColor3 = THEME.Text }) end)
                b.MouseLeave:Connect(function() Util.tween(b, 0.12, { BackgroundTransparency = 1, TextColor3 = THEME.SubText }) end)
                return b
            end

            local btnMin = makeWinBtn("—", -114, false)
            local btnMax = makeWinBtn("□", -76, false)
            local btnClose = makeWinBtn("×", -38, true)

            -- Corpo + Sidebar + Content + Dock
            local body = Instance.new("Frame")
            body.Size = UDim2.new(1, 0, 1, -102)
            body.Position = UDim2.new(0, 0, 0, 42)
            body.BackgroundTransparency = 1
            body.ZIndex = 4
            body.Parent = main

            local sidebar = Instance.new("ScrollingFrame")
            sidebar.Size = UDim2.new(0, 182, 1, 0)
            sidebar.BackgroundColor3 = THEME.Sidebar
            sidebar.BackgroundTransparency = 0.22
            sidebar.BorderSizePixel = 0
            sidebar.ScrollBarThickness = 2
            sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
            sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
            sidebar.ZIndex = 5
            sidebar.Parent = body
            Util.pad(sidebar, 10, 8, 10, 8)

            local sideDivider = Instance.new("Frame")
            sideDivider.Size = UDim2.new(0, 1, 1, 0)
            sideDivider.Position = UDim2.new(0, 182, 0, 0)
            sideDivider.BackgroundColor3 = THEME.Border
            sideDivider.BorderSizePixel = 0
            sideDivider.ZIndex = 5
            sideDivider.Parent = body

            local sideList = Instance.new("Frame")
            sideList.Size = UDim2.new(1, 0, 0, 0)
            sideList.AutomaticSize = Enum.AutomaticSize.Y
            sideList.BackgroundTransparency = 1
            sideList.ZIndex = 6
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
            contentArea.Size = UDim2.new(1, -183, 1, 0)
            contentArea.Position = UDim2.new(0, 183, 0, 0)
            contentArea.BackgroundTransparency = 1
            contentArea.ClipsDescendants = true
            contentArea.ZIndex = 5
            contentArea.Parent = body

            -- Dock Inferior
            local dock = Instance.new("Frame")
            dock.Size = UDim2.new(1, 0, 0, 60)
            dock.Position = UDim2.new(0, 0, 1, -60)
            dock.BackgroundColor3 = THEME.Sidebar
            dock.BackgroundTransparency = 0.08
            dock.BorderSizePixel = 0
            dock.ZIndex = 5
            dock.Parent = main

            local dockLine = Instance.new("Frame")
            dockLine.Size = UDim2.new(1, 0, 0, 1)
            dockLine.BackgroundColor3 = THEME.Border
            dockLine.BorderSizePixel = 0
            dockLine.ZIndex = 5
            dockLine.Parent = dock

            local eqFrame = Instance.new("Frame")
            eqFrame.Size = UDim2.new(0, 20, 0, 22)
            eqFrame.Position = UDim2.new(0, 14, 0, 13)
            eqFrame.BackgroundTransparency = 1
            eqFrame.ZIndex = 6
            eqFrame.Parent = dock

            local eqBars = {}
            for i = 1, 4 do
                local bar = Instance.new("Frame")
                bar.Size = UDim2.new(0, 3, 0, 6)
                bar.AnchorPoint = Vector2.new(0, 1)
                bar.Position = UDim2.new(0, (i - 1) * 5, 1, 0)
                bar.BackgroundColor3 = THEME.Accent
                bar.BorderSizePixel = 0
                bar.ZIndex = 6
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
            nowTitle.ZIndex = 6
            nowTitle.Parent = dock

            local nowSub = Instance.new("TextLabel")
            nowSub.Size = UDim2.new(0, 240, 0, 15)
            nowSub.Position = UDim2.new(0, 42, 0, 26)
            nowSub.BackgroundTransparency = 1
            nowSub.Text = "Escolha uma musica ou modulo do jogo"
            nowSub.Font = Enum.Font.Gotham
            nowSub.TextSize = 10
            nowSub.TextColor3 = THEME.SubText
            nowSub.TextXAlignment = Enum.TextXAlignment.Left
            nowSub.TextTruncate = Enum.TextTruncate.AtEnd
            nowSub.ZIndex = 6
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
                b.ZIndex = 6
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
            timeLbl.ZIndex = 6
            timeLbl.Parent = dock

            local progBg = Instance.new("TextButton")
            progBg.Size = UDim2.new(1, -28, 0, 5)
            progBg.Position = UDim2.new(0, 14, 1, -10)
            progBg.BackgroundColor3 = THEME.Card
            progBg.Text = ""
            progBg.AutoButtonColor = false
            progBg.ZIndex = 6
            progBg.Parent = dock
            Util.corner(progBg, 3)

            local progFill = Instance.new("Frame")
            progFill.Size = UDim2.new(0, 0, 1, 0)
            progFill.BackgroundColor3 = THEME.Accent
            progFill.BorderSizePixel = 0
            progFill.ZIndex = 6
            progFill.Parent = progBg
            Util.corner(progFill, 3)

            -- Registro de objetos para troca de tema em tempo real!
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
                progFill.BackgroundColor3 = THEME.Accent
                dPlay.BackgroundColor3 = THEME.Accent
                for _, b in ipairs(eqBars) do b.BackgroundColor3 = THEME.Accent end
                snowLayer.Visible = (THEME.Snow == true)
            end)

            -- Builder UI exportado para módulos de jogos
            local pages, navButtons = {}, {}
            local currentTab = nil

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
                p.ZIndex = 6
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
                hdr.ZIndex = 6
                hdr.Parent = p

                pages[name] = p
                return p
            end

            local function switchTab(name)
                if currentTab == name then return end
                currentTab = name
                for k, page in pairs(pages) do
                    if k == name then
                        page.Visible = true
                        page.Position = UDim2.new(0, 14, 0, 0)
                        Util.tween(page, 0.22, { Position = UDim2.new(0, 0, 0, 0) })
                    else
                        page.Visible = false
                    end
                end
                for k, btn in pairs(navButtons) do
                    local active = (k == name)
                    Util.tween(btn.frame, 0.16, { BackgroundTransparency = active and 0.15 or 1 })
                    btn.label.TextColor3 = active and THEME.Text or THEME.SubText
                    btn.icon.TextColor3 = active and THEME.Accent or THEME.SubText
                    if active then
                        local relY = btn.frame.AbsolutePosition.Y - sideList.AbsolutePosition.Y + 8
                        Util.tween(activePill, 0.22, { Position = UDim2.new(0, 2, 0, math.max(8, relY)) })
                    end
                end
            end

            local function addNav(name, iconChar, dotColor)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 34)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 1
                b.Text = ""
                b.AutoButtonColor = false
                b.ZIndex = 7
                b.Parent = sideList
                Util.corner(b, 6)

                local ic = Instance.new("TextLabel")
                ic.Size = UDim2.new(0, 22, 1, 0)
                ic.Position = UDim2.new(0, 10, 0, 0)
                ic.BackgroundTransparency = 1
                ic.Text = iconChar
                ic.Font = Enum.Font.GothamBold
                ic.TextSize = 13
                ic.TextColor3 = THEME.SubText
                ic.ZIndex = 7
                ic.Parent = b

                local lb = Instance.new("TextLabel")
                lb.Size = UDim2.new(1, -42, 1, 0)
                lb.Position = UDim2.new(0, 34, 0, 0)
                lb.BackgroundTransparency = 1
                lb.Text = name
                lb.Font = Enum.Font.GothamMedium
                lb.TextSize = 12
                lb.TextColor3 = THEME.SubText
                lb.TextXAlignment = Enum.TextXAlignment.Left
                lb.TextTruncate = Enum.TextTruncate.AtEnd
                lb.ZIndex = 7
                lb.Parent = b

                if dotColor then
                    local dot = Instance.new("Frame")
                    dot.Size = UDim2.new(0, 6, 0, 6)
                    dot.Position = UDim2.new(1, -12, 0.5, -3)
                    dot.BackgroundColor3 = dotColor
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 7
                    dot.Parent = b
                    Util.corner(dot, 3)
                end

                b.MouseEnter:Connect(function()
                    if currentTab ~= name then Util.tween(b, 0.12, { BackgroundTransparency = 0.55 }) end
                end)
                b.MouseLeave:Connect(function()
                    if currentTab ~= name then Util.tween(b, 0.12, { BackgroundTransparency = 1 }) end
                end)
                b.MouseButton1Click:Connect(function() switchTab(name) end)

                hookTheme(function()
                    b.BackgroundColor3 = THEME.Card
                    if currentTab == name then ic.TextColor3 = THEME.Accent end
                end)
                navButtons[name] = { frame = b, icon = ic, label = lb }
            end

            local UIBuilder = {}

            function UIBuilder.addToggle(parent, title, subtitle, defaultVal, callback)
                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 52)
                row.BackgroundColor3 = THEME.Card
                row.Text = ""
                row.AutoButtonColor = false
                row.ZIndex = 6
                row.Parent = parent
                Util.corner(row, 6)
                local st = Util.stroke(row, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -72, 0, 18)
                t.Position = UDim2.new(0, 14, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 6
                t.Parent = row

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -72, 0, 15)
                s.Position = UDim2.new(0, 14, 0, 27)
                s.BackgroundTransparency = 1
                s.Text = subtitle
                s.Font = Enum.Font.Gotham
                s.TextSize = 11
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.ZIndex = 6
                s.Parent = row

                local state = defaultVal and true or false
                local track = Instance.new("Frame")
                track.Size = UDim2.new(0, 38, 0, 20)
                track.Position = UDim2.new(1, -52, 0.5, -10)
                track.BackgroundColor3 = state and THEME.Accent or THEME.Input
                track.ZIndex = 6
                track.Parent = row
                Util.corner(track, 10)
                local trSt = Util.stroke(track, THEME.Border, 1)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 14, 0, 14)
                knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
                knob.BackgroundColor3 = state and Color3.fromRGB(16, 18, 22) or THEME.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 6
                knob.Parent = track
                Util.corner(knob, 7)

                row.MouseEnter:Connect(function() Util.tween(row, 0.12, { BackgroundColor3 = THEME.CardHover }) end)
                row.MouseLeave:Connect(function() Util.tween(row, 0.12, { BackgroundColor3 = THEME.Card }) end)
                row.MouseButton1Click:Connect(function()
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

            function UIBuilder.addSlider(parent, title, minVal, maxVal, defaultVal, step, suffix, callback)
                local box = Instance.new("Frame")
                box.Size = UDim2.new(1, 0, 0, 58)
                box.BackgroundColor3 = THEME.Card
                box.ZIndex = 6
                box.Parent = parent
                Util.corner(box, 6)
                local st = Util.stroke(box, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -90, 0, 18)
                t.Position = UDim2.new(0, 14, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 6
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
                valLbl.ZIndex = 6
                valLbl.Parent = box

                local track = Instance.new("TextButton")
                track.Size = UDim2.new(1, -28, 0, 6)
                track.Position = UDim2.new(0, 14, 0, 38)
                track.BackgroundColor3 = THEME.Input
                track.Text = ""
                track.AutoButtonColor = false
                track.ZIndex = 6
                track.Parent = box
                Util.corner(track, 3)

                local initR = (defaultVal - minVal) / (maxVal - minVal)
                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(initR, 0, 1, 0)
                fill.BackgroundColor3 = THEME.Accent
                fill.BorderSizePixel = 0
                fill.ZIndex = 6
                fill.Parent = track
                Util.corner(fill, 3)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 14, 0, 14)
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Position = UDim2.new(initR, 0, 0.5, 0)
                knob.BackgroundColor3 = THEME.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 6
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

            function UIBuilder.addActionCard(parent, title, subtitle, actionText, callback)
                local card = Instance.new("TextButton")
                card.Size = UDim2.new(1, 0, 0, 52)
                card.BackgroundColor3 = THEME.Card
                card.Text = ""
                card.AutoButtonColor = false
                card.ZIndex = 6
                card.Parent = parent
                Util.corner(card, 6)
                local st = Util.stroke(card, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -110, 0, 18)
                t.Position = UDim2.new(0, 14, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = title
                t.Font = Enum.Font.GothamSemibold
                t.TextSize = 12
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.ZIndex = 6
                t.Parent = card

                local s = Instance.new("TextLabel")
                s.Size = UDim2.new(1, -110, 0, 15)
                s.Position = UDim2.new(0, 14, 0, 27)
                s.BackgroundTransparency = 1
                s.Text = subtitle
                s.Font = Enum.Font.Gotham
                s.TextSize = 11
                s.TextColor3 = THEME.SubText
                s.TextXAlignment = Enum.TextXAlignment.Left
                s.ZIndex = 6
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
                chev.ZIndex = 6
                chev.Parent = card

                card.MouseEnter:Connect(function()
                    Util.tween(card, 0.12, { BackgroundColor3 = THEME.CardHover })
                    Util.tween(chev, 0.12, { TextColor3 = THEME.Accent })
                end)
                card.MouseLeave:Connect(function()
                    Util.tween(card, 0.12, { BackgroundColor3 = THEME.Card })
                    Util.tween(chev, 0.12, { TextColor3 = THEME.SubText })
                end)
                card.MouseButton1Click:Connect(function() if callback then callback() end end)

                hookTheme(function()
                    card.BackgroundColor3 = THEME.Card
                    st.Color = THEME.Border
                end)
            end

            -- Criação das Abas
            local pageProfile = createPage("Perfil", "Seu Perfil")
            local pageMain = createPage("Piano", "Piano Studio")
            local pageGame = createPage(Detected.tabName, Detected.tabName)
            local pageNatal = createPage("Natal", "Especial de Natal")
            local pageDesenhos = createPage("Desenhos", "Desenhos")
            local pageSad = createPage("Melancólicas", "Melancólicas")
            local pageAnime = createPage("Anime & Jogos", "Anime & Jogos")
            local pageClassic = createPage("Clássicas", "Clássicas")
            local pageLists = createPage("Listas", "Listas")
            local pageCustom = createPage("Custom", "Custom")
            local pageUniversal = createPage("Universal", "Universal")
            local pageSettings = createPage("Temas & Config", "Temas & Config")

            addNav("Perfil", "●", THEME.Accent)
            addNav(Detected.tabName, "◈", THEME.Success)
            addNav("Piano", "▷", nil)
            addNav("Natal", "❄", THEME.Warn)
            addNav("Desenhos", "♪", nil)
            addNav("Melancólicas", "♪", nil)
            addNav("Anime & Jogos", "♪", nil)
            addNav("Clássicas", "♪", nil)
            addNav("Listas", "≡", nil)
            addNav("Custom", "+", nil)
            addNav("Universal", "❖", nil)
            addNav("Temas & Config", "⚙", nil)

            -- ABA PERFIL (Avatar + Plano + Expiração ao vivo + Anúncio)
            do
                local lp = Util.Services.Players.LocalPlayer
                local profCard = Instance.new("Frame")
                profCard.Size = UDim2.new(1, 0, 0, 96)
                profCard.BackgroundColor3 = THEME.Card
                profCard.ZIndex = 6
                profCard.Parent = pageProfile
                Util.corner(profCard, 8)
                local pSt = Util.stroke(profCard, THEME.Border, 1)

                local avatar = Instance.new("ImageLabel")
                avatar.Size = UDim2.new(0, 68, 0, 68)
                avatar.Position = UDim2.new(0, 14, 0.5, -34)
                avatar.BackgroundColor3 = THEME.Sidebar
                avatar.ZIndex = 7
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
                pName.ZIndex = 7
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
                pRoblox.ZIndex = 7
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
                pExp.ZIndex = 7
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
                    UIBuilder.addActionCard(pageProfile, "Aviso do Hub", auth.announcement, "Info", function() end)
                end
            end

            -- ABA PIANO STUDIO
            do
                local pianoBox = Instance.new("Frame")
                pianoBox.Size = UDim2.new(1, 0, 0, 84)
                pianoBox.BackgroundColor3 = THEME.Sidebar
                pianoBox.ZIndex = 6
                pianoBox.Parent = pageMain
                Util.corner(pianoBox, 6)
                Util.stroke(pianoBox, THEME.Border, 1)
                Util.pad(pianoBox, 6, 6, 6, 6)

                local keysHolder = Instance.new("Frame")
                keysHolder.Size = UDim2.new(1, 0, 1, 0)
                keysHolder.BackgroundTransparency = 1
                keysHolder.ZIndex = 6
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
                        wk.ZIndex = 6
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
                        bk.ZIndex = 7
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

            -- ABA DO JOGO DETECTADO (Módulo separado carregado dinamicamente!)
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
                            Cleanup = gameCleanup,
                            Alive = function() return hubAlive end
                        })
                    else
                        UIBuilder.addActionCard(pageGame, "Erro ao carregar modulo", tostring(modFn), "Info", function() end)
                    end
                else
                    UIBuilder.addActionCard(pageGame, "Jogo: " .. Detected.gameName, "Perfil Universal ativo automaticamente", "Universal >", function()
                        switchTab("Universal")
                    end)
                end
                UIBuilder.addActionCard(pageGame, "Abrir Repertorio de Piano", "Tocar qualquer musica dentro de " .. Detected.gameName, "Musicas >", function()
                    switchTab("Natal")
                end)
            end

            -- MODAL DE LISTAS & REPRODUÇÃO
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

            -- ABAS DE MÚSICA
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
                searchBox.ZIndex = 6
                searchBox.Parent = page
                Util.corner(searchBox, 6)
                Util.stroke(searchBox, THEME.Border, 1)
                Util.pad(searchBox, 0, 12, 0, 12)

                local listContainer = Instance.new("Frame")
                listContainer.Size = UDim2.new(1, 0, 0, 0)
                listContainer.AutomaticSize = Enum.AutomaticSize.Y
                listContainer.BackgroundTransparency = 1
                listContainer.ZIndex = 6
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
                            card.ZIndex = 6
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
                            t.ZIndex = 6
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
                            sub.ZIndex = 6
                            sub.Parent = card

                            local addListB = Instance.new("TextButton")
                            addListB.Size = UDim2.new(0, 48, 0, 26)
                            addListB.Position = UDim2.new(1, -142, 0.5, -13)
                            addListB.BackgroundColor3 = THEME.Sidebar
                            addListB.Text = "+Lista"
                            addListB.Font = Enum.Font.GothamMedium
                            addListB.TextSize = 11
                            addListB.TextColor3 = THEME.SubText
                            addListB.ZIndex = 7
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
                            queueB.ZIndex = 7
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
                            chev.ZIndex = 6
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
                bar.ZIndex = 6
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
                newIn.ZIndex = 6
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
                addPl.ZIndex = 6
                addPl.Parent = bar
                Util.corner(addPl, 6)

                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 0)
                wrap.AutomaticSize = Enum.AutomaticSize.Y
                wrap.BackgroundTransparency = 1
                wrap.ZIndex = 6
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
                        card.ZIndex = 6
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
                        title.ZIndex = 6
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
                        sub.ZIndex = 6
                        sub.Parent = card

                        local playB = Instance.new("TextButton")
                        playB.Size = UDim2.new(0, 86, 0, 30)
                        playB.Position = UDim2.new(1, -98, 0.5, -15)
                        playB.BackgroundColor3 = THEME.Accent
                        playB.Text = "Tocar"
                        playB.Font = Enum.Font.GothamBold
                        playB.TextSize = 12
                        playB.TextColor3 = Color3.fromRGB(16, 18, 22)
                        playB.ZIndex = 6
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
                            delB.ZIndex = 6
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
                row.ZIndex = 6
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
                titleIn.ZIndex = 6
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
                bpmIn.ZIndex = 6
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
                sheetBox.ZIndex = 6
                sheetBox.Parent = pageCustom
                Util.corner(sheetBox, 6)
                Util.stroke(sheetBox, THEME.Border, 1)
                Util.pad(sheetBox, 8, 10, 8, 10)

                local btnRow = Instance.new("Frame")
                btnRow.Size = UDim2.new(1, 0, 0, 34)
                btnRow.BackgroundTransparency = 1
                btnRow.ZIndex = 6
                btnRow.Parent = pageCustom

                local fmt = "vp"
                local fmtBtn = Instance.new("TextButton")
                fmtBtn.Size = UDim2.new(0, 150, 1, 0)
                fmtBtn.BackgroundColor3 = THEME.Card
                fmtBtn.Text = "Formato: VP Sheet"
                fmtBtn.Font = Enum.Font.GothamMedium
                fmtBtn.TextSize = 11
                fmtBtn.TextColor3 = THEME.Text
                fmtBtn.ZIndex = 6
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
                savePlay.ZIndex = 6
                savePlay.Parent = btnRow
                Util.corner(savePlay, 6)

                local customWrap = Instance.new("Frame")
                customWrap.Size = UDim2.new(1, 0, 0, 0)
                customWrap.AutomaticSize = Enum.AutomaticSize.Y
                customWrap.BackgroundTransparency = 1
                customWrap.ZIndex = 6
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

            -- ABA UNIVERSAL
            do
                UIBuilder.addToggle(pageUniversal, "Travar Velocidade (WalkSpeed)", "Mantem a velocidade escolhida", false, function(v) universal.lockSpeed = v end)
                UIBuilder.addSlider(pageUniversal, "Velocidade de Caminhada", 16, 120, 16, 1, "", function(v) universal.walkSpeed = v end)
                UIBuilder.addToggle(pageUniversal, "Travar Forca do Pulo", "Mantem o JumpPower escolhido", false, function(v) universal.lockJump = v end)
                UIBuilder.addSlider(pageUniversal, "Forca do Pulo", 50, 200, 50, 5, "", function(v) universal.jumpPower = v end)
                UIBuilder.addToggle(pageUniversal, "Fly (WASD + Space/Ctrl)", "Voo suave controlado pela camera", false, function(v) universal:setFly(v) end)
                UIBuilder.addSlider(pageUniversal, "Velocidade do Fly", 20, 150, 60, 5, "", function(v) universal.flySpeed = v end)
                UIBuilder.addToggle(pageUniversal, "Pulo Infinito", "Permite pular no ar", false, function(v) universal.infJump = v end)
                UIBuilder.addToggle(pageUniversal, "Noclip", "Atravessa paredes e obstaculos", false, function(v) universal.noclip = v end)
                UIBuilder.addToggle(pageUniversal, "Fullbright", "Remove escuridao e neblina", false, function(v) universal:setFullbright(v) end)
                UIBuilder.addToggle(pageUniversal, "Player ESP", "Destaca todos os jogadores", false, function(v) universal:setPlayerEsp(v) end)
                UIBuilder.addToggle(pageUniversal, "Anti-AFK", "Evita desconexao por ociosidade", true, function(v) universal.antiAfk = v end)
                UIBuilder.addActionCard(pageUniversal, "Rejoin Servidor", "Reconecta na instancia atual", "Rejoin >", function() universal:rejoin() end)
                UIBuilder.addActionCard(pageUniversal, "Server Hop", "Troca para outro servidor publico", "Hop >", function() universal:serverHop() end)
            end

            -- ABA TEMAS & CONFIGURAÇÕES (incluindo Natal!)
            do
                local orderedThemes = { "Natal (Christmas)", "Fluent Dark", "Midnight Violet", "Obsidian Gold", "Emerald Cyber" }
                for _, tName in ipairs(orderedThemes) do
                    local preset = Themes.Presets[tName]
                    UIBuilder.addActionCard(pageSettings, "Tema: " .. tName, preset.Banner or "Paleta completa + acento animado", "Aplicar >", function()
                        for k, v in pairs(preset) do THEME[k] = v end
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

            -- Eventos Player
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
                dock.Visible = not isMinimized
                local targetSize = isMinimized and UDim2.new(0, 340, 0, 42) or (isExpanded and EXPANDED_SIZE or NORMAL_SIZE)
                Util.tween(main, 0.22, { Size = targetSize })
            end)

            btnMax.MouseButton1Click:Connect(function()
                if isMinimized then
                    isMinimized = false
                    body.Visible = true
                    dock.Visible = true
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

            -- Heartbeat de expiração/revogação remota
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

            switchTab("Perfil")
            notify("TempoHub v2", "Bem-vindo, " .. account.username .. " • " .. Detected.badge, "ok")
        end

        showAuth()
    end

    return HubUI
end
