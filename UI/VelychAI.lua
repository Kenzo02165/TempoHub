-- TempoHub v2.8 // Velych AI (Bolinha Flutuante + Controle do Menu + Voz Feminina PT-BR + Mini-Executor Lua)
return function(Util)
    local VelychAI = {}

    function VelychAI.create(opts)
        local screenGui = opts.ScreenGui
        local THEME = opts.Theme
        local account = opts.Account
        local detected = opts.Detected
        local cloud = opts.CloudMod
        local onActions = opts.OnActions
        local notify = opts.Notify

        local voiceEnabled = true
        local dragConns = {}

        -- Bolinha Flutuante da Velych AI no canto inferior direito
        local orb = Instance.new("TextButton")
        orb.Name = "TempoHub_VelychAI_Orb"
        orb.Size = UDim2.new(0, 48, 0, 48)
        orb.Position = UDim2.new(1, -64, 1, -66)
        orb.BackgroundColor3 = THEME.Bg
        orb.BackgroundTransparency = 0.08
        orb.Text = "AI"
        orb.Font = Enum.Font.GothamBlack
        orb.TextSize = 15
        orb.TextColor3 = THEME.Accent
        orb.AutoButtonColor = false
        orb.ZIndex = 65
        orb.Parent = screenGui
        Util.corner(orb, 24)
        local orbStroke = Util.stroke(orb, THEME.Accent, 2)

        -- Painel Glass da Velych AI (abre acima da bolinha)
        local panel = Instance.new("Frame")
        panel.Name = "TempoHub_VelychAI_Panel"
        panel.Size = UDim2.new(0, 360, 0, 420)
        panel.Position = UDim2.new(1, -378, 1, -496)
        panel.BackgroundColor3 = THEME.Bg
        panel.BackgroundTransparency = 0.08
        panel.ClipsDescendants = true
        panel.Active = true
        panel.Visible = false
        panel.ZIndex = 66
        panel.Parent = screenGui
        Util.corner(panel, 12)
        local panelStroke = Util.stroke(panel, THEME.Accent, 1.5, 0.2)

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
        hTitle.Size = UDim2.new(1, -130, 1, 0)
        hTitle.Position = UDim2.new(0, 14, 0, 0)
        hTitle.BackgroundTransparency = 1
        hTitle.Text = "✦ Velych AI  •  Gemini"
        hTitle.Font = Enum.Font.GothamBold
        hTitle.TextSize = 12
        hTitle.TextColor3 = THEME.Text
        hTitle.TextXAlignment = Enum.TextXAlignment.Left
        hTitle.ZIndex = 68
        hTitle.Parent = hdr

        local voiceBtn = Instance.new("TextButton")
        voiceBtn.Size = UDim2.new(0, 68, 0, 24)
        voiceBtn.Position = UDim2.new(1, -104, 0.5, -12)
        voiceBtn.BackgroundColor3 = THEME.Accent
        voiceBtn.BackgroundTransparency = 0.2
        voiceBtn.Text = "Voz: ON"
        voiceBtn.Font = Enum.Font.GothamBold
        voiceBtn.TextSize = 10
        voiceBtn.TextColor3 = Color3.fromRGB(12, 14, 20)
        voiceBtn.ZIndex = 68
        voiceBtn.Parent = hdr
        Util.corner(voiceBtn, 6)
        voiceBtn.MouseButton1Click:Connect(function()
            voiceEnabled = not voiceEnabled
            voiceBtn.Text = voiceEnabled and "Voz: ON" or "Voz: OFF"
            voiceBtn.BackgroundColor3 = voiceEnabled and THEME.Accent or THEME.Card
            voiceBtn.TextColor3 = voiceEnabled and Color3.fromRGB(12, 14, 20) or THEME.SubText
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
        local tabChat = mkSub("💬 Chat IA", 0)
        local tabExec = mkSub("⚡ Executor Lua", 0.5)

        -- VIEW 1: CHAT IA
        local chatView = Instance.new("Frame")
        chatView.Size = UDim2.new(1, -20, 1, -86)
        chatView.Position = UDim2.new(0, 10, 0, 80)
        chatView.BackgroundTransparency = 1
        chatView.ZIndex = 67
        chatView.Parent = panel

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

        addBubble("Velych AI", "Ola " .. tostring(account.username) .. "! Posso ligar funcoes do TempoHub, tocar piano, analisar links de imagem ou escrever scripts Lua pra voce.", true)

        -- Sugestoes rapidas
        local chipsRow = Instance.new("Frame")
        chipsRow.Size = UDim2.new(1, 0, 0, 24)
        chipsRow.Position = UDim2.new(0, 0, 1, -68)
        chipsRow.BackgroundTransparency = 1
        chipsRow.ZIndex = 68
        chipsRow.Parent = chatView
        local cLay = Instance.new("UIListLayout")
        cLay.FillDirection = Enum.FillDirection.Horizontal
        cLay.Padding = UDim.new(0, 5)
        cLay.Parent = chipsRow

        local askBox = Instance.new("TextBox")
        askBox.Size = UDim2.new(1, -66, 0, 34)
        askBox.Position = UDim2.new(0, 0, 1, -36)
        askBox.BackgroundColor3 = THEME.Input
        askBox.PlaceholderText = "Peca algo ou cole link de imagem..."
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

        -- VIEW 2: EXECUTOR LUA EMBUTIDO
        local execView = Instance.new("Frame")
        execView.Size = UDim2.new(1, -20, 1, -86)
        execView.Position = UDim2.new(0, 10, 0, 80)
        execView.BackgroundTransparency = 1
        execView.Visible = false
        execView.ZIndex = 67
        execView.Parent = panel

        local codeBox = Instance.new("TextBox")
        codeBox.Size = UDim2.new(1, 0, 1, -86)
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
        Util.pad(codeBox, 8, 8, 8, 8)

        local execOut = Instance.new("TextLabel")
        execOut.Size = UDim2.new(1, 0, 0, 36)
        execOut.Position = UDim2.new(0, 0, 1, -78)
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
        Util.pad(execOut, 4, 8, 4, 8)

        local runBtn = Instance.new("TextButton")
        runBtn.Size = UDim2.new(0.65, -4, 0, 34)
        runBtn.Position = UDim2.new(0, 0, 1, -36)
        runBtn.BackgroundColor3 = THEME.Accent
        runBtn.Text = "▶ Executar Script"
        runBtn.Font = Enum.Font.GothamBold
        runBtn.TextSize = 11
        runBtn.TextColor3 = Color3.fromRGB(12, 14, 20)
        runBtn.ZIndex = 68
        runBtn.Parent = execView
        Util.corner(runBtn, 7)

        local clrBtn = Instance.new("TextButton")
        clrBtn.Size = UDim2.new(0.35, -4, 0, 34)
        clrBtn.Position = UDim2.new(0.65, 4, 1, -36)
        clrBtn.BackgroundColor3 = THEME.Card
        clrBtn.Text = "Limpar"
        clrBtn.Font = Enum.Font.GothamBold
        clrBtn.TextSize = 11
        clrBtn.TextColor3 = THEME.Text
        clrBtn.ZIndex = 68
        clrBtn.Parent = execView
        Util.corner(clrBtn, 7)

        runBtn.MouseButton1Click:Connect(function()
            local src = codeBox.Text
            if src:gsub("%s+", "") == "" then return end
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
        end)
        clrBtn.MouseButton1Click:Connect(function() codeBox.Text = "" execOut.Text = "Limpo." end)

        local function setSub(isExec)
            chatView.Visible = not isExec
            execView.Visible = isExec
            tabChat.BackgroundColor3 = isExec and THEME.Card or THEME.Accent
            tabChat.TextColor3 = isExec and THEME.SubText or Color3.fromRGB(12, 14, 20)
            tabExec.BackgroundColor3 = isExec and THEME.Accent or THEME.Card
            tabExec.TextColor3 = isExec and Color3.fromRGB(12, 14, 20) or THEME.SubText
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

            task.spawn(function()
                local ok, dec, err = cloud.askAI(account, detected, text)
                busy = false
                sendBtn.Text = "Enviar"
                if not ok or not dec then
                    addBubble("Velych AI", "Ops: " .. tostring(err or "Erro ao conectar na Gemini API."), true)
                    return
                end
                local reply = tostring(dec.reply or "Prontinho!")
                addBubble("Velych AI", reply, true)
                if voiceEnabled then cloud.speakFemale(account, reply) end
                if type(dec.actions) == "table" and #dec.actions > 0 and onActions then
                    pcall(onActions, dec.actions)
                end
                if type(dec.lua) == "string" and dec.lua:gsub("%s+", "") ~= "" then
                    codeBox.Text = dec.lua
                    notify("Velych AI", "Script Lua gerado! Abra a aba 'Executor Lua' para rodar.", "ok")
                end
            end)
        end

        for _, quick in ipairs({ "ESP + Chapeu", "Cyberpunk", "Modo Farm" }) do
            local cb = Instance.new("TextButton")
            cb.Size = UDim2.new(0, 108, 1, 0)
            cb.BackgroundColor3 = THEME.Card
            cb.Text = quick
            cb.Font = Enum.Font.GothamSemibold
            cb.TextSize = 10
            cb.TextColor3 = THEME.SubText
            cb.ZIndex = 68
            cb.Parent = chipsRow
            Util.corner(cb, 6)
            cb.MouseButton1Click:Connect(function() submitPrompt("Ative " .. quick) end)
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

        -- Voz Feminina de Boas-Vindas ao abrir o menu!
        if cloud then
            task.delay(0.8, function()
                if voiceEnabled and orb and orb.Parent then
                    cloud.speakFemale(account, "Ola " .. tostring(account.username) .. "! Bem vindo ao TempoHub. Todos os sistemas estao prontos.")
                end
            end)
        end

        return {
            orb = orb,
            panel = panel,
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
