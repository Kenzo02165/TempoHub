-- TempoHub v2.9 // Velych AI (Memoria + Raio-X do Servidor + Controle de Personagem + Voz Feminina + Executor Lua com Scripts Salvos)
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
        local dragConns = {}
        local chatHistory = {} -- ultimas 6 mensagens { role = "user"|"model", text = "..." }

        local function pushHistory(role, text)
            table.insert(chatHistory, { role = role, text = tostring(text or ""):sub(1, 300) })
            while #chatHistory > 6 do table.remove(chatHistory, 1) end
        end

        -- Bolinha Flutuante Compacta da Velych AI
        local orb = Instance.new("TextButton")
        orb.Name = "TempoHub_VelychAI_Orb"
        orb.Size = UDim2.new(0, 40, 0, 40)
        orb.Position = UDim2.new(1, -54, 1, -56)
        orb.BackgroundColor3 = THEME.Bg
        orb.BackgroundTransparency = 0.22
        orb.Text = "AI"
        orb.Font = Enum.Font.GothamBlack
        orb.TextSize = 13
        orb.TextColor3 = THEME.Accent
        orb.AutoButtonColor = false
        orb.ZIndex = 65
        orb.Parent = screenGui
        Util.corner(orb, 20)
        local orbStroke = Util.stroke(orb, THEME.Accent, 1.3, 0.25)

        -- Painel Glass Compacto da Velych AI
        local panel = Instance.new("Frame")
        panel.Name = "TempoHub_VelychAI_Panel"
        panel.Size = UDim2.new(0, 344, 0, 418)
        panel.Position = UDim2.new(1, -360, 1, -482)
        panel.BackgroundColor3 = THEME.Bg
        panel.BackgroundTransparency = 0.18
        panel.ClipsDescendants = true
        panel.Active = true
        panel.Visible = false
        panel.ZIndex = 66
        panel.Parent = screenGui
        Util.corner(panel, 8)
        local panelStroke = Util.stroke(panel, THEME.Accent, 1, 0.35)

        -- Modal = true para destravar mouse em jogos 1a pessoa quando o chat IA esta aberto
        local mUnl = Instance.new("TextButton")
        mUnl.Size = UDim2.new(0, 1, 0, 1)
        mUnl.BackgroundTransparency = 1
        mUnl.Text = ""
        mUnl.Modal = true
        mUnl.Parent = panel

        -- Cabecalho
        local hdr = Instance.new("Frame")
        hdr.Size = UDim2.new(1, 0, 0, 40)
        hdr.BackgroundColor3 = THEME.Sidebar
        hdr.BackgroundTransparency = 0.15
        hdr.BorderSizePixel = 0
        hdr.ZIndex = 67
        hdr.Parent = panel

        local hTitle = Instance.new("TextLabel")
        hTitle.Size = UDim2.new(1, -134, 1, 0)
        hTitle.Position = UDim2.new(0, 14, 0, 0)
        hTitle.BackgroundTransparency = 1
        hTitle.Text = "VELYCH AI  •  AUTOPILOT"
        hTitle.Font = Enum.Font.GothamBold
        hTitle.TextSize = 12
        hTitle.TextColor3 = THEME.Text
        hTitle.TextXAlignment = Enum.TextXAlignment.Left
        hTitle.ZIndex = 68
        hTitle.Parent = hdr

        local voiceBtn = Instance.new("TextButton")
        voiceBtn.Size = UDim2.new(0, 78, 0, 24)
        voiceBtn.Position = UDim2.new(1, -112, 0.5, -12)
        voiceBtn.BackgroundColor3 = voiceEnabled and THEME.Accent or THEME.Card
        voiceBtn.BackgroundTransparency = 0.2
        voiceBtn.Text = voiceEnabled and ("Voz: " .. voiceChoice) or "Voz: OFF"
        voiceBtn.Font = Enum.Font.GothamBold
        voiceBtn.TextSize = 10
        voiceBtn.TextColor3 = voiceEnabled and Color3.fromRGB(12, 14, 20) or THEME.SubText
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
            voiceBtn.TextColor3 = voiceEnabled and Color3.fromRGB(12, 14, 20) or THEME.SubText
            if voiceEnabled and cloud then
                cloud.speakFemale(account, "Ola! Agora estou falando com a voz " .. voiceChoice .. ".", voiceChoice)
            end
        end)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.new(0, 26, 0, 26)
        closeBtn.Position = UDim2.new(1, -32, 0.5, -13)
        closeBtn.BackgroundTransparency = 1
        closeBtn.Text = "×"
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 16
        closeBtn.TextColor3 = THEME.SubText
        closeBtn.ZIndex = 68
        closeBtn.Parent = hdr
        closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

        -- Barra de Status do Autopilot (so aparece quando a IA esta controlando o personagem)
        local apBar = Instance.new("Frame")
        apBar.Size = UDim2.new(1, -20, 0, 26)
        apBar.Position = UDim2.new(0, 10, 0, 44)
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
        apLbl.Text = "🤖 IA: Ativa"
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
            notify("Velych AI", "Controle do personagem parado!", "warn")
        end)

        -- Sub-abas: Chat IA | Executor Lua
        local tabRow = Instance.new("Frame")
        tabRow.Size = UDim2.new(1, -20, 0, 28)
        tabRow.Position = UDim2.new(0, 10, 0, 46)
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
            b.ZIndex = 68
            b.Parent = tabRow
            Util.corner(b, 5)
            return b
        end
        local tabChat = mkSub("Chat IA", 0)
        local tabExec = mkSub("Executor Lua", 0.5)

        -- VIEW 1: CHAT IA
        local chatView = Instance.new("Frame")
        chatView.Size = UDim2.new(1, -20, 1, -86)
        chatView.Position = UDim2.new(0, 10, 0, 80)
        chatView.BackgroundTransparency = 1
        chatView.ZIndex = 67
        chatView.Parent = panel

        -- VIEW 2: EXECUTOR LUA EMBUTIDO + BIBLIOTECA DE SCRIPTS SALVOS
        local execView = Instance.new("Frame")
        execView.Size = UDim2.new(1, -20, 1, -86)
        execView.Position = UDim2.new(0, 10, 0, 80)
        execView.BackgroundTransparency = 1
        execView.Visible = false
        execView.ZIndex = 67
        execView.Parent = panel

        local function updateAutopilotBar(statusText)
            local active = (type(statusText) == "string" and statusText ~= "")
            apBar.Visible = active
            apLbl.Text = active and ("🤖 " .. statusText) or ""
            local yOff = active and 76 or 46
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
            b.BackgroundTransparency = isAI and 0.15 or 0.25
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
            l.Text = string.format("<b>%s</b>\n%s", sender, tostring(text or ""))
            l.Font = Enum.Font.Gotham
            l.TextSize = 11
            l.TextColor3 = THEME.Text
            l.TextWrapped = true
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.ZIndex = 69
            l.Parent = b
            task.defer(function()
                feed.CanvasPosition = Vector2.new(0, 99999)
            end)
        end

        addBubble("Velych AI", "Ola " .. tostring(account.username) .. "! Agora tenho memoria, Raio-X do servidor e posso controlar seu personagem (ex: 'segue o Fulano', 'danca', 'explora o mapa').", true)

        -- Sugestoes rapidas (4 chips)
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
        askBox.PlaceholderText = "Peca algo, controle seu boneco ou cole link de foto..."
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
        sendBtn.TextColor3 = Color3.fromRGB(12, 14, 20)
        sendBtn.ZIndex = 68
        sendBtn.Parent = chatView
        Util.corner(sendBtn, 7)

        -- Executor Lua: Nome do Script + Salvar + Editor + Saida + Botoes + Biblioteca Salva
        local nameBox = Instance.new("TextBox")
        nameBox.Size = UDim2.new(1, -78, 0, 26)
        nameBox.Position = UDim2.new(0, 0, 0, 0)
        nameBox.BackgroundColor3 = THEME.Input
        nameBox.PlaceholderText = "Nome p/ salvar script (sincroniza na Nuvem)..."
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
        saveScrBtn.TextColor3 = THEME.Accent
        saveScrBtn.ZIndex = 68
        saveScrBtn.Parent = execView
        Util.corner(saveScrBtn, 6)
        Util.stroke(saveScrBtn, THEME.Accent, 1, 0.35)

        local codeBox = Instance.new("TextBox")
        codeBox.Size = UDim2.new(1, 0, 0, 134)
        codeBox.Position = UDim2.new(0, 0, 0, 32)
        codeBox.BackgroundColor3 = THEME.Input
        codeBox.PlaceholderText = "-- Cole ou peca para a Velych AI gerar um script Lua aqui..."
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
        execOut.Text = "Saida: Pronto para executar no cliente."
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
        runBtn.Text = "▶ Executar Script"
        runBtn.Font = Enum.Font.GothamBold
        runBtn.TextSize = 11
        runBtn.TextColor3 = Color3.fromRGB(12, 14, 20)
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
            local fn, compErr = loadstring(src)
            if not fn then
                execOut.TextColor3 = THEME.Danger
                execOut.Text = "Erro de sintaxe: " .. tostring(compErr)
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
                empty.Text = "Nenhum script salvo ainda. Digite um nome acima e clique em Salvar."
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 10
                empty.TextColor3 = THEME.SubText
                empty.TextWrapped = true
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
                bRun.TextColor3 = Color3.fromRGB(12, 14, 20)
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
                notify("Biblioteca Lua", "Script '" .. tostring(res) .. "' salvo!", "ok")
            else
                notify("Biblioteca Lua", tostring(res), "warn")
            end
        end)

        runBtn.MouseButton1Click:Connect(function() runLuaSource(codeBox.Text) end)
        clrBtn.MouseButton1Click:Connect(function() codeBox.Text = "" execOut.Text = "Limpo." end)

        local function setSub(isExec)
            chatView.Visible = not isExec
            execView.Visible = isExec
            tabChat.BackgroundColor3 = isExec and THEME.Card or THEME.Accent
            tabChat.TextColor3 = isExec and THEME.SubText or Color3.fromRGB(12, 14, 20)
            tabExec.BackgroundColor3 = isExec and THEME.Accent or THEME.Card
            tabExec.TextColor3 = isExec and Color3.fromRGB(12, 14, 20) or THEME.SubText
            if isExec then renderSavedScripts() end
        end
        tabChat.MouseButton1Click:Connect(function() setSub(false) end)
        tabExec.MouseButton1Click:Connect(function() setSub(true) end)
        setSub(false)

        local busy = false
        local function submitPrompt(text)
            text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if text == "" or busy or not cloud then return end
            busy = true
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
                sendBtn.Text = "Enviar"
                if not ok or not dec then
                    addBubble("Velych AI", "Ops: " .. tostring(err or "Erro ao conectar na Gemini API."), true)
                    return
                end
                local reply = tostring(dec.reply or "Prontinho!")
                pushHistory("model", reply)
                addBubble("Velych AI", reply, true)
                if voiceEnabled then cloud.speakFemale(account, reply, voiceChoice) end
                if type(dec.actions) == "table" and #dec.actions > 0 and onActions then
                    pcall(onActions, dec.actions)
                end
                if type(dec.lua) == "string" and dec.lua:gsub("%s+", "") ~= "" then
                    codeBox.Text = dec.lua
                    notify("Velych AI", "Script Lua gerado! Abra 'Executor Lua' para rodar ou salvar.", "ok")
                end
            end)
        end

        for _, chip in ipairs({
            { lbl = "Analisar Server", msg = "Faca um resumo curto do servidor atual usando o Raio-X (jogadores, itens, jogo) e me de uma dica." },
            { lbl = "Explorar Mapa", msg = "Controle meu personagem e saia explorando o mapa ao redor." },
            { lbl = "Dancar", msg = "Faca meu personagem dancar agora." },
            { lbl = "ESP + Neon", msg = "Ative ESP, Chapeu Chines e shader Cyberpunk." }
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

        -- Arrastar ou abrir pela bolinha
        do
            local dragging, moved, dStart, sPos
            orb.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true moved = false dStart = inp.Position sPos = orb.Position
                end
            end)
            table.insert(dragConns, Util.Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    local d = inp.Position - dStart
                    if d.Magnitude > 5 then moved = true end
                    orb.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
                end
            end))
            table.insert(dragConns, Util.Services.UserInputService.InputEnded:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                    dragging = false
                    if not moved then
                        panel.Visible = not panel.Visible
                    end
                end
            end))
        end

        -- Voz Feminina Neural de Boas-Vindas (Gemini 2.5 Flash TTS, opcional em Config > Interface)
        if cloud and (not profiles or profiles.data.welcomeVoice ~= false) then
            task.delay(0.8, function()
                if voiceEnabled and orb and orb.Parent then
                    cloud.speakFemale(account, "Ola " .. tostring(account.username) .. ", bem-vindo de volta ao TempoHub!", voiceChoice)
                end
            end)
        end

        return {
            orb = orb,
            panel = panel,
            setAutopilotStatus = updateAutopilotBar,
            refreshSavedScripts = renderSavedScripts,
            setVisible = function(v)
                orb.Visible = v
                if not v then panel.Visible = false end
            end,
            refreshTheme = function(t)
                THEME = t
                orb.BackgroundColor3 = t.Bg
                orb.TextColor3 = t.Accent
                orbStroke.Color = t.Accent
                panel.BackgroundColor3 = t.Bg
                panelStroke.Color = t.Accent
                hdr.BackgroundColor3 = t.Sidebar
                sendBtn.BackgroundColor3 = t.Accent
                runBtn.BackgroundColor3 = t.Accent
            end,
            destroy = function()
                for _, c in ipairs(dragConns) do pcall(function() c:Disconnect() end) end
                if orb and orb.Parent then orb:Destroy() end
                if panel and panel.Parent then panel:Destroy() end
            end
        }
    end

    return VelychAI
end
