-- VELYCH // UI/AuthLauncher.lua
-- Portal de Login + Velych Launcher (Hub Multi-Menus) + Capsula Flutuante
-- Zero emojis, paleta obsidian-violet fiel ao design oficial, autenticacao segura com pcall/timeout.
return function(ctx)
    local AuthLauncher = {}

    local Util = ctx.Util
    local Tokens = ctx.FrostTokens
    local Themes = ctx.Themes
    local Auth = ctx.Auth
    local Detected = ctx.Detected
    local RemoteConfig = ctx.RemoteConfig or {}
    local Stats = ctx.Stats

    -- Paleta Obsidian Violet (fiel as telas oficiais do Velych)
    local PAL = {
        Bg          = Color3.fromRGB(13, 12, 24),
        BgDeep      = Color3.fromRGB(9, 8, 17),
        Surface     = Color3.fromRGB(20, 19, 36),
        SurfaceAlt  = Color3.fromRGB(25, 23, 44),
        Input       = Color3.fromRGB(26, 25, 46),
        Border      = Color3.fromRGB(56, 50, 92),
        BorderSoft  = Color3.fromRGB(40, 36, 68),
        Accent      = Color3.fromRGB(139, 92, 246),
        AccentDark  = Color3.fromRGB(109, 40, 217),
        AccentGlow  = Color3.fromRGB(192, 132, 252),
        Text        = Color3.fromRGB(244, 245, 255),
        SubText     = Color3.fromRGB(154, 158, 192),
        Muted       = Color3.fromRGB(106, 110, 144),
        Online      = Color3.fromRGB(52, 211, 153),
        Gold        = Color3.fromRGB(250, 204, 21),
        Danger      = Color3.fromRGB(248, 113, 113),
        Discord     = Color3.fromRGB(88, 101, 242),
    }

    local DISCORD_URL = "https://discord.gg/tfbJDjdHMt"
    local MASCOT_VIDEO_URL = "https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/Assets/velych_mascot.mp4"
    local MASCOT_VIDEO_FILE = "Velych_Mascot_v1.mp4"

    local function loadMascotVideoAsset()
        local getAsset = getcustomasset or getsynasset
        if not (getAsset and writefile and isfile) then return nil end
        local ok, asset = pcall(function()
            if not isfile(MASCOT_VIDEO_FILE) then
                local bytes = game:HttpGet(MASCOT_VIDEO_URL)
                if type(bytes) == "string" and #bytes > 1000 then
                    writefile(MASCOT_VIDEO_FILE, bytes)
                end
            end
            if isfile(MASCOT_VIDEO_FILE) then
                return getAsset(MASCOT_VIDEO_FILE)
            end
            return nil
        end)
        return ok and asset or nil
    end

    local function copyDiscord()
        if setclipboard then
            pcall(setclipboard, DISCORD_URL)
            return true
        end
        return false
    end

    local function getRealPingMs()
        local ok, ms = pcall(function()
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            if lp and lp.GetNetworkPing then
                local p = lp:GetNetworkPing()
                if type(p) == "number" and p > 0 then
                    return math.floor(p * 1000 + 0.5)
                end
            end
            local st = game:GetService("Stats")
            local item = st and st.Network and st.Network.ServerStatsItem and st.Network.ServerStatsItem["Data Ping"]
            if item then
                return math.floor(tonumber(item:GetValue()) or 0)
            end
            return 0
        end)
        return (ok and type(ms) == "number" and ms > 0) and ms or 0
    end

    local function formatHwid(raw)
        local s = tostring(raw or "")
        if #s <= 10 then return s ~= "" and s or "Verificado" end
        return s:sub(1, 5) .. "..." .. s:sub(-4)
    end

    local function applyGrad(parent, c1, c2, rot)
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, c1),
            ColorSequenceKeypoint.new(1, c2)
        })
        g.Rotation = rot or 0
        g.Parent = parent
        return g
    end

    -- Logo oficial geometrica VELYCH (monograma V + coroa minimalista, sem gamepad)
    local function makeVelychLogo(parent, size, pos, z)
        z = z or 18
        local holder = Instance.new("Frame")
        holder.Name = "VelychLogo"
        holder.Size = UDim2.new(0, size, 0, size)
        holder.Position = pos
        holder.BackgroundColor3 = Color3.fromRGB(24, 18, 46)
        holder.BorderSizePixel = 0
        holder.ZIndex = z
        holder.Parent = parent
        Util.corner(holder, math.floor(size * 0.24))
        Util.stroke(holder, PAL.AccentGlow, 1.5, 0.18)
        applyGrad(holder, Color3.fromRGB(58, 30, 112), Color3.fromRGB(18, 14, 34), 135)

        -- Linha sutil superior (coroa minimalista)
        local crown = Instance.new("Frame")
        crown.Size = UDim2.new(0.42, 0, 0, math.max(2, math.floor(size * 0.06)))
        crown.Position = UDim2.new(0.29, 0, 0.14, 0)
        crown.BackgroundColor3 = PAL.AccentGlow
        crown.BorderSizePixel = 0
        crown.ZIndex = z + 1
        crown.Parent = holder
        Util.corner(crown, 2)

        -- Monograma V nitido
        local vLbl = Instance.new("TextLabel")
        vLbl.Size = UDim2.new(1, 0, 0.78, 0)
        vLbl.Position = UDim2.new(0, 0, 0.18, 0)
        vLbl.BackgroundTransparency = 1
        vLbl.Text = "V"
        vLbl.Font = Enum.Font.GothamBlack
        vLbl.TextSize = math.floor(size * 0.60)
        vLbl.TextColor3 = PAL.Text
        vLbl.ZIndex = z + 2
        vLbl.Parent = holder

        return holder
    end

    -- Cantoneiras neon sutis nos 4 cantos da janela
    local function addCornerBrackets(parent, z)
        local function seg(sz, pos)
            local f = Instance.new("Frame")
            f.Size = sz
            f.Position = pos
            f.BackgroundColor3 = PAL.AccentGlow
            f.BackgroundTransparency = 0.15
            f.BorderSizePixel = 0
            f.ZIndex = z or 25
            f.Parent = parent
            Util.corner(f, 1)
        end
        seg(UDim2.new(0, 28, 0, 2), UDim2.new(0, 12, 0, 0))
        seg(UDim2.new(0, 2, 0, 28), UDim2.new(0, 0, 0, 12))
        seg(UDim2.new(0, 28, 0, 2), UDim2.new(1, -40, 1, -2))
        seg(UDim2.new(0, 2, 0, 28), UDim2.new(1, -2, 1, -40))
    end

    local function createCapsule(screenGui, THEME, logoFn, onToggleMain, onQuickSearch)
        local cap = Instance.new("TextButton")
        cap.Name = "Velych_FloatingCapsule"
        cap.Size = UDim2.new(0, 168, 0, 38)
        cap.Position = UDim2.new(0, 14, 0, 14)
        cap.BackgroundColor3 = PAL.Bg
        cap.BackgroundTransparency = 0.08
        cap.Text = ""
        cap.AutoButtonColor = false
        cap.ClipsDescendants = true
        cap.ZIndex = 70
        cap.Parent = screenGui
        Util.corner(cap, 19)
        local capStroke = Util.stroke(cap, PAL.Accent, 1.4, 0.18)

        makeVelychLogo(cap, 24, UDim2.new(0, 7, 0.5, -12), 72)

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
        subLbl.TextColor3 = PAL.AccentGlow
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
            Util.tween(cap, 0.16, { BackgroundTransparency = 0.08, Size = UDim2.new(0, 168, 0, 38) })
            Util.tween(capStroke, 0.16, { Transparency = 0.18 })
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
                stateDot.BackgroundColor3 = isOpen and PAL.Online or PAL.AccentGlow
            end,
            setVisible = function(v) cap.Visible = v end,
            refreshTheme = function(t)
                THEME = t
                cap.BackgroundColor3 = t.Bg or PAL.Bg
                capStroke.Color = t.Accent or PAL.Accent
                titleLbl.TextColor3 = t.Text or PAL.Text
                subLbl.TextColor3 = t.Accent2 or t.Accent or PAL.AccentGlow
                chev.TextColor3 = t.SubText or PAL.SubText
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
        local onComplete = opts.OnComplete

        local alive = true
        local verStr = tostring(Tokens.Version or "4.2.8")
        local wLogin, hLogin = Tokens.computeResponsiveWindowSize(412, 462, 1.0)

        local win = Instance.new("Frame")
        win.Name = "Velych_UnifiedOpeningWindow"
        win.Size = UDim2.new(0, math.floor(wLogin * 0.94), 0, math.floor(hLogin * 0.94))
        win.Position = UDim2.new(0.5, -math.floor(wLogin * 0.47), 0.5, -math.floor(hLogin * 0.47))
        win.BackgroundColor3 = PAL.Bg
        win.BackgroundTransparency = 0.04
        win.ClipsDescendants = true
        win.Active = true
        win.ZIndex = 10
        win.Parent = screenGui
        Util.corner(win, 14)
        Util.stroke(win, PAL.Accent, 1.4, 0.24)

        -- Fundo sutil obsidian-violet (sem particulas laranjas)
        local bgGrad = Instance.new("Frame")
        bgGrad.Size = UDim2.new(1, 0, 1, 0)
        bgGrad.BackgroundColor3 = Color3.fromRGB(28, 20, 54)
        bgGrad.BackgroundTransparency = 0.72
        bgGrad.BorderSizePixel = 0
        bgGrad.ZIndex = 11
        bgGrad.Parent = win
        applyGrad(bgGrad, Color3.fromRGB(52, 28, 98), Color3.fromRGB(11, 10, 20), 145)

        local modalBtn = Instance.new("TextButton")
        modalBtn.Size = UDim2.new(0, 1, 0, 1)
        modalBtn.BackgroundTransparency = 1
        modalBtn.Text = ""
        modalBtn.Modal = true
        modalBtn.Parent = win

        local winDrag = Util.makeDraggable(win, win)
        addCornerBrackets(win, 25)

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

        Util.tween(win, 0.26, {
            Size = UDim2.new(0, wLogin, 0, hLogin),
            Position = UDim2.new(0.5, -math.floor(wLogin * 0.5), 0.5, -math.floor(hLogin * 0.5))
        }, Enum.EasingStyle.Quint)

        -- =========================
        -- VIEW 2: VELYCH LAUNCHER (HUB MULTI-MENUS)
        -- =========================
        local function morphToLauncher(account)
            clearContent()

            local wl, hl = Tokens.computeResponsiveWindowSize(808, 472, 1.0)
            Util.tween(win, 0.32, {
                Size = UDim2.new(0, wl, 0, hl),
                Position = UDim2.new(0.5, -math.floor(wl * 0.5), 0.5, -math.floor(hl * 0.5))
            }, Enum.EasingStyle.Quint)

            -- TOP BAR
            local topBar = Instance.new("Frame")
            topBar.Size = UDim2.new(1, 0, 0, 60)
            topBar.BackgroundTransparency = 1
            topBar.ZIndex = 15
            topBar.Parent = content

            makeVelychLogo(topBar, 36, UDim2.new(0, 20, 0, 12), 16)

            local lTitle = Instance.new("TextLabel")
            lTitle.Size = UDim2.new(0, 260, 0, 20)
            lTitle.Position = UDim2.new(0, 66, 0, 12)
            lTitle.BackgroundTransparency = 1
            lTitle.Text = "VELYCH LAUNCHER"
            lTitle.Font = Enum.Font.GothamBlack
            lTitle.TextSize = 17
            lTitle.TextColor3 = PAL.Text
            lTitle.TextXAlignment = Enum.TextXAlignment.Left
            lTitle.ZIndex = 16
            lTitle.Parent = topBar

            local lSub = Instance.new("TextLabel")
            lSub.Size = UDim2.new(0, 260, 0, 13)
            lSub.Position = UDim2.new(0, 66, 0, 34)
            lSub.BackgroundTransparency = 1
            lSub.Text = "BEYOND THE LIMITS  •  v" .. verStr
            lSub.Font = Enum.Font.GothamBold
            lSub.TextSize = 9
            lSub.TextColor3 = PAL.AccentGlow
            lSub.TextXAlignment = Enum.TextXAlignment.Left
            lSub.ZIndex = 16
            lSub.Parent = topBar

            -- Status Pill
            local stPill = Instance.new("Frame")
            stPill.Size = UDim2.new(0, 212, 0, 24)
            stPill.Position = UDim2.new(1, -284, 0, 18)
            stPill.BackgroundColor3 = PAL.Surface
            stPill.BackgroundTransparency = 0.15
            stPill.ZIndex = 16
            stPill.Parent = topBar
            Util.corner(stPill, 12)
            Util.stroke(stPill, PAL.BorderSoft, 1, 0.25)

            local stDot = Instance.new("Frame")
            stDot.Size = UDim2.new(0, 6, 0, 6)
            stDot.Position = UDim2.new(0, 10, 0.5, -3)
            stDot.BackgroundColor3 = PAL.Online
            stDot.BorderSizePixel = 0
            stDot.ZIndex = 17
            stDot.Parent = stPill
            Util.corner(stDot, 3)

            local stTxt = Instance.new("TextLabel")
            stTxt.Size = UDim2.new(1, -22, 1, 0)
            stTxt.Position = UDim2.new(0, 21, 0, 0)
            stTxt.BackgroundTransparency = 1
            stTxt.Text = "Servidor: Online (" .. tostring(getRealPingMs()) .. "ms)"
            stTxt.Font = Enum.Font.GothamSemibold
            stTxt.TextSize = 10
            stTxt.TextColor3 = PAL.SubText
            stTxt.TextXAlignment = Enum.TextXAlignment.Left
            stTxt.ZIndex = 17
            stTxt.Parent = stPill
            task.spawn(function()
                while alive and stTxt and stTxt.Parent do
                    local ping = getRealPingMs()
                    local onlineCnt = tonumber(RemoteConfig.onlineCount or RemoteConfig.online)
                    if onlineCnt and onlineCnt > 0 then
                        stTxt.Text = string.format("Servidor: Online (%dms) • %d Ativos", ping, onlineCnt)
                    else
                        stTxt.Text = string.format("Servidor: Online (%dms)", ping)
                    end
                    task.wait(2)
                end
            end)

            local minBtn = Instance.new("TextButton")
            minBtn.Size = UDim2.new(0, 26, 0, 26)
            minBtn.Position = UDim2.new(1, -60, 0, 17)
            minBtn.BackgroundTransparency = 1
            minBtn.Text = "—"
            minBtn.Font = Enum.Font.GothamBold
            minBtn.TextSize = 12
            minBtn.TextColor3 = PAL.SubText
            minBtn.ZIndex = 18
            minBtn.Parent = topBar

            local closeLBtn = Instance.new("TextButton")
            closeLBtn.Size = UDim2.new(0, 26, 0, 26)
            closeLBtn.Position = UDim2.new(1, -32, 0, 17)
            closeLBtn.BackgroundTransparency = 1
            closeLBtn.Text = "×"
            closeLBtn.Font = Enum.Font.GothamBold
            closeLBtn.TextSize = 18
            closeLBtn.TextColor3 = PAL.SubText
            closeLBtn.ZIndex = 18
            closeLBtn.Parent = topBar
            closeLBtn.MouseButton1Click:Connect(function()
                alive = false
                winDrag.destroy()
                screenGui:Destroy()
            end)

            local topDiv = Instance.new("Frame")
            topDiv.Size = UDim2.new(1, -40, 0, 1)
            topDiv.Position = UDim2.new(0, 20, 0, 60)
            topDiv.BackgroundColor3 = PAL.BorderSoft
            topDiv.BackgroundTransparency = 0.35
            topDiv.BorderSizePixel = 0
            topDiv.ZIndex = 15
            topDiv.Parent = content

            -- Center Pill: HUB MULTI-MENUS • AGARTHA NETWORK
            local netPill = Instance.new("TextLabel")
            netPill.Size = UDim2.new(0, 248, 0, 22)
            netPill.Position = UDim2.new(0.5, -124, 0, 70)
            netPill.BackgroundColor3 = PAL.Surface
            netPill.BackgroundTransparency = 0.15
            netPill.Text = "HUB MULTI-MENUS  •  AGARTHA NETWORK"
            netPill.Font = Enum.Font.GothamBold
            netPill.TextSize = 9
            netPill.TextColor3 = PAL.SubText
            netPill.ZIndex = 16
            netPill.Parent = content
            Util.corner(netPill, 11)
            Util.stroke(netPill, PAL.BorderSoft, 1, 0.25)

            -- LEFT COLUMN
            local leftCol = Instance.new("Frame")
            leftCol.Size = UDim2.new(0, 218, 1, -116)
            leftCol.Position = UDim2.new(0, 20, 0, 102)
            leftCol.BackgroundTransparency = 1
            leftCol.ZIndex = 15
            leftCol.Parent = content

            -- User Card
            local userCard = Instance.new("Frame")
            userCard.Size = UDim2.new(1, 0, 0, 100)
            userCard.BackgroundColor3 = PAL.Surface
            userCard.BackgroundTransparency = 0.10
            userCard.ZIndex = 15
            userCard.Parent = leftCol
            Util.corner(userCard, 12)
            Util.stroke(userCard, PAL.BorderSoft, 1, 0.20)

            local av = Instance.new("ImageLabel")
            av.Size = UDim2.new(0, 42, 0, 42)
            av.Position = UDim2.new(0, 12, 0, 12)
            av.BackgroundColor3 = PAL.Input
            av.BorderSizePixel = 0
            av.ZIndex = 16
            av.Parent = userCard
            Util.corner(av, 21)
            Util.stroke(av, PAL.Accent, 1.5, 0.15)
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
            uName.Size = UDim2.new(1, -66, 0, 18)
            uName.Position = UDim2.new(0, 62, 0, 13)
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
            uPlan.Size = UDim2.new(1, -66, 0, 14)
            uPlan.Position = UDim2.new(0, 62, 0, 32)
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
            uDiv.Position = UDim2.new(0, 12, 0, 64)
            uDiv.BackgroundColor3 = PAL.BorderSoft
            uDiv.BackgroundTransparency = 0.35
            uDiv.BorderSizePixel = 0
            uDiv.ZIndex = 16
            uDiv.Parent = userCard

            local hwidLbl = Instance.new("TextLabel")
            hwidLbl.Size = UDim2.new(1, -24, 0, 18)
            hwidLbl.Position = UDim2.new(0, 12, 0, 73)
            hwidLbl.BackgroundTransparency = 1
            hwidLbl.Text = "HWID: " .. formatHwid(account.hwid or Util.getHwid()) .. " • OK"
            hwidLbl.Font = Enum.Font.GothamSemibold
            hwidLbl.TextSize = 10
            hwidLbl.TextColor3 = PAL.Online
            hwidLbl.TextXAlignment = Enum.TextXAlignment.Left
            hwidLbl.ZIndex = 16
            hwidLbl.Parent = userCard

            -- Settings Card
            local setCard = Instance.new("Frame")
            setCard.Size = UDim2.new(1, 0, 1, -110)
            setCard.Position = UDim2.new(0, 0, 0, 110)
            setCard.BackgroundColor3 = PAL.Surface
            setCard.BackgroundTransparency = 0.10
            setCard.ZIndex = 15
            setCard.Parent = leftCol
            Util.corner(setCard, 12)
            Util.stroke(setCard, PAL.BorderSoft, 1, 0.20)

            local toggleStates = { autoInject = false, silentMode = false, closeOnLaunch = true }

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
                sw.Size = UDim2.new(0, 36, 0, 19)
                sw.Position = UDim2.new(1, -36, 0.5, -9)
                sw.BackgroundColor3 = toggleStates[key] and PAL.Accent or PAL.Input
                sw.Text = ""
                sw.AutoButtonColor = false
                sw.ZIndex = 17
                sw.Parent = row
                Util.corner(sw, 10)
                Util.stroke(sw, PAL.Border, 1, 0.35)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.new(0, 13, 0, 13)
                knob.Position = toggleStates[key] and UDim2.new(1, -16, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
                knob.BackgroundColor3 = PAL.Text
                knob.BorderSizePixel = 0
                knob.ZIndex = 18
                knob.Parent = sw
                Util.corner(knob, 7)

                sw.MouseButton1Click:Connect(function()
                    toggleStates[key] = not toggleStates[key]
                    local on = toggleStates[key]
                    Util.tween(sw, 0.14, { BackgroundColor3 = on and PAL.Accent or PAL.Input })
                    Util.tween(knob, 0.14, { Position = on and UDim2.new(1, -16, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) })
                end)
            end

            mkToggleRow(14, "Auto-injetar ao iniciar", "autoInject")
            mkToggleRow(46, "Modo silencioso", "silentMode")
            mkToggleRow(78, "Fechar ao iniciar", "closeOnLaunch")

            local methods = { "Padrao (Seguro)", "Rapido (Direto)", "Furtivo (Stealth)" }
            local methodIdx = 1
            local methodBtn = Instance.new("TextButton")
            methodBtn.Size = UDim2.new(1, -24, 0, 30)
            methodBtn.Position = UDim2.new(0, 12, 0, 118)
            methodBtn.BackgroundColor3 = PAL.Input
            methodBtn.Text = "Metodo: " .. methods[methodIdx]
            methodBtn.Font = Enum.Font.GothamSemibold
            methodBtn.TextSize = 10
            methodBtn.TextColor3 = PAL.SubText
            methodBtn.AutoButtonColor = false
            methodBtn.ZIndex = 17
            methodBtn.Parent = setCard
            Util.corner(methodBtn, 8)
            Util.stroke(methodBtn, PAL.BorderSoft, 1, 0.25)
            methodBtn.MouseButton1Click:Connect(function()
                methodIdx = (methodIdx % #methods) + 1
                methodBtn.Text = "Metodo: " .. methods[methodIdx]
            end)

            local gameFoot = Instance.new("TextLabel")
            gameFoot.Size = UDim2.new(1, -24, 0, 32)
            gameFoot.Position = UDim2.new(0, 12, 1, -40)
            gameFoot.BackgroundTransparency = 1
            gameFoot.Text = "Jogo Detectado • Pronto\n" .. tostring(Detected.gameName or "Roblox")
            gameFoot.Font = Enum.Font.GothamBold
            gameFoot.TextSize = 10
            gameFoot.TextColor3 = PAL.Text
            gameFoot.TextXAlignment = Enum.TextXAlignment.Left
            gameFoot.TextWrapped = true
            gameFoot.ZIndex = 16
            gameFoot.Parent = setCard

            -- CENTER COLUMN
            local centerCol = Instance.new("Frame")
            centerCol.Size = UDim2.new(0, 364, 1, -116)
            centerCol.Position = UDim2.new(0, 250, 0, 102)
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

            -- Card 1: TEMPOHUB
            local thCard = Instance.new("Frame")
            thCard.Size = UDim2.new(0, 134, 0, 244)
            thCard.Position = UDim2.new(0, 0, 0, 24)
            thCard.BackgroundColor3 = PAL.Surface
            thCard.ZIndex = 16
            thCard.Parent = centerCol
            Util.corner(thCard, 12)
            Util.stroke(thCard, PAL.AccentGlow, 1.6, 0.12)
            applyGrad(thCard, Color3.fromRGB(40, 26, 74), Color3.fromRGB(19, 17, 34), 90)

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
            thBadge.BackgroundColor3 = PAL.Accent
            thBadge.BackgroundTransparency = 0.76
            thBadge.Text = "ATIVO • DISPONIVEL"
            thBadge.Font = Enum.Font.GothamBold
            thBadge.TextSize = 8
            thBadge.TextColor3 = PAL.Text
            thBadge.ZIndex = 17
            thBadge.Parent = thCard
            Util.corner(thBadge, 10)
            Util.stroke(thBadge, PAL.AccentGlow, 1, 0.35)

            local thOpt = Instance.new("TextLabel")
            thOpt.Size = UDim2.new(1, -16, 0, 22)
            thOpt.Position = UDim2.new(0, 8, 0, 92)
            thOpt.BackgroundColor3 = PAL.BgDeep
            thOpt.BackgroundTransparency = 0.25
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
            thReady.BackgroundTransparency = 0.25
            thReady.Text = "Jogo Detectado • Pronto\npara carregar (100%)"
            thReady.Font = Enum.Font.Gotham
            thReady.TextSize = 9
            thReady.TextColor3 = PAL.Text
            thReady.TextWrapped = true
            thReady.ZIndex = 17
            thReady.Parent = thCard
            Util.corner(thReady, 8)
            Util.stroke(thReady, PAL.BorderSoft, 1, 0.35)

            local launchBtn = Instance.new("TextButton")
            launchBtn.Size = UDim2.new(1, -16, 0, 42)
            launchBtn.Position = UDim2.new(0, 8, 1, -52)
            launchBtn.BackgroundColor3 = PAL.Accent
            launchBtn.Text = "INICIAR TEMPOHUB\nCARREGAR PAINEL"
            launchBtn.Font = Enum.Font.GothamBlack
            launchBtn.TextSize = 9
            launchBtn.TextColor3 = PAL.Text
            launchBtn.AutoButtonColor = false
            launchBtn.ZIndex = 18
            launchBtn.Parent = thCard
            Util.corner(launchBtn, 9)
            Util.stroke(launchBtn, PAL.AccentGlow, 1.2, 0.2)
            applyGrad(launchBtn, PAL.AccentDark, PAL.Accent, 0)

            local function mkSoonCard(xPos, tagTxt, titleTxt, descTxt)
                local c = Instance.new("Frame")
                c.Size = UDim2.new(0, 106, 0, 244)
                c.Position = UDim2.new(0, xPos, 0, 24)
                c.BackgroundColor3 = PAL.Surface
                c.BackgroundTransparency = 0.25
                c.ZIndex = 16
                c.Parent = centerCol
                Util.corner(c, 12)
                Util.stroke(c, PAL.BorderSoft, 1, 0.35)

                local badge = Instance.new("TextLabel")
                badge.Size = UDim2.new(0, 32, 0, 32)
                badge.Position = UDim2.new(0.5, -16, 0, 18)
                badge.BackgroundColor3 = PAL.Input
                badge.Text = tagTxt
                badge.Font = Enum.Font.GothamBlack
                badge.TextSize = 11
                badge.TextColor3 = PAL.Muted
                badge.ZIndex = 17
                badge.Parent = c
                Util.corner(badge, 16)
                Util.stroke(badge, PAL.BorderSoft, 1, 0.35)

                local t1 = Instance.new("TextLabel")
                t1.Size = UDim2.new(1, -12, 0, 16)
                t1.Position = UDim2.new(0, 6, 0, 60)
                t1.BackgroundTransparency = 1
                t1.Text = "EM BREVE"
                t1.Font = Enum.Font.GothamBlack
                t1.TextSize = 11
                t1.TextColor3 = PAL.SubText
                t1.ZIndex = 17
                t1.Parent = c

                local t2 = Instance.new("TextLabel")
                t2.Size = UDim2.new(1, -12, 0, 12)
                t2.Position = UDim2.new(0, 6, 0, 76)
                t2.BackgroundTransparency = 1
                t2.Text = "COMING SOON"
                t2.Font = Enum.Font.GothamBold
                t2.TextSize = 8
                t2.TextColor3 = PAL.Muted
                t2.ZIndex = 17
                t2.Parent = c

                local d1 = Instance.new("TextLabel")
                d1.Size = UDim2.new(1, -14, 0, 34)
                d1.Position = UDim2.new(0, 7, 0, 108)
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
                d2.Position = UDim2.new(0, 7, 0, 144)
                d2.BackgroundTransparency = 1
                d2.Text = descTxt
                d2.Font = Enum.Font.Gotham
                d2.TextSize = 8
                d2.TextColor3 = PAL.Muted
                d2.TextWrapped = true
                d2.ZIndex = 17
                d2.Parent = c

                local disBtn = Instance.new("TextLabel")
                disBtn.Size = UDim2.new(1, -16, 0, 32)
                disBtn.Position = UDim2.new(0, 8, 1, -44)
                disBtn.BackgroundColor3 = PAL.Input
                disBtn.BackgroundTransparency = 0.30
                disBtn.Text = "EM BREVE"
                disBtn.Font = Enum.Font.GothamBold
                disBtn.TextSize = 9
                disBtn.TextColor3 = PAL.Muted
                disBtn.ZIndex = 17
                disBtn.Parent = c
                Util.corner(disBtn, 8)
                Util.stroke(disBtn, PAL.BorderSoft, 1, 0.45)
            end

            mkSoonCard(144, "LOCK", "Novo Menu em\nDesenvolvimento", "Mais novidades em breve...")
            mkSoonCard(258, "NEXT", "Proxima\nAtualizacao", "Modulo em Breve...")

            -- Bottom Progress Bar
            local progLbl = Instance.new("TextLabel")
            progLbl.Size = UDim2.new(0.75, 0, 0, 16)
            progLbl.Position = UDim2.new(0, 0, 0, 284)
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
            progPct.Position = UDim2.new(0.75, 0, 0, 284)
            progPct.BackgroundTransparency = 1
            progPct.Text = "• 100%"
            progPct.Font = Enum.Font.GothamBold
            progPct.TextSize = 11
            progPct.TextColor3 = PAL.Text
            progPct.TextXAlignment = Enum.TextXAlignment.Right
            progPct.ZIndex = 16
            progPct.Parent = centerCol

            local progTrack = Instance.new("Frame")
            progTrack.Size = UDim2.new(1, 0, 0, 7)
            progTrack.Position = UDim2.new(0, 0, 0, 306)
            progTrack.BackgroundColor3 = PAL.Input
            progTrack.BorderSizePixel = 0
            progTrack.ZIndex = 16
            progTrack.Parent = centerCol
            Util.corner(progTrack, 4)

            local progFill = Instance.new("Frame")
            progFill.Size = UDim2.new(1, 0, 1, 0)
            progFill.BackgroundColor3 = PAL.Accent
            progFill.BorderSizePixel = 0
            progFill.ZIndex = 17
            progFill.Parent = progTrack
            Util.corner(progFill, 4)
            applyGrad(progFill, PAL.AccentDark, PAL.AccentGlow, 0)

            local footLinks = Instance.new("TextLabel")
            footLinks.Size = UDim2.new(1, 0, 0, 16)
            footLinks.Position = UDim2.new(0, 0, 0, 322)
            footLinks.BackgroundTransparency = 1
            footLinks.Text = "Reiniciar deteccao  •  Abrir pasta de scripts  •  Suporte"
            footLinks.Font = Enum.Font.Gotham
            footLinks.TextSize = 9
            footLinks.TextColor3 = PAL.Muted
            footLinks.ZIndex = 16
            footLinks.Parent = centerCol

            -- RIGHT COLUMN (VIDEO DO PERSONAGEM COM AUDIO + FALLBACK LOGO VELYCH)
            local rightCol = Instance.new("Frame")
            rightCol.Size = UDim2.new(0, 168, 1, -116)
            rightCol.Position = UDim2.new(1, -188, 0, 102)
            rightCol.BackgroundTransparency = 1
            rightCol.ZIndex = 15
            rightCol.Parent = content

            local brandBox = Instance.new("Frame")
            brandBox.Size = UDim2.new(1, 0, 0, 268)
            brandBox.Position = UDim2.new(0, 0, 0, 24)
            brandBox.BackgroundColor3 = PAL.Surface
            brandBox.BackgroundTransparency = 0.14
            brandBox.ClipsDescendants = true
            brandBox.ZIndex = 15
            brandBox.Parent = rightCol
            Util.corner(brandBox, 14)
            Util.stroke(brandBox, PAL.Accent, 1.2, 0.35)
            applyGrad(brandBox, Color3.fromRGB(36, 22, 68), Color3.fromRGB(16, 14, 30), 140)

            -- Fallback visual (Logo Velych) enquanto carrega ou se o executor nao suportar VideoFrame
            local fallbackGrp = Instance.new("Frame")
            fallbackGrp.Size = UDim2.new(1, 0, 1, 0)
            fallbackGrp.BackgroundTransparency = 1
            fallbackGrp.ZIndex = 16
            fallbackGrp.Parent = brandBox

            local ring = Instance.new("Frame")
            ring.Size = UDim2.new(0, 102, 0, 102)
            ring.Position = UDim2.new(0.5, -51, 0, 42)
            ring.BackgroundColor3 = PAL.Accent
            ring.BackgroundTransparency = 0.88
            ring.ZIndex = 16
            ring.Parent = fallbackGrp
            Util.corner(ring, 51)
            Util.stroke(ring, PAL.AccentGlow, 1.4, 0.30)

            makeVelychLogo(ring, 70, UDim2.new(0.5, -35, 0.5, -35), 17)

            local bName = Instance.new("TextLabel")
            bName.Size = UDim2.new(1, -16, 0, 22)
            bName.Position = UDim2.new(0, 8, 0, 162)
            bName.BackgroundTransparency = 1
            bName.Text = "VELYCH"
            bName.Font = Enum.Font.GothamBlack
            bName.TextSize = 18
            bName.TextColor3 = PAL.Text
            bName.ZIndex = 17
            bName.Parent = fallbackGrp

            local bTag = Instance.new("TextLabel")
            bTag.Size = UDim2.new(1, -16, 0, 14)
            bTag.Position = UDim2.new(0, 8, 0, 185)
            bTag.BackgroundTransparency = 1
            bTag.Text = "BEYOND THE LIMITS"
            bTag.Font = Enum.Font.GothamBold
            bTag.TextSize = 8
            bTag.TextColor3 = PAL.AccentGlow
            bTag.ZIndex = 17
            bTag.Parent = fallbackGrp

            local bVer = Instance.new("TextLabel")
            bVer.Size = UDim2.new(0, 122, 0, 22)
            bVer.Position = UDim2.new(0.5, -61, 1, -36)
            bVer.BackgroundColor3 = PAL.BgDeep
            bVer.BackgroundTransparency = 0.25
            bVer.Text = "AGARTHA NETWORK"
            bVer.Font = Enum.Font.GothamBold
            bVer.TextSize = 8
            bVer.TextColor3 = PAL.SubText
            bVer.ZIndex = 17
            bVer.Parent = fallbackGrp
            Util.corner(bVer, 11)
            Util.stroke(bVer, PAL.BorderSoft, 1, 0.35)

            -- Carrega o video MP4 com audio em background via getcustomasset
            local mascotVid = nil
            task.spawn(function()
                local assetId = loadMascotVideoAsset()
                if not (assetId and alive and brandBox and brandBox.Parent) then return end
                local okV, vf = pcall(function()
                    local v = Instance.new("VideoFrame")
                    v.Name = "VelychMascotVideo"
                    v.Size = UDim2.new(1, 0, 1, 0)
                    v.BackgroundTransparency = 1
                    v.Video = assetId
                    v.Looped = true
                    v.Volume = 0.65
                    v.ZIndex = 18
                    v.Parent = brandBox
                    Util.corner(v, 14)
                    v:Play()
                    return v
                end)
                if okV and vf then
                    mascotVid = vf
                    fallbackGrp.Visible = false

                    -- Botao discreto de Som ON/OFF no canto inferior direito do video
                    local muted = false
                    local muteBtn = Instance.new("TextButton")
                    muteBtn.Size = UDim2.new(0, 52, 0, 20)
                    muteBtn.Position = UDim2.new(1, -58, 1, -26)
                    muteBtn.BackgroundColor3 = PAL.BgDeep
                    muteBtn.BackgroundTransparency = 0.25
                    muteBtn.Text = "SOM: ON"
                    muteBtn.Font = Enum.Font.GothamBold
                    muteBtn.TextSize = 8
                    muteBtn.TextColor3 = PAL.Text
                    muteBtn.AutoButtonColor = false
                    muteBtn.ZIndex = 20
                    muteBtn.Parent = brandBox
                    Util.corner(muteBtn, 6)
                    Util.stroke(muteBtn, PAL.BorderSoft, 1, 0.3)
                    muteBtn.MouseButton1Click:Connect(function()
                        muted = not muted
                        vf.Volume = muted and 0 or 0.65
                        muteBtn.Text = muted and "SOM: OFF" or "SOM: ON"
                        muteBtn.TextColor3 = muted and PAL.Muted or PAL.Text
                    end)
                end
            end)

            local actBar = Instance.new("Frame")
            actBar.Size = UDim2.new(1, 0, 0, 34)
            actBar.Position = UDim2.new(0, 0, 1, -34)
            actBar.BackgroundColor3 = PAL.Surface
            actBar.BackgroundTransparency = 0.10
            actBar.ZIndex = 16
            actBar.Parent = rightCol
            Util.corner(actBar, 10)
            Util.stroke(actBar, PAL.BorderSoft, 1, 0.25)

            local discBtn = Instance.new("TextButton")
            discBtn.Size = UDim2.new(1, -12, 1, -6)
            discBtn.Position = UDim2.new(0, 6, 0, 3)
            discBtn.BackgroundTransparency = 1
            discBtn.Text = "Discord  •  Guia  •  Suporte"
            discBtn.Font = Enum.Font.GothamSemibold
            discBtn.TextSize = 9
            discBtn.TextColor3 = PAL.SubText
            discBtn.ZIndex = 17
            discBtn.Parent = actBar
            discBtn.MouseButton1Click:Connect(function()
                if copyDiscord() then
                    discBtn.Text = "Link do Discord copiado"
                    discBtn.TextColor3 = PAL.Online
                    task.delay(2, function()
                        if discBtn and discBtn.Parent then
                            discBtn.Text = "Discord  •  Guia  •  Suporte"
                            discBtn.TextColor3 = PAL.SubText
                        end
                    end)
                end
            end)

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
        -- VIEW 1: PORTAL DE LOGIN (LIMPO, SEM EMOJIS, KEY SO NO REGISTRO)
        -- =========================
        local loginPill = Instance.new("Frame")
        loginPill.Size = UDim2.new(0, 214, 0, 22)
        loginPill.Position = UDim2.new(1, -252, 0, 12)
        loginPill.BackgroundColor3 = PAL.Surface
        loginPill.BackgroundTransparency = 0.15
        loginPill.ZIndex = 16
        loginPill.Parent = content
        Util.corner(loginPill, 11)
        Util.stroke(loginPill, PAL.BorderSoft, 1, 0.25)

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
        lpTxt.Text = "Servidor: Online • Latencia: " .. tostring(getRealPingMs()) .. "ms"
        lpTxt.Font = Enum.Font.GothamSemibold
        lpTxt.TextSize = 9
        lpTxt.TextColor3 = PAL.SubText
        lpTxt.TextXAlignment = Enum.TextXAlignment.Left
        lpTxt.ZIndex = 17
        lpTxt.Parent = loginPill
        task.spawn(function()
            while alive and lpTxt and lpTxt.Parent do
                lpTxt.Text = string.format("Servidor: Online • Latencia: %dms", getRealPingMs())
                task.wait(2)
            end
        end)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0, 26, 0, 26)
        closeBtn.Position = UDim2.new(1, -32, 0, 10)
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
            screenGui:Destroy()
        end)

        -- Logo + VELYCH Header
        local brandRow = Instance.new("Frame")
        brandRow.Size = UDim2.new(0, 210, 0, 48)
        brandRow.Position = UDim2.new(0.5, -105, 0, 44)
        brandRow.BackgroundTransparency = 1
        brandRow.ZIndex = 16
        brandRow.Parent = content

        makeVelychLogo(brandRow, 46, UDim2.new(0, 0, 0, 1), 17)

        local bTitle = Instance.new("TextLabel")
        bTitle.Size = UDim2.new(0, 152, 0, 26)
        bTitle.Position = UDim2.new(0, 56, 0, 3)
        bTitle.BackgroundTransparency = 1
        bTitle.Text = "VELYCH"
        bTitle.Font = Enum.Font.GothamBlack
        bTitle.TextSize = 25
        bTitle.TextColor3 = PAL.Text
        bTitle.TextXAlignment = Enum.TextXAlignment.Left
        bTitle.ZIndex = 16
        bTitle.Parent = brandRow

        local bSub = Instance.new("TextLabel")
        bSub.Size = UDim2.new(0, 152, 0, 14)
        bSub.Position = UDim2.new(0, 57, 0, 31)
        bSub.BackgroundTransparency = 1
        bSub.Text = "BEYOND THE LIMITS"
        bSub.Font = Enum.Font.GothamBold
        bSub.TextSize = 9
        bSub.TextColor3 = PAL.AccentGlow
        bSub.TextXAlignment = Enum.TextXAlignment.Left
        bSub.ZIndex = 16
        bSub.Parent = brandRow

        -- Sub-banner
        local subBanner = Instance.new("Frame")
        subBanner.Size = UDim2.new(1, -60, 0, 40)
        subBanner.Position = UDim2.new(0, 30, 0, 104)
        subBanner.BackgroundColor3 = PAL.Surface
        subBanner.BackgroundTransparency = 0.16
        subBanner.ZIndex = 16
        subBanner.Parent = content
        Util.corner(subBanner, 10)
        Util.stroke(subBanner, PAL.Border, 1, 0.25)

        local sbT1 = Instance.new("TextLabel")
        sbT1.Size = UDim2.new(1, -16, 0, 15)
        sbT1.Position = UDim2.new(0, 8, 0, 5)
        sbT1.BackgroundTransparency = 1
        sbT1.Text = "PORTAL DE LOGIN  •  CLIENT v" .. verStr
        sbT1.Font = Enum.Font.GothamBlack
        sbT1.TextSize = 11
        sbT1.TextColor3 = PAL.Text
        sbT1.ZIndex = 17
        sbT1.Parent = subBanner

        local sbT2 = Instance.new("TextLabel")
        sbT2.Size = UDim2.new(1, -16, 0, 14)
        sbT2.Position = UDim2.new(0, 8, 0, 21)
        sbT2.BackgroundTransparency = 1
        sbT2.Text = "Acesse sua conta para iniciar o painel"
        sbT2.Font = Enum.Font.Gotham
        sbT2.TextSize = 10
        sbT2.TextColor3 = PAL.SubText
        sbT2.ZIndex = 17
        sbT2.Parent = subBanner

        -- Form Input Builder (clean, zero emojis)
        local function mkFieldGroup(yPos, labelLeft, labelRight, placeholder)
            local grp = Instance.new("Frame")
            grp.Size = UDim2.new(1, -60, 0, 54)
            grp.Position = UDim2.new(0, 30, 0, yPos)
            grp.BackgroundTransparency = 1
            grp.ZIndex = 16
            grp.Parent = content

            local l1 = Instance.new("TextLabel")
            l1.Size = UDim2.new(0.55, 0, 0, 14)
            l1.BackgroundTransparency = 1
            l1.Text = labelLeft
            l1.Font = Enum.Font.GothamSemibold
            l1.TextSize = 10
            l1.TextColor3 = PAL.Text
            l1.TextXAlignment = Enum.TextXAlignment.Left
            l1.ZIndex = 16
            l1.Parent = grp

            if labelRight then
                local l2 = Instance.new("TextLabel")
                l2.Size = UDim2.new(0.45, 0, 0, 14)
                l2.Position = UDim2.new(0.55, 0, 0, 0)
                l2.BackgroundTransparency = 1
                l2.Text = labelRight
                l2.Font = Enum.Font.Gotham
                l2.TextSize = 9
                l2.TextColor3 = PAL.Muted
                l2.TextXAlignment = Enum.TextXAlignment.Right
                l2.ZIndex = 16
                l2.Parent = grp
            end

            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 36)
            wrap.Position = UDim2.new(0, 0, 0, 18)
            wrap.BackgroundColor3 = PAL.Input
            wrap.ZIndex = 16
            wrap.Parent = grp
            Util.corner(wrap, 8)
            local st = Util.stroke(wrap, PAL.BorderSoft, 1, 0.20)

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, -24, 1, 0)
            box.Position = UDim2.new(0, 12, 0, 0)
            box.BackgroundTransparency = 1
            box.PlaceholderText = placeholder
            box.Text = ""
            box.Font = Enum.Font.Gotham
            box.TextSize = 11
            box.TextColor3 = PAL.Text
            box.PlaceholderColor3 = PAL.Muted
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.ClearTextOnFocus = false
            box.ZIndex = 17
            box.Parent = wrap

            box.Focused:Connect(function() Util.tween(st, 0.14, { Color = PAL.AccentGlow, Transparency = 0.05 }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = PAL.BorderSoft, Transparency = 0.20 }) end)

            return grp, box
        end

        local _, userIn = mkFieldGroup(158, "Usuario ou E-mail", nil, "Digite seu usuario ou e-mail...")
        userIn.Text = Auth.lastUser or ""

        local _, passIn = mkFieldGroup(220, "Senha", "Esqueceu a senha?", "Digite sua senha...")
        local keyGrp, keyIn = mkFieldGroup(282, "Chave de Acesso / Key", "Obrigatoria no registro", "Cole sua key do Discord...")

        -- Remember me row
        local rememberMe = true
        local remRow = Instance.new("Frame")
        remRow.Size = UDim2.new(1, -60, 0, 20)
        remRow.Position = UDim2.new(0, 30, 0, 286)
        remRow.BackgroundTransparency = 1
        remRow.ZIndex = 16
        remRow.Parent = content

        local remBtn = Instance.new("TextButton")
        remBtn.Size = UDim2.new(0, 130, 1, 0)
        remBtn.BackgroundTransparency = 1
        remBtn.Text = ""
        remBtn.ZIndex = 17
        remBtn.Parent = remRow

        local remBox = Instance.new("TextLabel")
        remBox.Size = UDim2.new(0, 15, 0, 15)
        remBox.Position = UDim2.new(0, 0, 0, 2)
        remBox.BackgroundColor3 = PAL.Accent
        remBox.Text = "✓"
        remBox.Font = Enum.Font.GothamBlack
        remBox.TextSize = 10
        remBox.TextColor3 = PAL.Text
        remBox.ZIndex = 17
        remBox.Parent = remBtn
        Util.corner(remBox, 4)

        local remTxt = Instance.new("TextLabel")
        remTxt.Size = UDim2.new(1, -22, 1, 0)
        remTxt.Position = UDim2.new(0, 22, 0, 0)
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
            remBox.BackgroundColor3 = rememberMe and PAL.Accent or PAL.Input
            remBox.Text = rememberMe and "✓" or ""
        end)

        local saveCredLbl = Instance.new("TextLabel")
        saveCredLbl.Size = UDim2.new(0, 130, 1, 0)
        saveCredLbl.Position = UDim2.new(1, -130, 0, 0)
        saveCredLbl.BackgroundTransparency = 1
        saveCredLbl.Text = "Salvar credenciais"
        saveCredLbl.Font = Enum.Font.Gotham
        saveCredLbl.TextSize = 10
        saveCredLbl.TextColor3 = PAL.Muted
        saveCredLbl.TextXAlignment = Enum.TextXAlignment.Right
        saveCredLbl.ZIndex = 16
        saveCredLbl.Parent = remRow

        -- Status / Error Label
        local errLbl = Instance.new("TextLabel")
        errLbl.Size = UDim2.new(1, -60, 0, 16)
        errLbl.Position = UDim2.new(0, 30, 0, 312)
        errLbl.BackgroundTransparency = 1
        errLbl.Text = RemoteConfig.maintenance and ("Aviso: " .. tostring(RemoteConfig.maintenanceMessage or "Manutencao ativa")) or ""
        errLbl.Font = Enum.Font.GothamSemibold
        errLbl.TextSize = 10
        errLbl.TextColor3 = RemoteConfig.maintenance and PAL.Gold or PAL.Danger
        errLbl.TextXAlignment = Enum.TextXAlignment.Center
        errLbl.TextTruncate = Enum.TextTruncate.AtEnd
        errLbl.ZIndex = 16
        errLbl.Parent = content

        -- Primary Button
        local submitBtn = Instance.new("TextButton")
        submitBtn.Size = UDim2.new(1, -60, 0, 40)
        submitBtn.Position = UDim2.new(0, 30, 0, 334)
        submitBtn.BackgroundColor3 = PAL.Accent
        submitBtn.Text = "ENTRAR NO PAINEL"
        submitBtn.Font = Enum.Font.GothamBlack
        submitBtn.TextSize = 12
        submitBtn.TextColor3 = PAL.Text
        submitBtn.AutoButtonColor = false
        submitBtn.ZIndex = 17
        submitBtn.Parent = content
        Util.corner(submitBtn, 9)
        Util.stroke(submitBtn, PAL.AccentGlow, 1.2, 0.20)
        applyGrad(submitBtn, PAL.AccentDark, PAL.Accent, 0)

        -- Divider OU
        local ouLbl = Instance.new("TextLabel")
        ouLbl.Size = UDim2.new(1, -60, 0, 14)
        ouLbl.Position = UDim2.new(0, 30, 0, 380)
        ouLbl.BackgroundTransparency = 1
        ouLbl.Text = "────────────   OU   ────────────"
        ouLbl.Font = Enum.Font.GothamSemibold
        ouLbl.TextSize = 9
        ouLbl.TextColor3 = PAL.Muted
        ouLbl.ZIndex = 16
        ouLbl.Parent = content

        -- Secondary Discord Button
        local discordLoginBtn = Instance.new("TextButton")
        discordLoginBtn.Size = UDim2.new(1, -60, 0, 34)
        discordLoginBtn.Position = UDim2.new(0, 30, 0, 398)
        discordLoginBtn.BackgroundColor3 = PAL.SurfaceAlt
        discordLoginBtn.Text = "Entrar com Discord"
        discordLoginBtn.Font = Enum.Font.GothamBold
        discordLoginBtn.TextSize = 11
        discordLoginBtn.TextColor3 = PAL.Text
        discordLoginBtn.AutoButtonColor = false
        discordLoginBtn.ZIndex = 17
        discordLoginBtn.Parent = content
        Util.corner(discordLoginBtn, 9)
        Util.stroke(discordLoginBtn, PAL.Border, 1, 0.25)
        discordLoginBtn.MouseButton1Click:Connect(function()
            if copyDiscord() then
                errLbl.TextColor3 = PAL.Online
                errLbl.Text = "Discord copiado: " .. DISCORD_URL
            else
                errLbl.TextColor3 = PAL.AccentGlow
                errLbl.Text = "Discord: " .. DISCORD_URL
            end
        end)

        -- Footer Toggle: Login <-> Register
        local mode = "login"

        local footToggle = Instance.new("TextButton")
        footToggle.Size = UDim2.new(1, -60, 0, 20)
        footToggle.Position = UDim2.new(0, 30, 0, 436)
        footToggle.BackgroundTransparency = 1
        footToggle.Font = Enum.Font.GothamSemibold
        footToggle.TextSize = 10
        footToggle.TextColor3 = PAL.AccentGlow
        footToggle.ZIndex = 17
        footToggle.Parent = content

        local function syncAuthMode()
            local isReg = (mode == "register")
            keyGrp.Visible = isReg
            local off = isReg and 62 or 0

            remRow.Position = UDim2.new(0, 30, 0, 286 + off)
            errLbl.Position = UDim2.new(0, 30, 0, 312 + off)
            submitBtn.Position = UDim2.new(0, 30, 0, 334 + off)
            ouLbl.Position = UDim2.new(0, 30, 0, 380 + off)
            discordLoginBtn.Position = UDim2.new(0, 30, 0, 398 + off)
            footToggle.Position = UDim2.new(0, 30, 0, 436 + off)

            local targetH = isReg and 524 or 462
            local tw, th = Tokens.computeResponsiveWindowSize(412, targetH, 1.0)
            Util.tween(win, 0.22, {
                Size = UDim2.new(0, tw, 0, th),
                Position = UDim2.new(0.5, -math.floor(tw * 0.5), 0.5, -math.floor(th * 0.5))
            }, Enum.EasingStyle.Quint)

            sbT1.Text = (isReg and "CRIAR CONTA  •  CLIENT v" or "PORTAL DE LOGIN  •  CLIENT v") .. verStr
            submitBtn.Text = isReg and "CRIAR CONTA & ATIVAR KEY" or "ENTRAR NO PAINEL"
            footToggle.Text = isReg
                and "Ja tem uma conta? Voltar para Login"
                or "Nao tem uma conta? Criar Conta / Registrar Key"
        end

        footToggle.MouseButton1Click:Connect(function()
            mode = (mode == "register") and "login" or "register"
            errLbl.Text = ""
            syncAuthMode()
        end)
        syncAuthMode()

        -- Submit Handler com pcall + timeout para NUNCA travar em VALIDANDO...
        local authBusy = false
        submitBtn.MouseButton1Click:Connect(function()
            if authBusy then return end
            authBusy = true
            local finished = false
            errLbl.TextColor3 = PAL.SubText
            errLbl.Text = "Autenticando..."
            submitBtn.Text = "VALIDANDO..."

            -- Timeout de seguranca (12s)
            task.delay(12, function()
                if not finished and authBusy then
                    authBusy = false
                    errLbl.TextColor3 = PAL.Danger
                    errLbl.Text = "Tempo esgotado. Verifique sua conexao e tente novamente."
                    syncAuthMode()
                end
            end)

            task.spawn(function()
                local callOk, ok, res = pcall(function()
                    if mode == "register" then
                        return Auth:register(userIn.Text, passIn.Text, keyIn.Text, Detected)
                    else
                        return Auth:login(userIn.Text, passIn.Text, Detected)
                    end
                end)
                finished = true
                authBusy = false

                if not callOk then
                    errLbl.TextColor3 = PAL.Danger
                    errLbl.Text = "Erro interno: " .. tostring(ok)
                    syncAuthMode()
                    return
                end
                if not ok then
                    errLbl.TextColor3 = PAL.Danger
                    errLbl.Text = tostring(res or "Usuario ou senha invalidos.")
                    syncAuthMode()
                    return
                end

                if Stats then pcall(function() Stats:recordLogin() end) end
                task.spawn(function()
                    pcall(function() Auth:sendTelemetry(mode == "register" and "Registro" or "Login", res, Detected) end)
                end)

                local mOk, mErr = pcall(function()
                    morphToLauncher(res)
                end)
                if not mOk then
                    errLbl.TextColor3 = PAL.Danger
                    errLbl.Text = "Erro ao abrir Launcher: " .. tostring(mErr)
                    syncAuthMode()
                end
            end)
        end)
    end

    return AuthLauncher
end
