-- VELYCH // UI/AuthLauncher.lua
-- Fluxo unificado em janela unica: Login -> Launcher -> Recolhimento animado para Capsula Flutuante.
return function(ctx)
    local AuthLauncher = {}

    local Util = ctx.Util
    local Tokens = ctx.FrostTokens
    local ParticlePool = ctx.ParticlePool
    local Themes = ctx.Themes
    local Auth = ctx.Auth
    local ProfileMgr = ctx.ProfileMgr
    local Detected = ctx.Detected
    local RemoteConfig = ctx.RemoteConfig or {}
    local Stats = ctx.Stats

    local function contrastInk(col)
        return Tokens.getContrastText(col)
    end

    local function createCapsule(screenGui, THEME, logoFn, onToggleMain, onQuickSearch)
        local cap = Instance.new("TextButton")
        cap.Name = "Velych_FloatingCapsule"
        cap.Size = UDim2.new(0, 168, 0, 38)
        cap.Position = UDim2.new(0, 14, 0, 14)
        cap.BackgroundColor3 = THEME.Bg
        cap.BackgroundTransparency = 0.14
        cap.Text = ""
        cap.AutoButtonColor = false
        cap.ClipsDescendants = true
        cap.ZIndex = 70
        cap.Parent = screenGui
        Util.corner(cap, 19)
        local capStroke = Util.stroke(cap, THEME.Accent, 1.4, 0.20)

        local logo = Tokens.makeLogoBadge(cap, THEME, 24, UDim2.new(0, 7, 0.5, -12))

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -68, 0, 14)
        titleLbl.Position = UDim2.new(0, 38, 0, 5)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "VELYCH"
        titleLbl.Font = Enum.Font.GothamBlack
        titleLbl.TextSize = 11
        titleLbl.TextColor3 = THEME.Text
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.ZIndex = 72
        titleLbl.Parent = cap

        local subLbl = Instance.new("TextLabel")
        subLbl.Size = UDim2.new(1, -68, 0, 11)
        subLbl.Position = UDim2.new(0, 38, 0, 20)
        subLbl.BackgroundTransparency = 1
        subLbl.Text = "Menu Aberto"
        subLbl.Font = Enum.Font.Gotham
        subLbl.TextSize = 9
        subLbl.TextColor3 = THEME.Accent2 or THEME.Accent
        subLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLbl.ZIndex = 72
        subLbl.Parent = cap

        local stateDot = Instance.new("Frame")
        stateDot.Size = UDim2.new(0, 7, 0, 7)
        stateDot.Position = UDim2.new(1, -24, 0.5, -3)
        stateDot.BackgroundColor3 = THEME.Success or Color3.fromRGB(52, 211, 153)
        stateDot.BorderSizePixel = 0
        stateDot.ZIndex = 72
        stateDot.Parent = cap
        Util.corner(stateDot, 4)

        local chev = Instance.new("TextLabel")
        chev.Size = UDim2.new(0, 14, 1, 0)
        chev.Position = UDim2.new(1, -15, 0, 0)
        chev.BackgroundTransparency = 1
        chev.Text = "▾"
        chev.Font = Enum.Font.GothamBold
        chev.TextSize = 10
        chev.TextColor3 = THEME.SubText
        chev.ZIndex = 72
        chev.Parent = cap

        local drag = Util.makeDraggable(cap, cap)

        cap.MouseEnter:Connect(function()
            Util.tween(cap, 0.14, { BackgroundTransparency = 0.04, Size = UDim2.new(0, 174, 0, 40) })
            Util.tween(capStroke, 0.14, { Transparency = 0.05 })
        end)
        cap.MouseLeave:Connect(function()
            Util.tween(cap, 0.16, { BackgroundTransparency = 0.14, Size = UDim2.new(0, 168, 0, 38) })
            Util.tween(capStroke, 0.16, { Transparency = 0.20 })
        end)
        cap.MouseButton1Click:Connect(function()
            if not drag.wasMoved() and onToggleMain then
                onToggleMain()
            end
        end)

        return {
            frame = cap,
            setOpenState = function(isOpen)
                subLbl.Text = isOpen and "Menu Aberto" or "Clique p/ Abrir"
                chev.Text = isOpen and "▾" or "▸"
                stateDot.BackgroundColor3 = isOpen and (THEME.Success or THEME.Accent) or THEME.Accent2
            end,
            setVisible = function(v) cap.Visible = v end,
            refreshTheme = function(t)
                THEME = t
                cap.BackgroundColor3 = t.Bg
                capStroke.Color = t.Accent
                titleLbl.TextColor3 = t.Text
                subLbl.TextColor3 = t.Accent2 or t.Accent
                chev.TextColor3 = t.SubText
                logo.refreshTheme(t)
            end,
            destroy = function()
                if drag then drag.destroy() end
                if cap and cap.Parent then cap:Destroy() end
            end
        }
    end

    function AuthLauncher.run(opts)
        local screenGui = opts.ScreenGui
        local THEME = opts.Theme
        local profiles = opts.Profiles
        local getWpName = opts.GetWallpaper
        local getDim = opts.GetGlassDim
        local onComplete = opts.OnComplete

        local alive = true
        local w0, h0 = Tokens.computeResponsiveWindowSize(560, 344, 1.0)

        local win = Instance.new("Frame")
        win.Name = "Velych_UnifiedOpeningWindow"
        win.Size = UDim2.new(0, math.floor(w0 * 0.92), 0, math.floor(h0 * 0.92))
        win.Position = UDim2.new(0.5, -math.floor(w0 * 0.46), 0.5, -math.floor(h0 * 0.46))
        win.BackgroundColor3 = THEME.Bg
        win.BackgroundTransparency = 0.14
        win.ClipsDescendants = true
        win.Active = true
        win.ZIndex = 10
        win.Parent = screenGui
        Util.corner(win, Tokens.Radius.Window)
        local winStroke = Util.stroke(win, THEME.Accent, 1.3, 0.25)

        local modalBtn = Instance.new("TextButton")
        modalBtn.Size = UDim2.new(0, 1, 0, 1)
        modalBtn.BackgroundTransparency = 1
        modalBtn.Text = ""
        modalBtn.Modal = true
        modalBtn.Parent = win

        local winDrag = Util.makeDraggable(win, win)
        local _, refreshBg = Tokens.buildGlassBackdrop(win, THEME, Themes, getWpName, getDim)
        local poolFx = ParticlePool.attach(win, {
            Theme = THEME,
            GetMode = function() return (profiles and profiles.data.bgEffect) or THEME.DefaultEffect or "NeonOrbs" end,
            IsEnabled = function() return true end,
            IsAlive = function() return alive and win.Parent ~= nil end,
            Count = 24,
            ZIndex = 18
        })

        Util.tween(win, 0.28, {
            Size = UDim2.new(0, w0, 0, h0),
            Position = UDim2.new(0.5, -math.floor(w0 * 0.5), 0.5, -math.floor(h0 * 0.5))
        }, Enum.EasingStyle.Quint)

        -- Linha superior neon
        local topLine = Instance.new("Frame")
        topLine.Size = UDim2.new(1, 0, 0, 2)
        topLine.BackgroundColor3 = THEME.Accent
        topLine.BorderSizePixel = 0
        topLine.ZIndex = 22
        topLine.Parent = win
        local tlGrad = Instance.new("UIGradient")
        tlGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.2, 0),
            NumberSequenceKeypoint.new(0.8, 0),
            NumberSequenceKeypoint.new(1, 1)
        })
        tlGrad.Parent = topLine

        -- Coluna Esquerda (Brand -> User Profile no Launcher)
        local leftCol = Instance.new("Frame")
        leftCol.Size = UDim2.new(0, 196, 1, 0)
        leftCol.BackgroundColor3 = THEME.Sidebar
        leftCol.BackgroundTransparency = 0.28
        leftCol.BorderSizePixel = 0
        leftCol.ZIndex = 12
        leftCol.Parent = win

        local lDiv = Instance.new("Frame")
        lDiv.Size = UDim2.new(0, 1, 1, 0)
        lDiv.Position = UDim2.new(1, -1, 0, 0)
        lDiv.BackgroundColor3 = THEME.Border
        lDiv.BackgroundTransparency = 0.45
        lDiv.BorderSizePixel = 0
        lDiv.ZIndex = 13
        lDiv.Parent = leftCol

        -- Coluna Direita (Login form -> morph Launcher panel)
        local rightCol = Instance.new("Frame")
        rightCol.Size = UDim2.new(1, -196, 1, 0)
        rightCol.Position = UDim2.new(0, 196, 0, 0)
        rightCol.BackgroundTransparency = 1
        rightCol.ZIndex = 12
        rightCol.Parent = win

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0, 28, 0, 28)
        closeBtn.Position = UDim2.new(1, -34, 0, 8)
        closeBtn.BackgroundTransparency = 1
        closeBtn.Text = "×"
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 18
        closeBtn.TextColor3 = THEME.SubText
        closeBtn.ZIndex = 25
        closeBtn.Parent = win
        closeBtn.MouseButton1Click:Connect(function()
            alive = false
            winDrag.destroy()
            poolFx.destroy()
            screenGui:Destroy()
        end)

        local function clearCol(col)
            for _, ch in ipairs(col:GetChildren()) do
                if ch ~= lDiv then ch:Destroy() end
            end
        end

        -- =========================
        -- VIEW 2: LAUNCHER INTEGRADO
        -- =========================
        local function morphToLauncher(account)
            clearCol(leftCol)
            clearCol(rightCol)

            local wl, hl = Tokens.computeResponsiveWindowSize(610, 386, 1.0)
            Util.tween(win, 0.30, {
                Size = UDim2.new(0, wl, 0, hl),
                Position = UDim2.new(0.5, -math.floor(wl * 0.5), 0.5, -math.floor(hl * 0.5))
            }, Enum.EasingStyle.Quint)

            -- Coluna Esquerda: Perfil + Licenca
            local av = Instance.new("ImageLabel")
            av.Size = UDim2.new(0, 60, 0, 60)
            av.Position = UDim2.new(0.5, -30, 0, 26)
            av.BackgroundColor3 = THEME.Card
            av.BorderSizePixel = 0
            av.ZIndex = 14
            av.Parent = leftCol
            Util.corner(av, 30)
            Util.stroke(av, THEME.Accent, 2, 0.12)
            task.spawn(function()
                local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                if lp then
                    local okT, url = pcall(function()
                        return Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                    end)
                    if okT and url and av and av.Parent then av.Image = url end
                end
            end)

            local uLbl = Instance.new("TextLabel")
            uLbl.Size = UDim2.new(1, -20, 0, 18)
            uLbl.Position = UDim2.new(0, 10, 0, 96)
            uLbl.BackgroundTransparency = 1
            uLbl.Text = tostring(account.username)
            uLbl.Font = Enum.Font.GothamBlack
            uLbl.TextSize = 14
            uLbl.TextColor3 = THEME.Text
            uLbl.TextTruncate = Enum.TextTruncate.AtEnd
            uLbl.ZIndex = 14
            uLbl.Parent = leftCol

            local tierBadge = Instance.new("TextLabel")
            tierBadge.Size = UDim2.new(0, 136, 0, 20)
            tierBadge.Position = UDim2.new(0.5, -68, 0, 118)
            tierBadge.BackgroundColor3 = THEME.Accent
            tierBadge.BackgroundTransparency = 0.80
            tierBadge.Text = tostring(account.tier)
            tierBadge.Font = Enum.Font.GothamBold
            tierBadge.TextSize = 10
            tierBadge.TextColor3 = THEME.Accent2 or THEME.Accent
            tierBadge.ZIndex = 14
            tierBadge.Parent = leftCol
            Util.corner(tierBadge, 6)

            local function metaRow(y, k, v)
                local kt = Instance.new("TextLabel")
                kt.Size = UDim2.new(1, -24, 0, 12)
                kt.Position = UDim2.new(0, 14, 0, y)
                kt.BackgroundTransparency = 1
                kt.Text = k
                kt.Font = Enum.Font.GothamBold
                kt.TextSize = 9
                kt.TextColor3 = THEME.SubText
                kt.TextXAlignment = Enum.TextXAlignment.Left
                kt.ZIndex = 14
                kt.Parent = leftCol

                local vt = Instance.new("TextLabel")
                vt.Size = UDim2.new(1, -24, 0, 15)
                vt.Position = UDim2.new(0, 14, 0, y + 12)
                vt.BackgroundTransparency = 1
                vt.Text = v
                vt.Font = Enum.Font.GothamSemibold
                vt.TextSize = 10
                vt.TextColor3 = THEME.Text
                vt.TextXAlignment = Enum.TextXAlignment.Left
                vt.TextTruncate = Enum.TextTruncate.AtEnd
                vt.ZIndex = 14
                vt.Parent = leftCol
            end

            metaRow(156, "LICENCA RESTANTE", Util.formatRemaining(account.expiresAt))
            metaRow(198, "EXECUTOR", Util.getExecutorName())
            metaRow(240, "AMBIENTE DETECTADO", tostring(Detected.gameName or "Roblox"))
            metaRow(282, "VERSAO ATUAL", "VELYCH v" .. Tokens.Version)

            -- Coluna Direita: Config de Lancamento + Status + Botao INICIAR
            local hdr = Instance.new("TextLabel")
            hdr.Size = UDim2.new(1, -56, 0, 22)
            hdr.Position = UDim2.new(0, 22, 0, 18)
            hdr.BackgroundTransparency = 1
            hdr.Text = "VELYCH LAUNCHER"
            hdr.Font = Enum.Font.GothamBlack
            hdr.TextSize = 16
            hdr.TextColor3 = THEME.Text
            hdr.TextXAlignment = Enum.TextXAlignment.Left
            hdr.ZIndex = 14
            hdr.Parent = rightCol

            local subH = Instance.new("TextLabel")
            subH.Size = UDim2.new(1, -44, 0, 15)
            subH.Position = UDim2.new(0, 22, 0, 41)
            subH.BackgroundTransparency = 1
            subH.Text = "BEYOND THE LIMITS  •  Todos os servicos conectados"
            subH.Font = Enum.Font.Gotham
            subH.TextSize = 10
            subH.TextColor3 = THEME.Accent2 or THEME.Accent
            subH.TextXAlignment = Enum.TextXAlignment.Left
            subH.ZIndex = 14
            subH.Parent = rightCol

            -- Changelog card se houver
            local clNote = (type(RemoteConfig.changelog) == "table" and RemoteConfig.changelog[1])
                or "Interface modular VELYCH, ParticlePool e IA Velych conectada."
            local clBox = Instance.new("Frame")
            clBox.Size = UDim2.new(1, -44, 0, 48)
            clBox.Position = UDim2.new(0, 22, 0, 68)
            clBox.BackgroundColor3 = THEME.Card
            clBox.BackgroundTransparency = 0.25
            clBox.ZIndex = 14
            clBox.Parent = rightCol
            Util.corner(clBox, 8)
            Util.stroke(clBox, THEME.Border, 1, 0.45)

            local clTxt = Instance.new("TextLabel")
            clTxt.Size = UDim2.new(1, -20, 1, -8)
            clTxt.Position = UDim2.new(0, 10, 0, 4)
            clTxt.BackgroundTransparency = 1
            clTxt.Text = "ULTIMA ATUALIZACAO: " .. tostring(clNote)
            clTxt.Font = Enum.Font.Gotham
            clTxt.TextSize = 10
            clTxt.TextColor3 = THEME.SubText
            clTxt.TextWrapped = true
            clTxt.TextXAlignment = Enum.TextXAlignment.Left
            clTxt.ZIndex = 15
            clTxt.Parent = clBox

            local selLabel = Instance.new("TextLabel")
            selLabel.Size = UDim2.new(1, -44, 0, 14)
            selLabel.Position = UDim2.new(0, 22, 0, 128)
            selLabel.BackgroundTransparency = 1
            selLabel.Text = "ABA INICIAL AO ABRIR:"
            selLabel.Font = Enum.Font.GothamBold
            selLabel.TextSize = 9
            selLabel.TextColor3 = THEME.SubText
            selLabel.TextXAlignment = Enum.TextXAlignment.Left
            selLabel.ZIndex = 14
            selLabel.Parent = rightCol

            local selectedTab = Detected.tabName or "Principal"
            local openPiano = Detected.isPiano == true

            local targets = {
                { title = "Principal (Visao Geral)", sub = "Atalhos, status, slots e conquistas", tab = "Principal", piano = false },
                { title = "Modulo do Jogo: " .. tostring(Detected.tabName), sub = tostring(Detected.badge), tab = Detected.tabName, piano = false },
                { title = "Visuais & Radar 2D", sub = "ESP Master, Radar de Itens e Cosmeticos", tab = "Visuais", piano = false },
                { title = "Midia & Auto-Piano 61-Key", sub = "Partituras, Gravador, Audius e Radio", tab = "Midia & Piano", piano = true }
            }

            local optBtns = {}
            local function pickTarget(idx)
                selectedTab = targets[idx].tab
                openPiano = targets[idx].piano
                for i, info in ipairs(optBtns) do
                    local act = (i == idx)
                    Util.tween(info.card, 0.14, { BackgroundTransparency = act and 0.12 or 0.34 })
                    Util.tween(info.st, 0.14, { Color = act and THEME.Accent or THEME.Border, Transparency = act and 0.15 or 0.55 })
                end
            end

            for i, tg in ipairs(targets) do
                local card = Instance.new("TextButton")
                card.Size = UDim2.new(1, -44, 0, 36)
                card.Position = UDim2.new(0, 22, 0, 146 + (i - 1) * 42)
                card.BackgroundColor3 = THEME.Card
                card.BackgroundTransparency = 0.34
                card.Text = ""
                card.AutoButtonColor = false
                card.ZIndex = 14
                card.Parent = rightCol
                Util.corner(card, 8)
                local st = Util.stroke(card, THEME.Border, 1, 0.55)

                local t1 = Instance.new("TextLabel")
                t1.Size = UDim2.new(1, -20, 0, 14)
                t1.Position = UDim2.new(0, 12, 0, 5)
                t1.BackgroundTransparency = 1
                t1.Text = tg.title
                t1.Font = Enum.Font.GothamBold
                t1.TextSize = 10
                t1.TextColor3 = THEME.Text
                t1.TextXAlignment = Enum.TextXAlignment.Left
                t1.ZIndex = 15
                t1.Parent = card

                local t2 = Instance.new("TextLabel")
                t2.Size = UDim2.new(1, -20, 0, 11)
                t2.Position = UDim2.new(0, 12, 0, 20)
                t2.BackgroundTransparency = 1
                t2.Text = tg.sub
                t2.Font = Enum.Font.Gotham
                t2.TextSize = 9
                t2.TextColor3 = THEME.SubText
                t2.TextXAlignment = Enum.TextXAlignment.Left
                t2.ZIndex = 15
                t2.Parent = card

                card.MouseButton1Click:Connect(function() pickTarget(i) end)
                optBtns[i] = { card = card, st = st }
            end
            pickTarget(Detected.isPiano and 4 or 2)

            local launchBtn = Instance.new("TextButton")
            launchBtn.Size = UDim2.new(1, -44, 0, 40)
            launchBtn.Position = UDim2.new(0, 22, 1, -56)
            launchBtn.BackgroundColor3 = THEME.Accent
            launchBtn.Text = "INICIAR VELYCH HUB"
            launchBtn.Font = Enum.Font.GothamBlack
            launchBtn.TextSize = 12
            launchBtn.TextColor3 = contrastInk(THEME.Accent)
            launchBtn.ZIndex = 16
            launchBtn.Parent = rightCol
            Util.corner(launchBtn, 9)

            local launching = false
            launchBtn.MouseButton1Click:Connect(function()
                if launching then return end
                launching = true
                launchBtn.Text = "CARREGANDO INTERFACE..."

                -- Recolhimento suave do Launcher diretamente para a Capsula Flutuante
                Util.tween(win, 0.28, {
                    Size = UDim2.new(0, 168, 0, 38),
                    Position = UDim2.new(0, 14, 0, 14),
                    BackgroundTransparency = 0.2
                }, Enum.EasingStyle.Quint)
                task.wait(0.28)
                alive = false
                winDrag.destroy()
                poolFx.destroy()
                win:Destroy()

                local capsuleApi = nil
                capsuleApi = createCapsule(screenGui, THEME, nil, function()
                    if opts.OnToggleCapsule then opts.OnToggleCapsule() end
                end)
                if onComplete then
                    onComplete(account, selectedTab, openPiano, capsuleApi)
                end
            end)
        end

        -- =========================
        -- VIEW 1: LOGIN / REGISTRAR
        -- =========================
        Tokens.makeLogoBadge(leftCol, THEME, 56, UDim2.new(0.5, -28, 0, 56))

        local bTitle = Instance.new("TextLabel")
        bTitle.Size = UDim2.new(1, -20, 0, 22)
        bTitle.Position = UDim2.new(0, 10, 0, 124)
        bTitle.BackgroundTransparency = 1
        bTitle.Text = "VELYCH"
        bTitle.Font = Enum.Font.GothamBlack
        bTitle.TextSize = 18
        bTitle.TextColor3 = THEME.Text
        bTitle.ZIndex = 14
        bTitle.Parent = leftCol

        local bSub = Instance.new("TextLabel")
        bSub.Size = UDim2.new(1, -20, 0, 14)
        bSub.Position = UDim2.new(0, 10, 0, 147)
        bSub.BackgroundTransparency = 1
        bSub.Text = "BEYOND THE LIMITS"
        bSub.Font = Enum.Font.GothamBold
        bSub.TextSize = 9
        bSub.TextColor3 = THEME.Accent2 or THEME.Accent
        bSub.ZIndex = 14
        bSub.Parent = leftCol

        local bBadge = Instance.new("TextLabel")
        bBadge.Size = UDim2.new(1, -36, 0, 24)
        bBadge.Position = UDim2.new(0, 18, 0, 186)
        bBadge.BackgroundColor3 = THEME.Card
        bBadge.BackgroundTransparency = 0.22
        bBadge.Text = "KeyAuth TLS  •  v" .. Tokens.Version
        bBadge.Font = Enum.Font.GothamSemibold
        bBadge.TextSize = 9
        bBadge.TextColor3 = THEME.SubText
        bBadge.ZIndex = 14
        bBadge.Parent = leftCol
        Util.corner(bBadge, 7)
        Util.stroke(bBadge, THEME.Border, 1, 0.45)

        local bGame = Instance.new("TextLabel")
        bGame.Size = UDim2.new(1, -24, 0, 44)
        bGame.Position = UDim2.new(0, 12, 1, -60)
        bGame.BackgroundTransparency = 1
        bGame.Text = "Jogo Detectado:\n" .. tostring(Detected.gameName or "Roblox")
        bGame.Font = Enum.Font.Gotham
        bGame.TextSize = 10
        bGame.TextColor3 = THEME.SubText
        bGame.TextWrapped = true
        bGame.ZIndex = 14
        bGame.Parent = leftCol

        local mode = Auth:hasRegisteredAccount() and "login" or "register"

        local tabBar = Instance.new("Frame")
        tabBar.Size = UDim2.new(1, -48, 0, 30)
        tabBar.Position = UDim2.new(0, 24, 0, 38)
        tabBar.BackgroundColor3 = THEME.Input
        tabBar.BackgroundTransparency = 0.2
        tabBar.ZIndex = 14
        tabBar.Parent = rightCol
        Util.corner(tabBar, 8)
        Util.stroke(tabBar, THEME.Border, 1, 0.45)

        local function mkAuthTab(txt, xS)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0.5, -4, 1, -4)
            b.Position = UDim2.new(xS, 2, 0, 2)
            b.BackgroundColor3 = THEME.Card
            b.Text = txt
            b.Font = Enum.Font.GothamBold
            b.TextSize = 10
            b.TextColor3 = THEME.SubText
            b.AutoButtonColor = false
            b.ZIndex = 15
            b.Parent = tabBar
            Util.corner(b, 6)
            return b
        end

        local btnTabLogin = mkAuthTab("ENTRAR", 0)
        local btnTabReg = mkAuthTab("REGISTRAR", 0.5)

        local function mkField(placeholder, y, isPass)
            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, -48, 0, 36)
            box.Position = UDim2.new(0, 24, 0, y)
            box.BackgroundColor3 = THEME.Input
            box.BackgroundTransparency = 0.16
            box.PlaceholderText = placeholder
            box.Text = ""
            box.Font = Enum.Font.Gotham
            box.TextSize = 11
            box.TextColor3 = THEME.Text
            box.PlaceholderColor3 = THEME.SubText
            box.ClearTextOnFocus = false
            box.ZIndex = 14
            box.Parent = rightCol
            Util.corner(box, 8)
            local st = Util.stroke(box, THEME.Border, 1, 0.4)
            Util.pad(box, 0, 12, 0, 12)
            box.Focused:Connect(function() Util.tween(st, 0.12, { Color = THEME.Accent, Transparency = 0.1 }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.12, { Color = THEME.Border, Transparency = 0.4 }) end)
            return box
        end

        local userIn = mkField("Usuario KeyAuth", 84)
        userIn.Text = Auth.lastUser or ""
        local passIn = mkField("Senha", 128, true)
        local keyIn = mkField("Cole sua Key do Discord (1o acesso)", 172)

        local errLbl = Instance.new("TextLabel")
        errLbl.Size = UDim2.new(1, -48, 0, 18)
        errLbl.Position = UDim2.new(0, 24, 0, 214)
        errLbl.BackgroundTransparency = 1
        errLbl.Text = RemoteConfig.maintenance and ("Aviso: " .. tostring(RemoteConfig.maintenanceMessage or "Manutencao ativa")) or ""
        errLbl.Font = Enum.Font.GothamSemibold
        errLbl.TextSize = 10
        errLbl.TextColor3 = RemoteConfig.maintenance and THEME.Warn or THEME.Danger
        errLbl.TextXAlignment = Enum.TextXAlignment.Left
        errLbl.TextTruncate = Enum.TextTruncate.AtEnd
        errLbl.ZIndex = 14
        errLbl.Parent = rightCol

        local submitBtn = Instance.new("TextButton")
        submitBtn.Size = UDim2.new(1, -48, 0, 38)
        submitBtn.Position = UDim2.new(0, 24, 1, -56)
        submitBtn.BackgroundColor3 = THEME.Accent
        submitBtn.Text = "ACESSAR VELYCH"
        submitBtn.Font = Enum.Font.GothamBlack
        submitBtn.TextSize = 12
        submitBtn.TextColor3 = contrastInk(THEME.Accent)
        submitBtn.ZIndex = 15
        submitBtn.Parent = rightCol
        Util.corner(submitBtn, 9)

        local function syncAuthMode()
            local isReg = (mode == "register")
            keyIn.Visible = isReg
            errLbl.Position = UDim2.new(0, 24, 0, isReg and 214 or 172)
            submitBtn.Text = isReg and "ATIVAR & CONTINUAR" or "ACESSAR VELYCH"
            btnTabLogin.BackgroundColor3 = isReg and THEME.Input or THEME.Accent
            btnTabLogin.TextColor3 = isReg and THEME.SubText or contrastInk(THEME.Accent)
            btnTabReg.BackgroundColor3 = isReg and THEME.Accent or THEME.Input
            btnTabReg.TextColor3 = isReg and contrastInk(THEME.Accent) or THEME.SubText
        end

        btnTabLogin.MouseButton1Click:Connect(function() mode = "login" syncAuthMode() end)
        btnTabReg.MouseButton1Click:Connect(function() mode = "register" syncAuthMode() end)
        syncAuthMode()

        local authBusy = false
        submitBtn.MouseButton1Click:Connect(function()
            if authBusy then return end
            authBusy = true
            errLbl.TextColor3 = THEME.SubText
            errLbl.Text = "Autenticando via TLS..."
            submitBtn.Text = "VALIDANDO..."
            task.spawn(function()
                local ok, res
                if mode == "register" then
                    ok, res = Auth:register(userIn.Text, passIn.Text, keyIn.Text, Detected)
                else
                    ok, res = Auth:login(userIn.Text, passIn.Text, Detected)
                end
                authBusy = false
                if not ok then
                    errLbl.TextColor3 = THEME.Danger
                    errLbl.Text = tostring(res or "Falha no login.")
                    submitBtn.Text = (mode == "register") and "ATIVAR & CONTINUAR" or "ACESSAR VELYCH"
                    return
                end
                if Stats then Stats:recordLogin() end
                task.spawn(function() Auth:sendTelemetry(mode == "register" and "Registro" or "Login", res, Detected) end)
                morphToLauncher(res)
            end)
        end)
    end

    return AuthLauncher
end