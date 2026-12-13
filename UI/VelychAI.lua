-- VELYCH // UI/VelychAI.lua
-- Assistente IA VELYCH posicionada a direita do menu principal:
--   Parte 1: Personagem Virtual Flutuante futurista (roxo + halo luminoso + flutuacao suave)
--   Parte 2: Janela independente de conversacao + status real de conexao + Executor Lua embutido
return function(Util)
    local VelychAI = {}

    function VelychAI.create(opts)
        local screenGui = opts.ScreenGui
        local THEME = opts.Theme
        local account = opts.Account
        local detected = opts.Detected
        local cloud = opts.CloudMod
        local profiles = opts.Profiles
        local autopilot = opts.Autopilot
        local getContext = opts.GetContext
        local onActions = opts.OnActions
        local notify = opts.Notify

        local voiceOrder = { "Aoede", "Kore", "Leda", "Zephyr", "OFF" }
        local voiceChoice = (profiles and profiles.data and profiles.data.voiceName) or "Aoede"
        local voiceEnabled = (voiceChoice ~= "OFF")
        local chatHistory = {}
        local isPanelOpen = false
        local alive = true
        local backendConnected = (cloud ~= nil and account ~= nil and account.hubToken ~= nil)

        local function pushHistory(role, text)
            table.insert(chatHistory, { role = role, text = tostring(text or ""):sub(1, 300) })
            while #chatHistory > 6 do table.remove(chatHistory, 1) end
        end

        -- =========================================================
        -- PARTE 1: PERSONAGEM VIRTUAL FLUTUANTE (HALO VIOLETA + ORB)
        -- =========================================================
        local companion = Instance.new("TextButton")
        companion.Name = "Velych_AI_Companion"
        companion.Size = UDim2.new(0, 74, 0, 86)
        companion.Position = UDim2.new(1, -92, 0.5, -43)
        companion.BackgroundTransparency = 1
        companion.Text = ""
        companion.AutoButtonColor = false
        companion.ZIndex = 65
        companion.Parent = screenGui

        local avatarFloat = Instance.new("Frame")
        avatarFloat.Size = UDim2.new(0, 60, 0, 60)
        avatarFloat.Position = UDim2.new(0.5, -30, 0, 4)
        avatarFloat.BackgroundTransparency = 1
        avatarFloat.ZIndex = 66
        avatarFloat.Parent = companion

        -- Halo externo pulsante
        local haloOuter = Instance.new("Frame")
        haloOuter.Size = UDim2.new(1, 10, 1, 10)
        haloOuter.Position = UDim2.new(0, -5, 0, -5)
        haloOuter.BackgroundColor3 = THEME.Accent
        haloOuter.BackgroundTransparency = 0.84
        haloOuter.ZIndex = 65
        haloOuter.Parent = avatarFloat
        Util.corner(haloOuter, 35)
        local haloStroke = Util.stroke(haloOuter, THEME.Accent2 or THEME.Accent, 1.5, 0.25)

        -- Corpo futurista Glassmorphism do avatar
        local coreBody = Instance.new("Frame")
        coreBody.Size = UDim2.new(1, -6, 1, -6)
        coreBody.Position = UDim2.new(0, 3, 0, 3)
        coreBody.BackgroundColor3 = THEME.Bg
        coreBody.BackgroundTransparency = 0.12
        coreBody.ZIndex = 67
        coreBody.Parent = avatarFloat
        Util.corner(coreBody, 27)
        local coreStroke = Util.stroke(coreBody, THEME.Accent, 1.8, 0.08)

        local coreGrad = Instance.new("UIGradient")
        coreGrad.Rotation = 135
        coreGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Card),
            ColorSequenceKeypoint.new(1, THEME.Accent)
        })
        coreGrad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 0.45)
        })
        coreGrad.Parent = coreBody

        -- Visor holografico + olhos reativos
        local visor = Instance.new("Frame")
        visor.Size = UDim2.new(0, 34, 0, 18)
        visor.Position = UDim2.new(0.5, -17, 0.5, -8)
        visor.BackgroundColor3 = Color3.fromRGB(10, 8, 22)
        visor.BackgroundTransparency = 0.08
        visor.ZIndex = 68
        visor.Parent = coreBody
        Util.corner(visor, 9)
        local visorStroke = Util.stroke(visor, THEME.Accent2 or THEME.Accent, 1, 0.35)

        local eyeL = Instance.new("Frame")
        eyeL.Size = UDim2.new(0, 6, 0, 8)
        eyeL.Position = UDim2.new(0, 7, 0.5, -4)
        eyeL.BackgroundColor3 = THEME.Accent2 or THEME.Accent
        eyeL.BorderSizePixel = 0
        eyeL.ZIndex = 69
        eyeL.Parent = visor
        Util.corner(eyeL, 3)

        local eyeR = Instance.new("Frame")
        eyeR.Size = UDim2.new(0, 6, 0, 8)
        eyeR.Position = UDim2.new(1, -13, 0.5, -4)
        eyeR.BackgroundColor3 = THEME.Accent2 or THEME.Accent
        eyeR.BorderSizePixel = 0
        eyeR.ZIndex = 69
        eyeR.Parent = visor
        Util.corner(eyeR, 3)

        -- Tag "IA VELYCH" + ponto Online
        local badgeLbl = Instance.new("Frame")
        badgeLbl.Size = UDim2.new(0, 72, 0, 18)
        badgeLbl.Position = UDim2.new(0.5, -36, 1, -18)
        badgeLbl.BackgroundColor3 = THEME.Bg
        badgeLbl.BackgroundTransparency = 0.15
        badgeLbl.ZIndex = 68
        badgeLbl.Parent = companion
        Util.corner(badgeLbl, 9)
        local badgeSt = Util.stroke(badgeLbl, THEME.Accent, 1, 0.35)

        local compOnlineDot = Instance.new("Frame")
        compOnlineDot.Size = UDim2.new(0, 6, 0, 6)
        compOnlineDot.Position = UDim2.new(0, 7, 0.5, -3)
        compOnlineDot.BackgroundColor3 = backendConnected and (THEME.Success or Color3.fromRGB(52, 211, 153)) or (THEME.Warn or Color3.fromRGB(250, 204, 88))
        compOnlineDot.BorderSizePixel = 0
        compOnlineDot.ZIndex = 69
        compOnlineDot.Parent = badgeLbl
        Util.corner(compOnlineDot, 3)

        local compText = Instance.new("TextLabel")
        compText.Size = UDim2.new(1, -16, 1, 0)
        compText.Position = UDim2.new(0, 14, 0, 0)
        compText.BackgroundTransparency = 1
        compText.Text = "IA VELYCH"
        compText.Font = Enum.Font.GothamBold
        compText.TextSize = 8
        compText.TextColor3 = THEME.Text
        compText.ZIndex = 69
        compText.Parent = badgeLbl

        -- Flutuacao suave + piscada holografica
        local thinkingState = false
        local floatConn = Util.Services.RunService.RenderStepped:Connect(function()
            if not (alive and companion.Visible) then return end
            local t = os.clock()
            local yBob = math.sin(t * 2.4) * 5
            avatarFloat.Position = UDim2.new(0.5, -30, 0, 4 + math.floor(yBob + 0.5))
            haloOuter.BackgroundTransparency = thinkingState and (0.52 + 0.25 * math.sin(t * 9)) or (0.80 + 0.10 * math.sin(t * 2.4))
            local eyeH = (math.sin(t * 0.9) > 0.985) and 2 or (thinkingState and 4 or 8)
            eyeL.Size = UDim2.new(0, 6, 0, eyeH)
            eyeL.Position = UDim2.new(0, 7, 0.5, -math.floor(eyeH * 0.5))
            eyeR.Size = UDim2.new(0, 6, 0, eyeH)
            eyeR.Position = UDim2.new(1, -13, 0.5, -math.floor(eyeH * 0.5))
        end)

        -- =========================================================
        -- PARTE 2: JANELA INDEPENDENTE DE CONVERSACAO (IA VELYCH)
        -- =========================================================
        local panel = Instance.new("Frame")
        panel.Name = "Velych_AI_Panel"
        panel.Size = UDim2.new(0, 344, 0, 424)
        panel.Position = UDim2.new(1, -360, 0.5, -212)
        panel.BackgroundColor3 = THEME.Bg
        panel.BackgroundTransparency = 0.14
        panel.ClipsDescendants = true
        panel.Active = true
        panel.Visible = false
        panel.ZIndex = 66
        panel.Parent = screenGui
        Util.corner(panel, 12)
        local panelStroke = Util.stroke(panel, THEME.Accent, 1.2, 0.25)

        local mUnl = Instance.new("TextButton")
        mUnl.Size = UDim2.new(0, 1, 0, 1)
        mUnl.BackgroundTransparency = 1
        mUnl.Text = ""
        mUnl.Modal = false
        mUnl.Parent = panel

        -- Cabecalho IA Velych + Indicador Online
        local hdr = Instance.new("Frame")
        hdr.Size = UDim2.new(1, 0, 0, 44)
        hdr.BackgroundColor3 = THEME.Sidebar
        hdr.BackgroundTransparency = 0.18
        hdr.BorderSizePixel = 0
        hdr.ZIndex = 67
        hdr.Parent = panel

        local panelDrag = Util.makeDraggable(hdr, panel)

        local hTitle = Instance.new("TextLabel")
        hTitle.Size = UDim2.new(1, -160, 0, 16)
        hTitle.Position = UDim2.new(0, 14, 0, 7)
        hTitle.BackgroundTransparency = 1
        hTitle.Text = "IA VELYCH"
        hTitle.Font = Enum.Font.GothamBlack
        hTitle.TextSize = 12
        hTitle.TextColor3 = THEME.Text
        hTitle.TextXAlignment = Enum.TextXAlignment.Left
        hTitle.ZIndex = 68
        hTitle.Parent = hdr

        local statusDot = Instance.new("Frame")
        statusDot.Size = UDim2.new(0, 6, 0, 6)
        statusDot.Position = UDim2.new(0, 14, 0, 28)
        statusDot.BackgroundColor3 = backendConnected and (THEME.Success or Color3.fromRGB(52, 211, 153)) or (THEME.Warn or Color3.fromRGB(250, 204, 88))
        statusDot.BorderSizePixel = 0
        statusDot.ZIndex = 68
        statusDot.Parent = hdr
        Util.corner(statusDot, 3)

        local statusLbl = Instance.new("TextLabel")
        statusLbl.Size = UDim2.new(1, -160, 0, 12)
        statusLbl.Position = UDim2.new(0, 24, 0, 25)
        statusLbl.BackgroundTransparency = 1
        statusLbl.Text = backendConnected and "Online • Worker Gemini" or "Conexao IA nao configurada"
        statusLbl.Font = Enum.Font.Gotham
        statusLbl.TextSize = 9
        statusLbl.TextColor3 = THEME.SubText
        statusLbl.TextXAlignment = Enum.TextXAlignment.Left
        statusLbl.ZIndex = 68
        statusLbl.Parent = hdr

        local voiceBtn = Instance.new("TextButton")
        voiceBtn.Size = UDim2.new(0, 76, 0, 24)
        voiceBtn.Position = UDim2.new(1, -112, 0.5, -12)
        voiceBtn.BackgroundColor3 = voiceEnabled and THEME.Accent or THEME.Card
        voiceBtn.BackgroundTransparency = 0.12
        voiceBtn.Text = voiceEnabled and ("Voz: " .. voiceChoice) or "Voz: OFF"
        voiceBtn.Font = Enum.Font.GothamBold
        voiceBtn.TextSize = 10
        voiceBtn.TextColor3 = voiceEnabled and Color3.fromRGB(248, 247, 255) or THEME.SubText
        voiceBtn.ZIndex = 68
        voiceBtn.Parent = hdr
        Util.corner(voiceBtn, 6)
        voiceBtn.MouseButton1Click:Connect(function()
            local ni = 1
            for i, vn in ipairs(voiceOrder) do
                if vn == voiceChoice then ni = (i % #voiceOrder) + 1 break end
            end
            voiceChoice = voiceOrder[ni]
            voiceEnabled = (voiceChoice ~= "OFF")
            if profiles and profiles.data then
                profiles.data.voiceName = voiceChoice
                profiles:save()
            end
            voiceBtn.Text = voiceEnabled and ("Voz: " .. voiceChoice) or "Voz: OFF"
            voiceBtn.BackgroundColor3 = voiceEnabled and THEME.Accent or THEME.Card
            voiceBtn.TextColor3 = voiceEnabled and Color3.fromRGB(248, 247, 255) or THEME.SubText
            if voiceEnabled and cloud then
                cloud.speakFemale(account, "Ola! Voz " .. voiceChoice .. " ativada.", voiceChoice)
            end
        end)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0, 26, 0, 26)
        closeBtn.Position = UDim2.new(1, -32, 0.5, -13)
        closeBtn.BackgroundTransparency = 1
        closeBtn.Text = "×"
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 17
        closeBtn.TextColor3 = THEME.SubText
        closeBtn.ZIndex = 68
        closeBtn.Parent = hdr
        closeBtn.MouseButton1Click:Connect(function()
            isPanelOpen = false
            panel.Visible = false
            mUnl.Modal = false
        end)

        -- Barra Autopilot ativa
        local apBar = Instance.new("Frame")
        apBar.Size = UDim2.new(1, -20, 0, 26)
        apBar.Position = UDim2.new(0, 10, 0, 48)
        apBar.BackgroundColor3 = THEME.Card
        apBar.BackgroundTransparency = 0.15
        apBar.Visible = false
        apBar.ZIndex = 68
        apBar.Parent = panel
        Util.corner(apBar, 6)
        Util.stroke(apBar, THEME.Warn or THEME.Accent, 1, 0.25)

        local apLbl = Instance.new("TextLabel")
        apLbl.Size = UDim2.new(1, -82, 1, 0)
        apLbl.Position = UDim2.new(0, 8, 0, 0)
        apLbl.BackgroundTransparency = 1
        apLbl.Text = "IA: Ativa"
        apLbl.Font = Enum.Font.GothamSemibold
        apLbl.TextSize = 10
        apLbl.TextColor3 = THEME.Text
        apLbl.TextXAlignment = Enum.TextXAlignment.Left
        apLbl.TextTruncate = Enum.TextTruncate.AtEnd
        apLbl.ZIndex = 69
        apLbl.Parent = apBar

        local apStopBtn = Instance.new("TextButton")
        apStopBtn.Size = UDim2.new(0, 72, 0, 20)
        apStopBtn.Position = UDim2.new(1, -76, 0.5, -10)
        apStopBtn.BackgroundColor3 = THEME.Danger
        apStopBtn.Text = "Parar IA"
        apStopBtn.Font = Enum.Font.GothamBold
        apStopBtn.TextSize = 10
        apStopBtn.TextColor3 = Color3.new(1, 1, 1)
        apStopBtn.ZIndex = 69
        apStopBtn.Parent = apBar
        Util.corner(apStopBtn, 5)
        apStopBtn.MouseButton1Click:Connect(function()
            if autopilot then autopilot:stop() end
            if notify then notify("IA Velych", "Controle do personagem parado.", "warn") end
        end)

        -- Sub-abas: Chat IA | Executor Lua
        local tabRow = Instance.new("Frame")
        tabRow.Size = UDim2.new(1, -20, 0, 28)
        tabRow.Position = UDim2.new(0, 10, 0, 50)
        tabRow.BackgroundColor3 = THEME.Input
        tabRow.ZIndex = 67
        tabRow.Parent = panel
        Util.corner(tabRow, 7)

        local function mkSub(txt, xS)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0.5, -4, 1, -4)
            b.Position = UDim2.new(xS, 2, 0, 2)
            b.BackgroundColor3 = THEME.Card
            b.Text = txt
            b.Font = Enum.Font.GothamBold
            b.TextSize = 11
            b.TextColor3 = THEME.Text
            b.AutoButtonColor = false
            b.ZIndex = 68
            b.Parent = tabRow
            Util.corner(b, 5)
            return b
        end
        local tabChat = mkSub("Conversa", 0)
        local tabExec = mkSub("Executor Lua", 0.5)

        local chatView = Instance.new("Frame")
        chatView.Size = UDim2.new(1, -20, 1, -90)
        chatView.Position = UDim2.new(0, 10, 0, 84)
        chatView.BackgroundTransparency = 1
        chatView.ZIndex = 67
        chatView.Parent = panel

        local execView = Instance.new("Frame")
        execView.Size = UDim2.new(1, -20, 1, -90)
        execView.Position = UDim2.new(0, 10, 0, 84)
        execView.BackgroundTransparency = 1
        execView.Visible = false
        execView.ZIndex = 67
        execView.Parent = panel

        local function updateAutopilotBar(statusText)
            local active = (type(statusText) == "string" and statusText ~= "")
            apBar.Visible = active
            apLbl.Text = active and ("AUTOPILOT: " .. statusText) or ""
            local yOff = active and 78 or 50
            tabRow.Position = UDim2.new(0, 10, 0, yOff)
            chatView.Position = UDim2.new(0, 10, 0, yOff + 34)
            chatView.Size = UDim2.new(1, -20, 1, -(yOff + 40))
            execView.Position = UDim2.new(0, 10, 0, yOff + 34)
            execView.Size = UDim2.new(1, -20, 1, -(yOff + 40))
        end

        local feed = Instance.new("ScrollingFrame")
        feed.Size = UDim2.new(1, 0, 1, -76)
        feed.BackgroundTransparency = 1
        feed.BorderSizePixel = 0
        feed.ScrollBarThickness = 2
        feed.AutomaticCanvasSize = Enum.AutomaticSize.Y
        feed.CanvasSize = UDim2.new(0, 0, 0, 0)
        feed.ZIndex = 67
        feed.Parent = chatView
        local fLay = Instance.new("UIListLayout")
        fLay.Padding = UDim.new(0, 6)
        fLay.Parent = feed

        local function addBubble(sender, text, isAI)
            local b = Instance.new("Frame")
            b.Size = UDim2.new(1, 0, 0, 0)
            b.AutomaticSize = Enum.AutomaticSize.Y
            b.BackgroundColor3 = isAI and THEME.Card or THEME.Input
            b.BackgroundTransparency = isAI and 0.14 or 0.22
            b.ZIndex = 68
            b.Parent = feed
            Util.corner(b, 8)
            Util.stroke(b, isAI and THEME.Accent or THEME.Border, 1, 0.35)
            Util.pad(b, 7, 10, 7, 10)

            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(1, 0, 0, 0)
            l.AutomaticSize = Enum.AutomaticSize.Y
            l.BackgroundTransparency = 1
            l.RichText = true
            l.Text = string.format("<b>%s</b>\n%s", Util.escRichText(sender), Util.escRichText(text))
            l.Font = Enum.Font.Gotham
            l.TextSize = 11
            l.TextColor3 = THEME.Text
            l.TextWrapped = true
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.ZIndex = 69
            l.Parent = b
            task.defer(function()
                if feed and feed.Parent then
                    feed.CanvasPosition = Vector2.new(0, 99999)
                end
            end)
        end

        addBubble("IA Velych", "Olá! Sou a IA Velych, sua assistente inteligente. Como posso ajudá-lo?", true)
        if not backendConnected then
            addBubble("Sistema", "Aviso: Conexao com o servico de IA nao configurada/autenticada nesta sessao.", true)
        end

        local chipsRow = Instance.new("Frame")
        chipsRow.Size = UDim2.new(1, 0, 0, 24)
        chipsRow.Position = UDim2.new(0, 0, 1, -68)
        chipsRow.BackgroundTransparency = 1
        chipsRow.ZIndex = 68
        chipsRow.Parent = chatView
        local cLay = Instance.new("UIListLayout")
        cLay.FillDirection = Enum.FillDirection.Horizontal
        cLay.Padding = UDim.new(0, 4)
        cLay.Parent = chipsRow

        local askBox = Instance.new("TextBox")
        askBox.Size = UDim2.new(1, -66, 0, 34)
        askBox.Position = UDim2.new(0, 0, 1, -36)
        askBox.BackgroundColor3 = THEME.Input
        askBox.PlaceholderText = "Pergunte ou controle seu personagem..."
        askBox.Text = ""
        askBox.Font = Enum.Font.Gotham
        askBox.TextSize = 11
        askBox.TextColor3 = THEME.Text
        askBox.PlaceholderColor3 = THEME.SubText
        askBox.ClearTextOnFocus = false
        askBox.ZIndex = 68
        askBox.Parent = chatView
        Util.corner(askBox, 7)
        Util.stroke(askBox, THEME.Border, 1)
        Util.pad(askBox, 0, 8, 0, 8)

        local sendBtn = Instance.new("TextButton")
        sendBtn.Size = UDim2.new(0, 60, 0, 34)
        sendBtn.Position = UDim2.new(1, -60, 1, -36)
        sendBtn.BackgroundColor3 = THEME.Accent
        sendBtn.Text = "Enviar"
        sendBtn.Font = Enum.Font.GothamBold
        sendBtn.TextSize = 11
        sendBtn.TextColor3 = Color3.fromRGB(248, 247, 255)
        sendBtn.ZIndex = 68
        sendBtn.Parent = chatView
        Util.corner(sendBtn, 7)

        -- Executor Lua view
        local nameBox = Instance.new("TextBox")
        nameBox.Size = UDim2.new(1, -78, 0, 26)
        nameBox.Position = UDim2.new(0, 0, 0, 0)
        nameBox.BackgroundColor3 = THEME.Input
        nameBox.PlaceholderText = "Nome p/ salvar na Nuvem..."
        nameBox.Text = ""
        nameBox.Font = Enum.Font.Gotham
        nameBox.TextSize = 10
        nameBox.TextColor3 = THEME.Text
        nameBox.PlaceholderColor3 = THEME.SubText
        nameBox.ClearTextOnFocus = false
        nameBox.ZIndex = 68
        nameBox.Parent = execView
        Util.corner(nameBox, 6)
        Util.stroke(nameBox, THEME.Border, 1)
        Util.pad(nameBox, 0, 8, 0, 8)

        local saveScrBtn = Instance.new("TextButton")
        saveScrBtn.Size = UDim2.new(0, 72, 0, 26)
        saveScrBtn.Position = UDim2.new(1, -72, 0, 0)
        saveScrBtn.BackgroundColor3 = THEME.Card
        saveScrBtn.Text = "Salvar"
        saveScrBtn.Font = Enum.Font.GothamBold
        saveScrBtn.TextSize = 10
        saveScrBtn.TextColor3 = THEME.Accent2 or THEME.Accent
        saveScrBtn.ZIndex = 68
        saveScrBtn.Parent = execView
        Util.corner(saveScrBtn, 6)
        Util.stroke(saveScrBtn, THEME.Accent, 1, 0.35)

        local codeBox = Instance.new("TextBox")
        codeBox.Size = UDim2.new(1, 0, 0, 134)
        codeBox.Position = UDim2.new(0, 0, 0, 32)
        codeBox.BackgroundColor3 = THEME.Input
        codeBox.PlaceholderText = "-- Cole ou peca para a IA Velych gerar um script Lua seguro..."
        codeBox.Text = ""
        codeBox.Font = Enum.Font.Code
        codeBox.TextSize = 11
        codeBox.TextColor3 = THEME.Text
        codeBox.PlaceholderColor3 = THEME.SubText
        codeBox.MultiLine = true
        codeBox.TextWrapped = true
        codeBox.TextXAlignment = Enum.TextXAlignment.Left
        codeBox.TextYAlignment = Enum.TextYAlignment.Top
        codeBox.ClearTextOnFocus = false
        codeBox.ZIndex = 68
        codeBox.Parent = execView
        Util.corner(codeBox, 8)
        Util.stroke(codeBox, THEME.Border, 1)
        Util.pad(codeBox, 7, 8, 7, 8)

        local execOut = Instance.new("TextLabel")
        execOut.Size = UDim2.new(1, 0, 0, 28)
        execOut.Position = UDim2.new(0, 0, 0, 172)
        execOut.BackgroundColor3 = THEME.Card
        execOut.BackgroundTransparency = 0.25
        execOut.Text = "Saida: Pronto."
        execOut.Font = Enum.Font.Code
        execOut.TextSize = 10
        execOut.TextColor3 = THEME.SubText
        execOut.TextXAlignment = Enum.TextXAlignment.Left
        execOut.TextWrapped = true
        execOut.ZIndex = 68
        execOut.Parent = execView
        Util.corner(execOut, 6)
        Util.pad(execOut, 3, 8, 3, 8)

        local runBtn = Instance.new("TextButton")
        runBtn.Size = UDim2.new(0.65, -4, 0, 30)
        runBtn.Position = UDim2.new(0, 0, 0, 206)
        runBtn.BackgroundColor3 = THEME.Accent
        runBtn.Text = "▶ Executar"
        runBtn.Font = Enum.Font.GothamBold
        runBtn.TextSize = 11
        runBtn.TextColor3 = Color3.fromRGB(248, 247, 255)
        runBtn.ZIndex = 68
        runBtn.Parent = execView
        Util.corner(runBtn, 7)

        local clrBtn = Instance.new("TextButton")
        clrBtn.Size = UDim2.new(0.35, -4, 0, 30)
        clrBtn.Position = UDim2.new(0.65, 4, 0, 206)
        clrBtn.BackgroundColor3 = THEME.Card
        clrBtn.Text = "Limpar"
        clrBtn.Font = Enum.Font.GothamBold
        clrBtn.TextSize = 11
        clrBtn.TextColor3 = THEME.Text
        clrBtn.ZIndex = 68
        clrBtn.Parent = execView
        Util.corner(clrBtn, 7)

        local savedList = Instance.new("ScrollingFrame")
        savedList.Size = UDim2.new(1, 0, 1, -244)
        savedList.Position = UDim2.new(0, 0, 0, 242)
        savedList.BackgroundTransparency = 1
        savedList.BorderSizePixel = 0
        savedList.ScrollBarThickness = 2
        savedList.AutomaticCanvasSize = Enum.AutomaticSize.Y
        savedList.CanvasSize = UDim2.new(0, 0, 0, 0)
        savedList.ZIndex = 67
        savedList.Parent = execView
        local slLay = Instance.new("UIListLayout")
        slLay.Padding = UDim.new(0, 4)
        slLay.Parent = savedList

        local function runLuaSource(src)
            if tostring(src or ""):gsub("%s+", "") == "" then return end
            if type(loadstring) ~= "function" then
                execOut.TextColor3 = THEME.Danger
                execOut.Text = "loadstring indisponivel neste ambiente."
                return
            end
            local fn, compErr = loadstring(src)
            if not fn then
                execOut.TextColor3 = THEME.Danger
                execOut.Text = "Sintaxe: " .. tostring(compErr)
                return
            end
            task.spawn(function()
                local ok, runErr = pcall(fn)
                if ok then
                    execOut.TextColor3 = THEME.Success
                    execOut.Text = "Executado com sucesso!"
                else
                    execOut.TextColor3 = THEME.Danger
                    execOut.Text = "Erro: " .. tostring(runErr)
                end
            end)
        end

        local function renderSavedScripts()
            for _, c in ipairs(savedList:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            local list = profiles and profiles.data and profiles.data.savedScripts or {}
            if #list == 0 then
                local empty = Instance.new("TextLabel")
                empty.Size = UDim2.new(1, 0, 0, 26)
                empty.BackgroundTransparency = 1
                empty.Text = "Nenhum script salvo ainda."
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 10
                empty.TextColor3 = THEME.SubText
                empty.ZIndex = 68
                empty.Parent = savedList
                return
            end
            for _, sc in ipairs(list) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 28)
                row.BackgroundColor3 = THEME.Card
                row.BackgroundTransparency = 0.2
                row.ZIndex = 68
                row.Parent = savedList
                Util.corner(row, 6)

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -118, 1, 0)
                lbl.Position = UDim2.new(0, 8, 0, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = "★ " .. tostring(sc.name)
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextSize = 10
                lbl.TextColor3 = THEME.Text
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.ZIndex = 69
                lbl.Parent = row

                local bRun = Instance.new("TextButton")
                bRun.Size = UDim2.new(0, 40, 0, 20)
                bRun.Position = UDim2.new(1, -108, 0.5, -10)
                bRun.BackgroundColor3 = THEME.Accent
                bRun.Text = "▶"
                bRun.Font = Enum.Font.GothamBold
                bRun.TextSize = 10
                bRun.TextColor3 = Color3.fromRGB(248, 247, 255)
                bRun.ZIndex = 69
                bRun.Parent = row
                Util.corner(bRun, 5)
                bRun.MouseButton1Click:Connect(function() runLuaSource(sc.code) end)

                local bLoad = Instance.new("TextButton")
                bLoad.Size = UDim2.new(0, 38, 0, 20)
                bLoad.Position = UDim2.new(1, -64, 0.5, -10)
                bLoad.BackgroundColor3 = THEME.Input
                bLoad.Text = "Abrir"
                bLoad.Font = Enum.Font.GothamSemibold
                bLoad.TextSize = 9
                bLoad.TextColor3 = THEME.Text
                bLoad.ZIndex = 69
                bLoad.Parent = row
                Util.corner(bLoad, 5)
                bLoad.MouseButton1Click:Connect(function()
                    nameBox.Text = tostring(sc.name)
                    codeBox.Text = tostring(sc.code)
                end)

                local bDel = Instance.new("TextButton")
                bDel.Size = UDim2.new(0, 20, 0, 20)
                bDel.Position = UDim2.new(1, -22, 0.5, -10)
                bDel.BackgroundTransparency = 1
                bDel.Text = "×"
                bDel.Font = Enum.Font.GothamBold
                bDel.TextSize = 13
                bDel.TextColor3 = THEME.Danger
                bDel.ZIndex = 69
                bDel.Parent = row
                bDel.MouseButton1Click:Connect(function()
                    if profiles then profiles:deleteScript(sc.name) end
                    renderSavedScripts()
                end)
            end
        end
        renderSavedScripts()

        saveScrBtn.MouseButton1Click:Connect(function()
            if not profiles then return end
            local okS, res = profiles:saveScript(nameBox.Text, codeBox.Text)
            if okS then
                nameBox.Text = ""
                renderSavedScripts()
                if notify then notify("Scripts", "Script '" .. tostring(res) .. "' salvo!", "ok") end
            elseif notify then
                notify("Scripts", tostring(res), "warn")
            end
        end)
        runBtn.MouseButton1Click:Connect(function() runLuaSource(codeBox.Text) end)
        clrBtn.MouseButton1Click:Connect(function() codeBox.Text = "" execOut.Text = "Limpo." end)

        local function setSub(isExec)
            chatView.Visible = not isExec
            execView.Visible = isExec
            tabChat.BackgroundColor3 = isExec and THEME.Card or THEME.Accent
            tabChat.TextColor3 = isExec and THEME.SubText or Color3.fromRGB(248, 247, 255)
            tabExec.BackgroundColor3 = isExec and THEME.Accent or THEME.Card
            tabExec.TextColor3 = isExec and Color3.fromRGB(248, 247, 255) or THEME.SubText
            if isExec then renderSavedScripts() end
        end
        tabChat.MouseButton1Click:Connect(function() setSub(false) end)
        tabExec.MouseButton1Click:Connect(function() setSub(true) end)
        setSub(false)

        local busy = false
        local function submitPrompt(text)
            text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if text == "" or busy then return end
            if not (cloud and account and account.hubToken) then
                addBubble("Sistema", "Integracao de IA nao configurada ou sessao invalida. Entre com sua conta autenticada.", true)
                return
            end
            busy = true
            thinkingState = true
            askBox.Text = ""
            addBubble(account.username, text, false)
            sendBtn.Text = "..."

            local liveCtx = ""
            if getContext then
                local okC, ctxStr = pcall(getContext)
                if okC and type(ctxStr) == "string" then liveCtx = ctxStr end
            end
            local histSnap = {}
            for _, h in ipairs(chatHistory) do table.insert(histSnap, h) end
            pushHistory("user", text)

            task.spawn(function()
                local ok, dec, err = cloud.askAI(account, detected, text, histSnap, liveCtx)
                busy = false
                thinkingState = false
                sendBtn.Text = "Enviar"
                if not ok or not dec then
                    statusDot.BackgroundColor3 = THEME.Warn or Color3.fromRGB(250, 204, 88)
                    statusLbl.Text = "Erro de conexao com a API"
                    addBubble("IA Velych", "Nao foi possivel conectar ao modelo de IA: " .. tostring(err or "servico indisponivel."), true)
                    return
                end
                statusDot.BackgroundColor3 = THEME.Success or Color3.fromRGB(52, 211, 153)
                statusLbl.Text = "Online • Worker Gemini"
                local rawReply = tostring(dec.reply or "Prontinho!")
                local luaCode = (type(dec.lua) == "string") and dec.lua or ""

                -- Se o Worker devolveu JSON bruto ou truncado dentro de reply, limpa e extrai lua
                if rawReply:match("^%s*{") then
                    local okJ, parsed = pcall(function() return Util.Services.HttpService:JSONDecode(rawReply) end)
                    if okJ and type(parsed) == "table" then
                        if parsed.reply then rawReply = tostring(parsed.reply) end
                        if type(parsed.lua) == "string" and parsed.lua ~= "" then luaCode = parsed.lua end
                    else
                        local rMatch = rawReply:match('"reply"%s*:%s*"(.-)"') or rawReply:match('"reply"%s*:%s*"(.+)$')
                        if rMatch then
                            rawReply = rMatch:gsub('\\n', '\n'):gsub('\\"', '"')
                        end
                        local lMatch = rawReply:match('"lua"%s*:%s*"(.-)"')
                        if lMatch and luaCode == "" then
                            luaCode = lMatch:gsub('\\n', '\n'):gsub('\\"', '"')
                        end
                    end
                end

                -- Extrai bloco ```lua ... ``` se a IA mandou o codigo dentro da resposta
                if luaCode:gsub("%s+", "") == "" then
                    local fenced = rawReply:match("```[lL]?[uU]?[aA]?[uU]?%s*\n(.-)```")
                    if fenced and fenced:gsub("%s+", "") ~= "" then
                        luaCode = fenced
                    end
                end

                pushHistory("model", rawReply)
                addBubble("IA Velych", rawReply, true)
                if voiceEnabled then cloud.speakFemale(account, rawReply, voiceChoice) end
                if type(dec.actions) == "table" and #dec.actions > 0 and onActions then
                    pcall(onActions, dec.actions)
                end
                if type(luaCode) == "string" and luaCode:gsub("%s+", "") ~= "" then
                    codeBox.Text = luaCode
                    setSub(true)
                    if notify then notify("IA Velych", "Script Luau carregado no Executor Lua!", "ok") end
                end
                -- Atalho de voz/texto: "toca <musica> no piano"
                if text:lower():find("piano") and (text:lower():find("toca") or text:lower():find("play")) and opts.OnActions then
                    pcall(opts.OnActions, { { type = "open_piano" } })
                end
            end)
        end

        for _, chip in ipairs({
            { lbl = "Analisar", msg = "Faca um resumo curto do servidor atual usando o Raio-X (jogadores, itens, jogo)." },
            { lbl = "Explorar", msg = "Controle meu personagem e explore o mapa." },
            { lbl = "Dancar", msg = "Faca meu personagem dancar agora." },
            { lbl = "ESP+Neon", msg = "Ative ESP, Chapeu Chines e shader Cyberpunk." }
        }) do
            local cb = Instance.new("TextButton")
            cb.Size = UDim2.new(0.25, -3, 1, 0)
            cb.BackgroundColor3 = THEME.Card
            cb.Text = chip.lbl
            cb.Font = Enum.Font.GothamSemibold
            cb.TextSize = 9
            cb.TextColor3 = THEME.SubText
            cb.ZIndex = 68
            cb.Parent = chipsRow
            Util.corner(cb, 6)
            cb.MouseButton1Click:Connect(function() submitPrompt(chip.msg) end)
        end

        sendBtn.MouseButton1Click:Connect(function() submitPrompt(askBox.Text) end)
        askBox.FocusLost:Connect(function(enter) if enter then submitPrompt(askBox.Text) end end)

        local compDrag = Util.makeDraggable(companion, companion)
        companion.MouseButton1Click:Connect(function()
            if compDrag.wasMoved() then return end
            isPanelOpen = not isPanelOpen
            panel.Visible = isPanelOpen
            mUnl.Modal = isPanelOpen
        end)

        -- Posiciona o personagem e a janela da IA ao lado direito do menu principal
        local function anchorToMenu(menuPos, menuSize, isMenuOpen)
            if compDrag.wasMoved() then return end
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
            if isMenuOpen and menuPos and menuSize then
                local rightEdge = menuPos.X.Offset + menuSize.X.Offset
                local centerY = menuPos.Y.Offset + math.floor(menuSize.Y.Offset * 0.5)
                local cx = math.min(vp.X - 88, rightEdge + 14)
                local cy = math.clamp(centerY - 43, 56, vp.Y - 120)
                companion.Position = UDim2.new(0, cx, 0, cy)

                if not panelDrag.wasMoved() then
                    local px = (rightEdge + 368 <= vp.X) and (rightEdge + 14) or math.max(12, vp.X - 358)
                    local py = math.clamp(menuPos.Y.Offset, 16, vp.Y - 440)
                    panel.Position = UDim2.new(0, px, 0, py)
                end
            else
                companion.Position = UDim2.new(1, -92, 0.5, -43)
                if not panelDrag.wasMoved() then
                    panel.Position = UDim2.new(1, -360, 0.5, -212)
                end
            end
        end

        -- Saudacao opcional por voz
        if cloud and (not profiles or profiles.data.welcomeVoice ~= false) then
            task.delay(0.8, function()
                if voiceEnabled and alive and companion and companion.Parent then
                    cloud.speakFemale(account, "Ola " .. tostring(account and account.username or "usuario") .. ", sou a IA Velych!", voiceChoice)
                end
            end)
        end

        return {
            orb = companion,
            panel = panel,
            setAutopilotStatus = updateAutopilotBar,
            refreshSavedScripts = renderSavedScripts,
            anchorToMenu = anchorToMenu,
            setPanelOpen = function(v)
                isPanelOpen = (v == true)
                panel.Visible = isPanelOpen
                mUnl.Modal = isPanelOpen
            end,
            setVisible = function(v)
                companion.Visible = v
                if not v then
                    isPanelOpen = false
                    panel.Visible = false
                    mUnl.Modal = false
                end
            end,
            refreshTheme = function(t)
                THEME = t
                haloOuter.BackgroundColor3 = t.Accent
                haloStroke.Color = t.Accent2 or t.Accent
                coreBody.BackgroundColor3 = t.Bg
                coreStroke.Color = t.Accent
                visorStroke.Color = t.Accent2 or t.Accent
                eyeL.BackgroundColor3 = t.Accent2 or t.Accent
                eyeR.BackgroundColor3 = t.Accent2 or t.Accent
                badgeLbl.BackgroundColor3 = t.Bg
                badgeSt.Color = t.Accent
                compText.TextColor3 = t.Text
                panel.BackgroundColor3 = t.Bg
                panelStroke.Color = t.Accent
                hdr.BackgroundColor3 = t.Sidebar
                hTitle.TextColor3 = t.Text
                statusLbl.TextColor3 = t.SubText
                sendBtn.BackgroundColor3 = t.Accent
                runBtn.BackgroundColor3 = t.Accent
                setSub(execView.Visible)
            end,
            destroy = function()
                alive = false
                if floatConn then pcall(function() floatConn:Disconnect() end) end
                compDrag.destroy()
                panelDrag.destroy()
                if companion and companion.Parent then companion:Destroy() end
                if panel and panel.Parent then panel:Destroy() end
            end
        }
    end

    return VelychAI
end