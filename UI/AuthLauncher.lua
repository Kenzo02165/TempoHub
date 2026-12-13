-- VELYCH // UI/AuthLauncher.lua
-- Fluxo unificado em janela unica: Portal de Login -> Velych Launcher -> Recolhimento animado para Capsula Flutuante.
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

    -- Paleta Velych Neon Purple (fiel ao design oficial)
    local PAL = {
        Bg          = Color3.fromRGB(15, 13, 26),
        BgDeep      = Color3.fromRGB(10, 9, 19),
        Card        = Color3.fromRGB(24, 21, 42),
        CardMuted   = Color3.fromRGB(20, 18, 34),
        Input       = Color3.fromRGB(30, 27, 52),
        Border      = Color3.fromRGB(68, 56, 108),
        Neon        = Color3.fromRGB(168, 85, 247),
        NeonBright  = Color3.fromRGB(192, 132, 252),
        NeonPink    = Color3.fromRGB(217, 70, 239),
        Text        = Color3.fromRGB(246, 247, 255),
        SubText     = Color3.fromRGB(156, 160, 194),
        MutedText   = Color3.fromRGB(115, 118, 152),
        Online      = Color3.fromRGB(52, 211, 153),
        Gold        = Color3.fromRGB(250, 204, 21),
        Danger      = Color3.fromRGB(248, 113, 113),
        Discord     = Color3.fromRGB(88, 101, 242),
    }

    local DISCORD_URL = "https://discord.gg/tfbJDjdHMt"

    local function copyDiscord()
        if setclipboard then
            pcall(setclipboard, DISCORD_URL)
            return true
        end
        return false
    end

    local function applyGradient(parent, c1, c2, rot)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(1, c2)
        })
        g.Rotation = rot or 0
        g.Parent = parent
        return g
    end

    local function addCornerAccents(parent, z)
        local function bar(sz, pos)
            local f = Instance.new("Frame")
            f.Size = sz
            f.Position = pos
            f.BackgroundColor3 = PAL.NeonBright
            f.BorderSizePixel = 0
            f.ZIndex = z or 24
            f.Parent = parent
            Util.corner(f, 2)
            return f
        end
        -- Top-left corner bracket
        bar(UDim2.new(0, 34, 0, 2), UDim2.new(0, 10, 0, 0))
        bar(UDim2.new(0, 2, 0, 34), UDim2.new(0, 0, 0, 10))
        -- Bottom-right corner bracket
        bar(UDim2.new(0, 34, 0, 2), UDim2.new(1, -44, 1, -2))
        bar(UDim2.new(0, 2, 0, 34), UDim2.new(1, -2, 1, -44))
    end

    local function createCapsule(screenGui, THEME, logoFn, onToggleMain, onQuickSearch)
        local cap = Instance.new("TextButton")
        cap.Name = "Velych_FloatingCapsule"
        cap.Size = UDim2.new(0, 168, 0, 38)
        cap.Position = UDim2.new(0, 14, 0, 14)
        cap.BackgroundColor3 = PAL.Bg
        cap.BackgroundTransparency = 0.10
        cap.Text = ""
        cap.AutoButtonColor = false
        cap.ClipsDescendants = true
        cap.ZIndex = 70
        cap.Parent = screenGui
        Util.corner(cap, 19)
        local capStroke = Util.stroke(cap, PAL.Neon, 1.5, 0.15)

        local logo = Tokens.makeLogoBadge(cap, THEME, 24, UDim2.new(0, 7, 0.5, -12))

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -68, 0, 14)
        titleLbl.Position = UDim2.new(0, 38, 0, 5)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "VELYCH"
        titleLbl.Font = Enum.Font.GothamBlack
        titleLbl.TextSize = 11
        titleLbl.TextColor3 = PAL.Text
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
        subLbl.TextColor3 = PAL.NeonBright
        subLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLbl.ZIndex = 72
        subLbl.Parent = cap

        local stateDot = Instance.new("Frame")
        stateDot.Size = UDim2.new(0, 7, 0, 7)
        stateDot.Position = UDim2.new(1, -24, 0.5, -3)
        stateDot.BackgroundColor3 = PAL.Online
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
        chev.TextColor3 = PAL.SubText
        chev.ZIndex = 72
        chev.Parent = cap

        local drag = Util.makeDraggable(cap, cap)

        cap.MouseEnter:Connect(function()
            Util.tween(cap, 0.14, { BackgroundTransparency = 0.02, Size = UDim2.new(0, 174, 0, 40) })
            Util.tween(capStroke, 0.14, { Transparency = 0.0 })
        end)
        cap.MouseLeave:Connect(function()
            Util.tween(cap, 0.16, { BackgroundTransparency = 0.10, Size = UDim2.new(0, 168, 0, 38) })
            Util.tween(capStroke, 0.16, { Transparency = 0.15 })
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
                stateDot.BackgroundColor3 = isOpen and PAL.Online or PAL.NeonBright
            end,
            setVisible = function(v) cap.Visible = v end,
            refreshTheme = function(t)
                THEME = t
                cap.BackgroundColor3 = t.Bg or PAL.Bg
                capStroke.Color = t.Accent or PAL.Neon
                titleLbl.TextColor3 = t.Text or PAL.Text
                subLbl.TextColor3 = t.Accent2 or t.Accent or PAL.NeonBright
                chev.TextColor3 = t.SubText or PAL.SubText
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
        local verStr = tostring(Tokens.Version or "4.2.8")
        local wLogin, hLogin = Tokens.computeResponsiveWindowSize(430, 536, 1.0)

        local win = Instance.new("Frame")
        win.Name = "Velych_UnifiedOpeningWindow"
        win.Size = UDim2.new(0, math.floor(wLogin * 0.92), 0, math.floor(hLogin * 0.92))
        win.Position = UDim2.new(0.5, -math.floor(wLogin * 0.46), 0.5, -math.floor(hLogin * 0.46))
        win.BackgroundColor3 = PAL.Bg
        win.BackgroundTransparency = 0.08
        win.ClipsDescendants = true
        win.Active = true
        win.ZIndex = 10
        win.Parent = screenGui
        Util.corner(win, 16)
        local winStroke = Util.stroke(win, PAL.Neon, 1.6, 0.18)

        -- Subtle top-to-bottom purple ambient tint
        local bgTint = Instance.new("Frame")
        bgTint.Name = "VelychAmbientTint"
        bgTint.Size = UDim2.new(1, 0, 1, 0)
        bgTint.BackgroundColor3 = Color3.fromRGB(32, 20, 62)
        bgTint.BackgroundTransparency = 0.65
        bgTint.BorderSizePixel = 0
        bgTint.ZIndex = 11
        bgTint.Parent = win
        applyGradient(bgTint, Color3.fromRGB(48, 24, 92), Color3.fromRGB(12, 10, 22), 135)

        local modalBtn = Instance.new("TextButton")
        modalBtn.Size = UDim2.new(0, 1, 0, 1)
        modalBtn.BackgroundTransparency = 1
        modalBtn.Text = ""
        modalBtn.Modal = true
        modalBtn.Parent = win

        local winDrag = Util.makeDraggable(win, win)
        local poolFx = ParticlePool.attach(win, {
            Theme = THEME,
            GetMode = function() return (profiles and profiles.data.bgEffect) or THEME.DefaultEffect or "NeonOrbs" end,
            IsEnabled = function() return true end,
            IsAlive = function() return alive and win.Parent ~= nil end,
            Count = 22,
            ZIndex = 12
        })

        addCornerAccents(win, 26)

        -- Container dinâmico para trocar entre Login e Launcher
        local content = Instance.new("Frame")
        content.Name = "ContentRoot"
        content.Size = UDim2.new(1, 0, 1, 0)
        content.BackgroundTransparency = 1
        content.ZIndex = 14
        content.Parent = win

        local function clearContent()
            for _, ch in ipairs(content:GetChildren()) do
                ch:Destroy()
            end
        end

        Util.tween(win, 0.28, {
            Size = UDim2.new(0, wLogin, 0, hLogin),
            Position = UDim2.new(0.5, -math.floor(wLogin * 0.5), 0.5, -math.floor(hLogin * 0.5))
        }, Enum.EasingStyle.Quint)

        -- =========================
        -- VIEW 2: VELYCH LAUNCHER (HUB MULTI-MENUS)
        -- =========================
        local function morphToLauncher(account)
            clearContent()

            local wl, hl = Tokens.computeResponsiveWindowSize(810, 476, 1.0)
            Util.tween(win, 0.34, {
                Size = UDim2.new(0, wl, 0, hl),
                Position = UDim2.new(0.5, -math.floor(wl * 0.5), 0.5, -math.floor(hl * 0.5))
            }, Enum.EasingStyle.Quint)

            -- TOP BAR
            local topBar = Instance.new("Frame")
            topBar.Size = UDim2.new(1, 0, 0, 62)
            topBar.BackgroundTransparency = 1
            topBar.ZIndex = 15
            topBar.Parent = content

            Tokens.makeLogoBadge(topBar, THEME, 38, UDim2.new(0, 20, 0, 12))

            local lTitle = Instance.new("TextLabel")
            lTitle.Size = UDim2.new(0, 260, 0, 22)
            lTitle.Position = UDim2.new(0, 68, 0, 12)
            lTitle.BackgroundTransparency = 1
            lTitle.Text = "VELYCH LAUNCHER"
            lTitle.Font = Enum.Font.GothamBlack
            lTitle.TextSize = 18
            lTitle.TextColor3 = PAL.Text
            lTitle.TextXAlignment = Enum.TextXAlignment.Left
            lTitle.ZIndex = 16
            lTitle.Parent = topBar

            local lSub = Instance.new("TextLabel")
            lSub.Size = UDim2.new(0, 260, 0, 14)
            lSub.Position = UDim2.new(0, 68, 0, 35)
            lSub.BackgroundTransparency = 1
            lSub.Text = "BEYOND THE LIMITS  •  v" .. verStr
            lSub.Font = Enum.Font.GothamBold
            lSub.TextSize = 9
            lSub.TextColor3 = PAL.NeonBright
            lSub.TextXAlignment = Enum.TextXAlignment.Left
            lSub.ZIndex = 16
            lSub.Parent = topBar

            -- Status Pill (top right)
            local stPill = Instance.new("Frame")
            stPill.Size = UDim2.new(0, 226, 0, 26)
            stPill.Position = UDim2.new(1, -296, 0, 18)
            stPill.BackgroundColor3 = PAL.Card
            stPill.BackgroundTransparency = 0.20
            stPill.ZIndex = 16
            stPill.Parent = topBar
            Util.corner(stPill, 13)
            Util.stroke(stPill, PAL.Border, 1, 0.35)

            local stDot = Instance.new("Frame")
            stDot.Size = UDim2.new(0, 7, 0, 7)
            stDot.Position = UDim2.new(0, 10, 0.5, -3)
            stDot.BackgroundColor3 = PAL.Online
            stDot.BorderSizePixel = 0
            stDot.ZIndex = 17
            stDot.Parent = stPill
            Util.corner(stDot, 4)

            local stTxt = Instance.new("TextLabel")
            stTxt.Size = UDim2.new(1, -24, 1, 0)
            stTxt.Position = UDim2.new(0, 22, 0, 0)
            stTxt.BackgroundTransparency = 1
            stTxt.Text = "Servidor: Online (22ms) • Ativos"
            stTxt.Font = Enum.Font.GothamSemibold
            stTxt.TextSize = 10
            stTxt.TextColor3 = PAL.SubText
            stTxt.TextXAlignment = Enum.TextXAlignment.Left
            stTxt.ZIndex = 17
            stTxt.Parent = stPill

            -- Minimize & Close buttons
            local minBtn = Instance.new("TextButton")
            minBtn.Size = UDim2.new(0, 26, 0, 26)
            minBtn.Position = UDim2.new(1, -60, 0, 18)
            minBtn.BackgroundTransparency = 1
            minBtn.Text = "—"
            minBtn.Font = Enum.Font.GothamBold
            minBtn.TextSize = 13
            minBtn.TextColor3 = PAL.SubText
            minBtn.ZIndex = 18
            minBtn.Parent = topBar

            local closeLBtn = Instance.new("TextButton")
            closeLBtn.Size = UDim2.new(0, 26, 0, 26)
            closeLBtn.Position = UDim2.new(1, -32, 0, 18)
            closeLBtn.BackgroundTransparency = 1
            closeLBtn.Text = "×"
            closeLBtn.Font = Enum.Font.GothamBold
            closeLBtn.TextSize = 19
            closeLBtn.TextColor3 = PAL.SubText
            closeLBtn.ZIndex = 18
            closeLBtn.Parent = topBar
            closeLBtn.MouseButton1Click:Connect(function()
                alive = false
                winDrag.destroy()
                poolFx.destroy()
                screenGui:Destroy()
            end)

            -- Top divider line
            local topDiv = Instance.new("Frame")
            topDiv.Size = UDim2.new(1, -40, 0, 1)
            topDiv.Position = UDim2.new(0, 20, 0, 62)
            topDiv.BackgroundColor3 = PAL.Border
            topDiv.BackgroundTransparency = 0.45
            topDiv.BorderSizePixel = 0
            topDiv.ZIndex = 15
            topDiv.Parent = content

            -- Center Pill: HUB MULTI-MENUS • AGARTHA NETWORK
            local netPill = Instance.new("TextLabel")
            netPill.Size = UDim2.new(0, 250, 0, 24)
            netPill.Position = UDim2.new(0.5, -125, 0, 72)
            netPill.BackgroundColor3 = PAL.Card
            netPill.BackgroundTransparency = 0.18
            netPill.Text = "HUB MULTI-MENUS  •  AGARTHA NETWORK"
            netPill.Font = Enum.Font.GothamBold
            netPill.TextSize = 9
            netPill.TextColor3 = PAL.SubText
            netPill.ZIndex = 16
            netPill.Parent = content
            Util.corner(netPill, 12)
            Util.stroke(netPill, PAL.Border, 1, 0.35)

            -- =========================
            -- LEFT COLUMN (USER CARD + SETTINGS CARD)
            -- =========================
            local leftCol = Instance.new("Frame")
            leftCol.Size = UDim2.new(0, 218, 1, -118)
            leftCol.Position = UDim2.new(0, 20, 0, 104)
            leftCol.BackgroundTransparency = 1
            leftCol.ZIndex = 15
            leftCol.Parent = content

            -- User Profile Card
            local userCard = Instance.new("Frame")
            userCard.Size = UDim2.new(1, 0, 0, 104)
            userCard.BackgroundColor3 = PAL.Card
            userCard.BackgroundTransparency = 0.16
            userCard.ZIndex = 15
            userCard.Parent = leftCol
            Util.corner(userCard, 12)
            Util.stroke(userCard, PAL.Border, 1, 0.32)

            local av = Instance.new("ImageLabel")
            av.Size = UDim2.new(0, 44, 0, 44)
            av.Position = UDim2.new(0, 12, 0, 12)
            av.BackgroundColor3 = PAL.Input
            av.BorderSizePixel = 0
            av.ZIndex = 16
            av.Parent = userCard
            Util.corner(av, 22)
            Util.stroke(av, PAL.Neon, 1.6, 0.12)
            task.spawn(function()
                local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                if lp then
                    local okT, url = pcall(function()
                        return Util.Services.Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                    end)
                    if okT and url and av and av.Parent then av.Image = url end
                end
            end)

            local uName = Instance.new("TextLabel")
            uName.Size = UDim2.new(1, -68, 0, 18)
            uName.Position = UDim2.new(0, 64, 0, 14)
            uName.BackgroundTransparency = 1
            uName.Text = tostring(account.username or "Usuario")
            uName.Font = Enum.Font.GothamBlack
            uName.TextSize = 13
            uName.TextColor3 = PAL.Text
            uName.TextXAlignment = Enum.TextXAlignment.Left
            uName.TextTruncate = Enum.TextTruncate.AtEnd
            uName.ZIndex = 16
            uName.Parent = userCard

            local uPlan = Instance.new("TextLabel")
            uPlan.Size = UDim2.new(1, -68, 0, 14)
            uPlan.Position = UDim2.new(0, 64, 0, 34)
            uPlan.BackgroundTransparency = 1
            uPlan.Text = "Plano: " .. tostring(account.tier or "Premium")
            uPlan.Font = Enum.Font.GothamSemibold
            uPlan.TextSize = 10
            uPlan.TextColor3 = PAL.Gold
            uPlan.TextXAlignment = Enum.TextXAlignment.Left
            uPlan.TextTruncate = Enum.TextTruncate.AtEnd
            uPlan.ZIndex = 16
            uPlan.Parent = userCard

            local uDiv = Instance.new("Frame")
            uDiv.Size = UDim2.new(1, -24, 0, 1)
            uDiv.Position = UDim2.new(0, 12, 0, 68)
            uDiv.BackgroundColor3 = PAL.Border
            uDiv.BackgroundTransparency = 0.45
            uDiv.BorderSizePixel = 0
            uDiv.ZIndex = 16
            uDiv.Parent = userCard

            local hwidLbl = Instance.new("TextLabel")
            hwidLbl.Size = UDim2.new(1, -24, 0, 18)
            hwidLbl.Position = UDim2.new(0, 12, 0, 76)
            hwidLbl.BackgroundTransparency = 1
            hwidLbl.Text = "HWID: Verificado ✓"
            hwidLbl.Font = Enum.Font.GothamSemibold
            hwidLbl.TextSize = 10
            hwidLbl.TextColor3 = PAL.Online
            hwidLbl.TextXAlignment = Enum.TextXAlignment.Left
            hwidLbl.ZIndex = 16
            hwidLbl.Parent = userCard

            -- Settings Card
            local setCard = Instance.new("Frame")
            setCard.Size = UDim2.new(1, 0, 1, -114)
            setCard.Position = UDim2.new(0, 0, 0, 114)
            setCard.BackgroundColor3 = PAL.Card
            setCard.BackgroundTransparency = 0.16
            setCard.ZIndex = 15
            setCard.Parent = leftCol
            Util.corner(setCard, 12)
            Util.stroke(setCard, PAL.Border, 1, 0.32)

            local toggleStates = {
                autoInject = false,
                silentMode = false,
                closeOnLaunch = true,
            }

            local function mkToggleRow(yPos, labelText, key)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, -24, 0, 26)
                row.Position = UDim2.new(0, 12, 0, yPos)
                row.BackgroundTransparency = 1
                row.ZIndex = 16
                row.Parent = setCard

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -46, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = labelText
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextSize = 11
                lbl.TextColor3 = PAL.Text
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.ZIndex = 16
                lbl.Parent = row

                local sw = Instance.new("TextButton")
                sw.Size = UDim2.new(0, 38, 0, 20)
                sw.Position = UDim2.new(1, -38, 0.5, -10)
                sw.BackgroundColor3 = toggleStates[key] and PAL.Neon or PAL.Input
                sw.Text = ""
                sw.AutoButtonColor = false
                sw.ZIndex = 17
                sw.Parent = row
                Util.corner(sw, 10)
                Util.stroke(sw, PAL.Border, 1, 0.35)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 14, 0, 14)
                knob.Position = toggleStates[key] and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
                knob.BackgroundColor3 = PAL.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 18
                knob.Parent = sw
                Util.corner(knob, 7)

                sw.MouseButton1Click:Connect(function()
                    toggleStates[key] = not toggleStates[key]
                    local on = toggleStates[key]
                    Util.tween(sw, 0.14, { BackgroundColor3 = on and PAL.Neon or PAL.Input })
                    Util.tween(knob, 0.14, { Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) })
                end)
            end

            mkToggleRow(14, "Auto-injetar ao iniciar", "autoInject")
            mkToggleRow(48, "Modo silencioso", "silentMode")
            mkToggleRow(82, "Fechar ao iniciar", "closeOnLaunch")

            -- Method Selector
            local methods = { "Padrao (Seguro)", "Rapido (Direto)", "Furtivo (Stealth)" }
            local methodIdx = 1
            local methodBtn = Instance.new("TextButton")
            methodBtn.Size = UDim2.new(1, -24, 0, 30)
            methodBtn.Position = UDim2.new(0, 12, 0, 122)
            methodBtn.BackgroundColor3 = PAL.Input
            methodBtn.BackgroundTransparency = 0.15
            methodBtn.Text = "Metodo: " .. methods[methodIdx] .. "  ▾"
            methodBtn.Font = Enum.Font.GothamSemibold
            methodBtn.TextSize = 10
            methodBtn.TextColor3 = PAL.SubText
            methodBtn.AutoButtonColor = false
            methodBtn.ZIndex = 17
            methodBtn.Parent = setCard
            Util.corner(methodBtn, 8)
            Util.stroke(methodBtn, PAL.Border, 1, 0.35)
            methodBtn.MouseButton1Click:Connect(function()
                methodIdx = (methodIdx % #methods) + 1
                methodBtn.Text = "Metodo: " .. methods[methodIdx] .. "  ▾"
            end)

            -- Game Detected Status
            local gameFoot = Instance.new("TextLabel")
            gameFoot.Size = UDim2.new(1, -24, 0, 34)
            gameFoot.Position = UDim2.new(0, 12, 1, -42)
            gameFoot.BackgroundTransparency = 1
            gameFoot.Text = "Jogo Detectado • Pronto\n" .. tostring(Detected.gameName or "Roblox")
            gameFoot.Font = Enum.Font.GothamBold
            gameFoot.TextSize = 10
            gameFoot.TextColor3 = PAL.Text
            gameFoot.TextXAlignment = Enum.TextXAlignment.Left
            gameFoot.TextWrapped = true
            gameFoot.ZIndex = 16
            gameFoot.Parent = setCard

            -- =========================
            -- CENTER COLUMN (SELECIONE O MENU PARA INJETAR)
            -- =========================
            local centerCol = Instance.new("Frame")
            centerCol.Size = UDim2.new(0, 364, 1, -118)
            centerCol.Position = UDim2.new(0, 250, 0, 104)
            centerCol.BackgroundTransparency = 1
            centerCol.ZIndex = 15
            centerCol.Parent = content

            local selHdr = Instance.new("TextLabel")
            selHdr.Size = UDim2.new(1, 0, 0, 16)
            selHdr.BackgroundTransparency = 1
            selHdr.Text = "SELECIONE O MENU PARA INJETAR:"
            selHdr.Font = Enum.Font.GothamBold
            selHdr.TextSize = 10
            selHdr.TextColor3 = PAL.SubText
            selHdr.TextXAlignment = Enum.TextXAlignment.Left
            selHdr.ZIndex = 16
            selHdr.Parent = centerCol

            -- Card 1: TEMPOHUB (Active, Glowing Purple)
            local thCard = Instance.new("Frame")
            thCard.Size = UDim2.new(0, 134, 0, 246)
            thCard.Position = UDim2.new(0, 0, 0, 24)
            thCard.BackgroundColor3 = PAL.Card
            thCard.BackgroundTransparency = 0.08
            thCard.ZIndex = 16
            thCard.Parent = centerCol
            Util.corner(thCard, 12)
            Util.stroke(thCard, PAL.NeonBright, 1.8, 0.08)
            applyGradient(thCard, Color3.fromRGB(46, 26, 84), Color3.fromRGB(22, 18, 40), 90)

            local thTitle = Instance.new("TextLabel")
            thTitle.Size = UDim2.new(1, -12, 0, 20)
            thTitle.Position = UDim2.new(0, 6, 0, 14)
            thTitle.BackgroundTransparency = 1
            thTitle.Text = "TEMPOHUB"
            thTitle.Font = Enum.Font.GothamBlack
            thTitle.TextSize = 14
            thTitle.TextColor3 = PAL.Text
            thTitle.ZIndex = 17
            thTitle.Parent = thCard

            local thSub = Instance.new("TextLabel")
            thSub.Size = UDim2.new(1, -12, 0, 12)
            thSub.Position = UDim2.new(0, 6, 0, 35)
            thSub.BackgroundTransparency = 1
            thSub.Text = "Multifuncional • v" .. verStr
            thSub.Font = Enum.Font.Gotham
            thSub.TextSize = 9
            thSub.TextColor3 = PAL.SubText
            thSub.ZIndex = 17
            thSub.Parent = thCard

            local thBadge = Instance.new("TextLabel")
            thBadge.Size = UDim2.new(1, -20, 0, 20)
            thBadge.Position = UDim2.new(0, 10, 0, 56)
            thBadge.BackgroundColor3 = PAL.Neon
            thBadge.BackgroundTransparency = 0.72
            thBadge.Text = "ATIVO • DISPONIVEL"
            thBadge.Font = Enum.Font.GothamBold
            thBadge.TextSize = 8
            thBadge.TextColor3 = PAL.Text
            thBadge.ZIndex = 17
            thBadge.Parent = thCard
            Util.corner(thBadge, 10)
            Util.stroke(thBadge, PAL.NeonBright, 1, 0.3)

            local thOpt = Instance.new("TextLabel")
            thOpt.Size = UDim2.new(1, -16, 0, 22)
            thOpt.Position = UDim2.new(0, 8, 0, 92)
            thOpt.BackgroundColor3 = PAL.BgDeep
            thOpt.BackgroundTransparency = 0.35
            thOpt.Text = "Otimizado • 100% Funcional"
            thOpt.Font = Enum.Font.GothamSemibold
            thOpt.TextSize = 8
            thOpt.TextColor3 = PAL.SubText
            thOpt.ZIndex = 17
            thOpt.Parent = thCard
            Util.corner(thOpt, 6)

            local thReady = Instance.new("TextLabel")
            thReady.Size = UDim2.new(1, -16, 0, 40)
            thReady.Position = UDim2.new(0, 8, 0, 122)
            thReady.BackgroundColor3 = PAL.BgDeep
            thReady.BackgroundTransparency = 0.35
            thReady.Text = "Jogo Detectado • Pronto\npara carregar (100%)"
            thReady.Font = Enum.Font.Gotham
            thReady.TextSize = 9
            thReady.TextColor3 = PAL.Text
            thReady.TextWrapped = true
            thReady.ZIndex = 17
            thReady.Parent = thCard
            Util.corner(thReady, 8)
            Util.stroke(thReady, PAL.Border, 1, 0.45)

            local launchBtn = Instance.new("TextButton")
            launchBtn.Size = UDim2.new(1, -16, 0, 44)
            launchBtn.Position = UDim2.new(0, 8, 1, -54)
            launchBtn.BackgroundColor3 = PAL.Neon
            launchBtn.Text = "⚡ INICIAR TEMPOHUB\nCARREGAR PAINEL"
            launchBtn.Font = Enum.Font.GothamBlack
            launchBtn.TextSize = 9
            launchBtn.TextColor3 = PAL.Text
            launchBtn.AutoButtonColor = false
            launchBtn.ZIndex = 18
            launchBtn.Parent = thCard
            Util.corner(launchBtn, 9)
            Util.stroke(launchBtn, PAL.NeonBright, 1.2, 0.15)
            applyGradient(launchBtn, PAL.Neon, PAL.NeonPink, 0)

            -- Helper for Coming Soon cards
            local function mkSoonCard(xPos, iconTxt, titleTxt, descTxt)
                local c = Instance.new("Frame")
                c.Size = UDim2.new(0, 106, 0, 246)
                c.Position = UDim2.new(0, xPos, 0, 24)
                c.BackgroundColor3 = PAL.CardMuted
                c.BackgroundTransparency = 0.22
                c.ZIndex = 16
                c.Parent = centerCol
                Util.corner(c, 12)
                Util.stroke(c, PAL.Border, 1, 0.45)

                local ic = Instance.new("TextLabel")
                ic.Size = UDim2.new(1, 0, 0, 32)
                ic.Position = UDim2.new(0, 0, 0, 18)
                ic.BackgroundTransparency = 1
                ic.Text = iconTxt
                ic.Font = Enum.Font.GothamBold
                ic.TextSize = 22
                ic.TextColor3 = PAL.MutedText
                ic.ZIndex = 17
                ic.Parent = c

                local t1 = Instance.new("TextLabel")
                t1.Size = UDim2.new(1, -12, 0, 16)
                t1.Position = UDim2.new(0, 6, 0, 58)
                t1.BackgroundTransparency = 1
                t1.Text = "EM BREVE"
                t1.Font = Enum.Font.GothamBlack
                t1.TextSize = 11
                t1.TextColor3 = PAL.SubText
                t1.ZIndex = 17
                t1.Parent = c

                local t2 = Instance.new("TextLabel")
                t2.Size = UDim2.new(1, -12, 0, 12)
                t2.Position = UDim2.new(0, 6, 0, 74)
                t2.BackgroundTransparency = 1
                t2.Text = "COMING SOON"
                t2.Font = Enum.Font.GothamBold
                t2.TextSize = 8
                t2.TextColor3 = PAL.MutedText
                t2.ZIndex = 17
                t2.Parent = c

                local d1 = Instance.new("TextLabel")
                d1.Size = UDim2.new(1, -14, 0, 34)
                d1.Position = UDim2.new(0, 7, 0, 106)
                d1.BackgroundTransparency = 1
                d1.Text = titleTxt
                d1.Font = Enum.Font.GothamBold
                d1.TextSize = 9
                d1.TextColor3 = PAL.Text
                d1.TextWrapped = true
                d1.ZIndex = 17
                d1.Parent = c

                local d2 = Instance.new("TextLabel")
                d2.Size = UDim2.new(1, -14, 0, 30)
                d2.Position = UDim2.new(0, 7, 0, 142)
                d2.BackgroundTransparency = 1
                d2.Text = descTxt
                d2.Font = Enum.Font.Gotham
                d2.TextSize = 8
                d2.TextColor3 = PAL.MutedText
                d2.TextWrapped = true
                d2.ZIndex = 17
                d2.Parent = c

                local disBtn = Instance.new("TextLabel")
                disBtn.Size = UDim2.new(1, -16, 0, 32)
                disBtn.Position = UDim2.new(0, 8, 1, -44)
                disBtn.BackgroundColor3 = PAL.Input
                disBtn.BackgroundTransparency = 0.35
                disBtn.Text = "EM BREVE"
                disBtn.Font = Enum.Font.GothamBold
                disBtn.TextSize = 9
                disBtn.TextColor3 = PAL.MutedText
                disBtn.ZIndex = 17
                disBtn.Parent = c
                Util.corner(disBtn, 8)
                Util.stroke(disBtn, PAL.Border, 1, 0.55)
            end

            mkSoonCard(144, "🔒", "Novo Menu em\nDesenvolvimento", "Mais novidades em breve...")
            mkSoonCard(258, "🕒", "Proxima\nAtualizacao", "Modulo em Breve...")

            -- Bottom Progress Bar
            local progLbl = Instance.new("TextLabel")
            progLbl.Size = UDim2.new(0.75, 0, 0, 16)
            progLbl.Position = UDim2.new(0, 0, 0, 286)
            progLbl.BackgroundTransparency = 1
            progLbl.Text = "Carregando modulos do TempoHub"
            progLbl.Font = Enum.Font.GothamSemibold
            progLbl.TextSize = 11
            progLbl.TextColor3 = PAL.Text
            progLbl.TextXAlignment = Enum.TextXAlignment.Left
            progLbl.ZIndex = 16
            progLbl.Parent = centerCol

            local progPct = Instance.new("TextLabel")
            progPct.Size = UDim2.new(0.25, 0, 0, 16)
            progPct.Position = UDim2.new(0.75, 0, 0, 286)
            progPct.BackgroundTransparency = 1
            progPct.Text = "• 100%"
            progPct.Font = Enum.Font.GothamBold
            progPct.TextSize = 11
            progPct.TextColor3 = PAL.Text
            progPct.TextXAlignment = Enum.TextXAlignment.Right
            progPct.ZIndex = 16
            progPct.Parent = centerCol

            local progTrack = Instance.new("Frame")
            progTrack.Size = UDim2.new(1, 0, 0, 8)
            progTrack.Position = UDim2.new(0, 0, 0, 308)
            progTrack.BackgroundColor3 = PAL.Input
            progTrack.BorderSizePixel = 0
            progTrack.ZIndex = 16
            progTrack.Parent = centerCol
            Util.corner(progTrack, 4)

            local progFill = Instance.new("Frame")
            progFill.Size = UDim2.new(1, 0, 1, 0)
            progFill.BackgroundColor3 = PAL.Neon
            progFill.BorderSizePixel = 0
            progFill.ZIndex = 17
            progFill.Parent = progTrack
            Util.corner(progFill, 4)
            applyGradient(progFill, PAL.Neon, PAL.NeonPink, 0)

            local footLinks = Instance.new("TextLabel")
            footLinks.Size = UDim2.new(1, 0, 0, 16)
            footLinks.Position = UDim2.new(0, 0, 0, 326)
            footLinks.BackgroundTransparency = 1
            footLinks.Text = "Reiniciar deteccao  •  Abrir pasta de scripts  •  Suporte"
            footLinks.Font = Enum.Font.Gotham
            footLinks.TextSize = 9
            footLinks.TextColor3 = PAL.MutedText
            footLinks.ZIndex = 16
            footLinks.Parent = centerCol

            -- =========================
            -- RIGHT COLUMN (NOSSA LOGO VELYCH NO LUGAR DO PERSONAGEM + BOTOES RODAPE)
            -- =========================
            local rightCol = Instance.new("Frame")
            rightCol.Size = UDim2.new(0, 168, 1, -118)
            rightCol.Position = UDim2.new(1, -188, 0, 104)
            rightCol.BackgroundTransparency = 1
            rightCol.ZIndex = 15
            rightCol.Parent = content

            -- Brand Emblem Showcase Card (substituindo o personagem flutuante)
            local brandBox = Instance.new("Frame")
            brandBox.Size = UDim2.new(1, 0, 0, 270)
            brandBox.Position = UDim2.new(0, 0, 0, 24)
            brandBox.BackgroundColor3 = PAL.Card
            brandBox.BackgroundTransparency = 0.24
            brandBox.ZIndex = 15
            brandBox.Parent = rightCol
            Util.corner(brandBox, 14)
            Util.stroke(brandBox, PAL.Neon, 1.2, 0.35)
            applyGradient(brandBox, Color3.fromRGB(42, 22, 78), Color3.fromRGB(18, 15, 34), 135)

            -- Outer neon ring around logo
            local ring = Instance.new("Frame")
            ring.Size = UDim2.new(0, 108, 0, 108)
            ring.Position = UDim2.new(0.5, -54, 0, 42)
            ring.BackgroundColor3 = PAL.Neon
            ring.BackgroundTransparency = 0.86
            ring.ZIndex = 16
            ring.Parent = brandBox
            Util.corner(ring, 54)
            Util.stroke(ring, PAL.NeonBright, 1.6, 0.25)

            -- Nossa Logo oficial do Velych
            Tokens.makeLogoBadge(ring, THEME, 76, UDim2.new(0.5, -38, 0.5, -38))

            local bName = Instance.new("TextLabel")
            bName.Size = UDim2.new(1, -16, 0, 22)
            bName.Position = UDim2.new(0, 8, 0, 166)
            bName.BackgroundTransparency = 1
            bName.Text = "VELYCH"
            bName.Font = Enum.Font.GothamBlack
            bName.TextSize = 18
            bName.TextColor3 = PAL.Text
            bName.ZIndex = 17
            bName.Parent = brandBox

            local bTag = Instance.new("TextLabel")
            bTag.Size = UDim2.new(1, -16, 0, 14)
            bTag.Position = UDim2.new(0, 8, 0, 189)
            bTag.BackgroundTransparency = 1
            bTag.Text = "BEYOND THE LIMITS"
            bTag.Font = Enum.Font.GothamBold
            bTag.TextSize = 8
            bTag.TextColor3 = PAL.NeonBright
            bTag.ZIndex = 17
            bTag.Parent = brandBox

            local bVer = Instance.new("TextLabel")
            bVer.Size = UDim2.new(0, 120, 0, 22)
            bVer.Position = UDim2.new(0.5, -60, 1, -38)
            bVer.BackgroundColor3 = PAL.BgDeep
            bVer.BackgroundTransparency = 0.3
            bVer.Text = "AGARTHA NETWORK"
            bVer.Font = Enum.Font.GothamBold
            bVer.TextSize = 8
            bVer.TextColor3 = PAL.SubText
            bVer.ZIndex = 17
            bVer.Parent = brandBox
            Util.corner(bVer, 11)
            Util.stroke(bVer, PAL.Border, 1, 0.4)

            -- Bottom Right Pill: Discord Oficial | Guia | Suporte
            local actBar = Instance.new("Frame")
            actBar.Size = UDim2.new(1, 0, 0, 34)
            actBar.Position = UDim2.new(0, 0, 1, -36)
            actBar.BackgroundColor3 = PAL.Card
            actBar.BackgroundTransparency = 0.14
            actBar.ZIndex = 16
            actBar.Parent = rightCol
            Util.corner(actBar, 10)
            Util.stroke(actBar, PAL.Border, 1, 0.32)

            local discBtn = Instance.new("TextButton")
            discBtn.Size = UDim2.new(1, -12, 1, -6)
            discBtn.Position = UDim2.new(0, 6, 0, 3)
            discBtn.BackgroundTransparency = 1
            discBtn.Text = "💬 Discord  •  Guia  •  Suporte"
            discBtn.Font = Enum.Font.GothamSemibold
            discBtn.TextSize = 9
            discBtn.TextColor3 = PAL.SubText
            discBtn.ZIndex = 17
            discBtn.Parent = actBar
            discBtn.MouseButton1Click:Connect(function()
                if copyDiscord() then
                    discBtn.Text = "✓ Link do Discord copiado!"
                    discBtn.TextColor3 = PAL.Online
                    task.delay(2, function()
                        if discBtn and discBtn.Parent then
                            discBtn.Text = "💬 Discord  •  Guia  •  Suporte"
                            discBtn.TextColor3 = PAL.SubText
                        end
                    end)
                end
            end)

            -- Launch Action
            local selectedTab = Detected.tabName or "Principal"
            local openPiano = Detected.isPiano == true
            local launching = false

            local function doLaunch()
                if launching then return end
                launching = true
                launchBtn.Text = "CARREGANDO...\nAGUARDE"
                progLbl.Text = "Injetando TempoHub no jogo..."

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

                local capsuleApi = createCapsule(screenGui, THEME, nil, function()
                    if opts.OnToggleCapsule then opts.OnToggleCapsule() end
                end)
                if onComplete then
                    onComplete(account, selectedTab, openPiano, capsuleApi)
                end
            end

            launchBtn.MouseButton1Click:Connect(doLaunch)
            minBtn.MouseButton1Click:Connect(doLaunch)
        end

        -- =========================
        -- VIEW 1: PORTAL DE LOGIN (CENTRALIZADO)
        -- =========================
        -- Top Status Pill
        local loginPill = Instance.new("Frame")
        loginPill.Size = UDim2.new(0, 232, 0, 22)
        loginPill.Position = UDim2.new(1, -274, 0, 12)
        loginPill.BackgroundColor3 = PAL.Card
        loginPill.BackgroundTransparency = 0.18
        loginPill.ZIndex = 16
        loginPill.Parent = content
        Util.corner(loginPill, 11)
        Util.stroke(loginPill, PAL.Border, 1, 0.35)

        local lpDot = Instance.new("Frame")
        lpDot.Size = UDim2.new(0, 6, 0, 6)
        lpDot.Position = UDim2.new(0, 9, 0.5, -3)
        lpDot.BackgroundColor3 = PAL.Online
        lpDot.BorderSizePixel = 0
        lpDot.ZIndex = 17
        lpDot.Parent = loginPill
        Util.corner(lpDot, 3)

        local lpTxt = Instance.new("TextLabel")
        lpTxt.Size = UDim2.new(1, -20, 1, 0)
        lpTxt.Position = UDim2.new(0, 19, 0, 0)
        lpTxt.BackgroundTransparency = 1
        lpTxt.Text = "Servidor: Online • Latencia: 22ms"
        lpTxt.Font = Enum.Font.GothamSemibold
        lpTxt.TextSize = 9
        lpTxt.TextColor3 = PAL.SubText
        lpTxt.TextXAlignment = Enum.TextXAlignment.Left
        lpTxt.ZIndex = 17
        lpTxt.Parent = loginPill

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0, 26, 0, 26)
        closeBtn.Position = UDim2.new(1, -34, 0, 10)
        closeBtn.BackgroundTransparency = 1
        closeBtn.Text = "×"
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 18
        closeBtn.TextColor3 = PAL.SubText
        closeBtn.ZIndex = 20
        closeBtn.Parent = content
        closeBtn.MouseButton1Click:Connect(function()
            alive = false
            winDrag.destroy()
            poolFx.destroy()
            screenGui:Destroy()
        end)

        -- Brand Logo + Title
        local brandRow = Instance.new("Frame")
        brandRow.Size = UDim2.new(0, 240, 0, 52)
        brandRow.Position = UDim2.new(0.5, -120, 0, 44)
        brandRow.BackgroundTransparency = 1
        brandRow.ZIndex = 16
        brandRow.Parent = content

        Tokens.makeLogoBadge(brandRow, THEME, 48, UDim2.new(0, 4, 0, 2))

        local bTitle = Instance.new("TextLabel")
        bTitle.Size = UDim2.new(0, 180, 0, 28)
        bTitle.Position = UDim2.new(0, 60, 0, 4)
        bTitle.BackgroundTransparency = 1
        bTitle.Text = "VELYCH"
        bTitle.Font = Enum.Font.GothamBlack
        bTitle.TextSize = 26
        bTitle.TextColor3 = PAL.Text
        bTitle.TextXAlignment = Enum.TextXAlignment.Left
        bTitle.ZIndex = 16
        bTitle.Parent = brandRow

        local bSub = Instance.new("TextLabel")
        bSub.Size = UDim2.new(0, 180, 0, 14)
        bSub.Position = UDim2.new(0, 62, 0, 34)
        bSub.BackgroundTransparency = 1
        bSub.Text = "BEYOND THE LIMITS"
        bSub.Font = Enum.Font.GothamBold
        bSub.TextSize = 9
        bSub.TextColor3 = PAL.NeonBright
        bSub.TextXAlignment = Enum.TextXAlignment.Left
        bSub.ZIndex = 16
        bSub.Parent = brandRow

        -- Sub-banner: PORTAL DE LOGIN • CLIENT
        local subBanner = Instance.new("Frame")
        subBanner.Size = UDim2.new(1, -64, 0, 42)
        subBanner.Position = UDim2.new(0, 32, 0, 108)
        subBanner.BackgroundColor3 = PAL.Card
        subBanner.BackgroundTransparency = 0.22
        subBanner.ZIndex = 16
        subBanner.Parent = content
        Util.corner(subBanner, 10)
        Util.stroke(subBanner, PAL.Neon, 1, 0.45)

        local sbT1 = Instance.new("TextLabel")
        sbT1.Size = UDim2.new(1, -16, 0, 16)
        sbT1.Position = UDim2.new(0, 8, 0, 6)
        sbT1.BackgroundTransparency = 1
        sbT1.Text = "PORTAL DE LOGIN  •  CLIENT v" .. verStr
        sbT1.Font = Enum.Font.GothamBlack
        sbT1.TextSize = 11
        sbT1.TextColor3 = PAL.Text
        sbT1.ZIndex = 17
        sbT1.Parent = subBanner

        local sbT2 = Instance.new("TextLabel")
        sbT2.Size = UDim2.new(1, -16, 0, 14)
        sbT2.Position = UDim2.new(0, 8, 0, 23)
        sbT2.BackgroundTransparency = 1
        sbT2.Text = "Acesse sua conta para iniciar o painel"
        sbT2.Font = Enum.Font.Gotham
        sbT2.TextSize = 10
        sbT2.TextColor3 = PAL.SubText
        sbT2.ZIndex = 17
        sbT2.Parent = subBanner

        -- Form Input Builder
        local function mkLabeledInput(yPos, labelLeft, labelRight, placeholder, iconTxt, isPass)
            local l1 = Instance.new("TextLabel")
            l1.Size = UDim2.new(0.55, 0, 0, 14)
            l1.Position = UDim2.new(0, 32, 0, yPos)
            l1.BackgroundTransparency = 1
            l1.Text = labelLeft
            l1.Font = Enum.Font.GothamSemibold
            l1.TextSize = 10
            l1.TextColor3 = PAL.Text
            l1.TextXAlignment = Enum.TextXAlignment.Left
            l1.ZIndex = 16
            l1.Parent = content

            if labelRight then
                local l2 = Instance.new("TextLabel")
                l2.Size = UDim2.new(0.45, -32, 0, 14)
                l2.Position = UDim2.new(0.55, 0, 0, yPos)
                l2.BackgroundTransparency = 1
                l2.Text = labelRight
                l2.Font = Enum.Font.Gotham
                l2.TextSize = 9
                l2.TextColor3 = PAL.MutedText
                l2.TextXAlignment = Enum.TextXAlignment.Right
                l2.ZIndex = 16
                l2.Parent = content
            end

            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, -64, 0, 36)
            wrap.Position = UDim2.new(0, 32, 0, yPos + 18)
            wrap.BackgroundColor3 = PAL.Input
            wrap.BackgroundTransparency = 0.12
            wrap.ZIndex = 16
            wrap.Parent = content
            Util.corner(wrap, 8)
            local st = Util.stroke(wrap, PAL.Border, 1, 0.35)

            local ic = Instance.new("TextLabel")
            ic.Size = UDim2.new(0, 28, 1, 0)
            ic.Position = UDim2.new(0, 4, 0, 0)
            ic.BackgroundTransparency = 1
            ic.Text = iconTxt
            ic.Font = Enum.Font.GothamBold
            ic.TextSize = 12
            ic.TextColor3 = PAL.SubText
            ic.ZIndex = 17
            ic.Parent = wrap

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, isPass and -64 or -38, 1, 0)
            box.Position = UDim2.new(0, 32, 0, 0)
            box.BackgroundTransparency = 1
            box.PlaceholderText = placeholder
            box.Text = ""
            box.Font = Enum.Font.Gotham
            box.TextSize = 11
            box.TextColor3 = PAL.Text
            box.PlaceholderColor3 = PAL.MutedText
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.ClearTextOnFocus = false
            box.ZIndex = 17
            box.Parent = wrap

            box.Focused:Connect(function() Util.tween(st, 0.14, { Color = PAL.NeonBright, Transparency = 0.05 }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = PAL.Border, Transparency = 0.35 }) end)

            return box
        end

        local userIn = mkLabeledInput(164, "Usuario ou E-mail", nil, "Digite seu usuario ou e-mail...", "👤", false)
        userIn.Text = Auth.lastUser or ""

        local passIn = mkLabeledInput(226, "Senha", "Esqueceu a senha?", "Digite sua senha...", "🔒", true)
        local keyIn = mkLabeledInput(288, "Chave de Acesso / Key", "Ative sua chave de acesso", "Insira sua key (opcional)...", "🔑", false)

        -- Remember me row
        local rememberMe = true
        local remBtn = Instance.new("TextButton")
        remBtn.Size = UDim2.new(0, 140, 0, 20)
        remBtn.Position = UDim2.new(0, 32, 0, 350)
        remBtn.BackgroundTransparency = 1
        remBtn.Text = ""
        remBtn.ZIndex = 17
        remBtn.Parent = content

        local remBox = Instance.new("TextLabel")
        remBox.Size = UDim2.new(0, 16, 0, 16)
        remBox.Position = UDim2.new(0, 0, 0, 2)
        remBox.BackgroundColor3 = PAL.Neon
        remBox.Text = "✓"
        remBox.Font = Enum.Font.GothamBlack
        remBox.TextSize = 11
        remBox.TextColor3 = PAL.Text
        remBox.ZIndex = 17
        remBox.Parent = remBtn
        Util.corner(remBox, 4)

        local remTxt = Instance.new("TextLabel")
        remTxt.Size = UDim2.new(1, -24, 1, 0)
        remTxt.Position = UDim2.new(0, 24, 0, 0)
        remTxt.BackgroundTransparency = 1
        remTxt.Text = "Lembrar-me"
        remTxt.Font = Enum.Font.GothamSemibold
        remTxt.TextSize = 10
        remTxt.TextColor3 = PAL.Text
        remTxt.TextXAlignment = Enum.TextXAlignment.Left
        remTxt.ZIndex = 17
        remTxt.Parent = remBtn

        remBtn.MouseButton1Click:Connect(function()
            rememberMe = not rememberMe
            remBox.BackgroundColor3 = rememberMe and PAL.Neon or PAL.Input
            remBox.Text = rememberMe and "✓" or ""
        end)

        local saveCredLbl = Instance.new("TextLabel")
        saveCredLbl.Size = UDim2.new(0, 140, 0, 20)
        saveCredLbl.Position = UDim2.new(1, -172, 0, 350)
        saveCredLbl.BackgroundTransparency = 1
        saveCredLbl.Text = "Salvar credenciais"
        saveCredLbl.Font = Enum.Font.Gotham
        saveCredLbl.TextSize = 10
        saveCredLbl.TextColor3 = PAL.MutedText
        saveCredLbl.TextXAlignment = Enum.TextXAlignment.Right
        saveCredLbl.ZIndex = 16
        saveCredLbl.Parent = content

        -- Error / Status Label
        local errLbl = Instance.new("TextLabel")
        errLbl.Size = UDim2.new(1, -64, 0, 16)
        errLbl.Position = UDim2.new(0, 32, 0, 374)
        errLbl.BackgroundTransparency = 1
        errLbl.Text = RemoteConfig.maintenance and ("Aviso: " .. tostring(RemoteConfig.maintenanceMessage or "Manutencao ativa")) or ""
        errLbl.Font = Enum.Font.GothamSemibold
        errLbl.TextSize = 10
        errLbl.TextColor3 = RemoteConfig.maintenance and PAL.Gold or PAL.Danger
        errLbl.TextXAlignment = Enum.TextXAlignment.Center
        errLbl.TextTruncate = Enum.TextTruncate.AtEnd
        errLbl.ZIndex = 16
        errLbl.Parent = content

        -- Primary Neon Button: ENTRAR NO PAINEL
        local submitBtn = Instance.new("TextButton")
        submitBtn.Size = UDim2.new(1, -64, 0, 42)
        submitBtn.Position = UDim2.new(0, 32, 0, 394)
        submitBtn.BackgroundColor3 = PAL.Neon
        submitBtn.Text = "→]  ENTRAR NO PAINEL"
        submitBtn.Font = Enum.Font.GothamBlack
        submitBtn.TextSize = 13
        submitBtn.TextColor3 = PAL.Text
        submitBtn.AutoButtonColor = false
        submitBtn.ZIndex = 17
        submitBtn.Parent = content
        Util.corner(submitBtn, 10)
        Util.stroke(submitBtn, PAL.NeonBright, 1.4, 0.12)
        applyGradient(submitBtn, PAL.Neon, PAL.NeonPink, 0)

        -- Divider OU
        local ouLbl = Instance.new("TextLabel")
        ouLbl.Size = UDim2.new(1, -64, 0, 14)
        ouLbl.Position = UDim2.new(0, 32, 0, 442)
        ouLbl.BackgroundTransparency = 1
        ouLbl.Text = "────────────   OU   ────────────"
        ouLbl.Font = Enum.Font.GothamSemibold
        ouLbl.TextSize = 9
        ouLbl.TextColor3 = PAL.MutedText
        ouLbl.ZIndex = 16
        ouLbl.Parent = content

        -- Secondary Discord Button
        local discordLoginBtn = Instance.new("TextButton")
        discordLoginBtn.Size = UDim2.new(1, -64, 0, 34)
        discordLoginBtn.Position = UDim2.new(0, 32, 0, 460)
        discordLoginBtn.BackgroundColor3 = PAL.Card
        discordLoginBtn.BackgroundTransparency = 0.12
        discordLoginBtn.Text = "💬  Entrar com Discord / Pegar Key"
        discordLoginBtn.Font = Enum.Font.GothamBold
        discordLoginBtn.TextSize = 11
        discordLoginBtn.TextColor3 = PAL.Text
        discordLoginBtn.AutoButtonColor = false
        discordLoginBtn.ZIndex = 17
        discordLoginBtn.Parent = content
        Util.corner(discordLoginBtn, 9)
        Util.stroke(discordLoginBtn, PAL.Border, 1, 0.30)
        discordLoginBtn.MouseButton1Click:Connect(function()
            if copyDiscord() then
                errLbl.TextColor3 = PAL.Online
                errLbl.Text = "Convite do Discord copiado: " .. DISCORD_URL
            else
                errLbl.TextColor3 = PAL.NeonBright
                errLbl.Text = "Discord: " .. DISCORD_URL
            end
        end)

        -- Footer Mode Toggle: Criar Conta / Registrar Key
        local mode = Auth:hasRegisteredAccount() and "login" or "register"

        local footToggle = Instance.new("TextButton")
        footToggle.Size = UDim2.new(1, -64, 0, 22)
        footToggle.Position = UDim2.new(0, 32, 0, 502)
        footToggle.BackgroundTransparency = 1
        footToggle.Font = Enum.Font.GothamSemibold
        footToggle.TextSize = 10
        footToggle.TextColor3 = PAL.NeonBright
        footToggle.ZIndex = 17
        footToggle.Parent = content

        local function syncAuthMode()
            local isReg = (mode == "register")
            submitBtn.Text = isReg and "⚡  CRIAR CONTA / REGISTRAR KEY" or "→]  ENTRAR NO PAINEL"
            footToggle.Text = isReg
                and "Ja tem uma conta? Clique aqui para Entrar"
                or "Nao tem uma conta? Criar Conta / Registrar Key"
        end
        footToggle.MouseButton1Click:Connect(function()
            mode = (mode == "register") and "login" or "register"
            syncAuthMode()
        end)
        syncAuthMode()

        -- Submit Handler
        local authBusy = false
        submitBtn.MouseButton1Click:Connect(function()
            if authBusy then return end
            authBusy = true
            local useReg = (mode == "register") or (keyIn.Text and keyIn.Text:gsub("%s+", "") ~= "")
            errLbl.TextColor3 = PAL.SubText
            errLbl.Text = "Autenticando via TLS..."
            submitBtn.Text = "VALIDANDO..."
            task.spawn(function()
                local ok, res
                if useReg then
                    ok, res = Auth:register(userIn.Text, passIn.Text, keyIn.Text, Detected)
                else
                    ok, res = Auth:login(userIn.Text, passIn.Text, Detected)
                end
                authBusy = false
                if not ok then
                    errLbl.TextColor3 = PAL.Danger
                    errLbl.Text = tostring(res or "Falha no login.")
                    syncAuthMode()
                    return
                end
                if Stats then Stats:recordLogin() end
                task.spawn(function() Auth:sendTelemetry(useReg and "Registro" or "Login", res, Detected) end)
                morphToLauncher(res)
            end)
        end)
    end

    return AuthLauncher
end
