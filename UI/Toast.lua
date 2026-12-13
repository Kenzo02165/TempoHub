-- VELYCH // UI/Toast.lua
-- Notificacoes Glassmorphism no canto inferior direito (Icone, titulo, descricao, entrada/saida suave).
return function(Util)
    local Toast = {}

    function Toast.create(screenGui, THEME)
        local holder = Instance.new("Frame")
        holder.Name = "Velych_Notifications"
        holder.Size = UDim2.new(0, 320, 0, 350)
        holder.Position = UDim2.new(1, -336, 1, -366)
        holder.BackgroundTransparency = 1
        holder.ZIndex = 95
        holder.Parent = screenGui

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.Padding = UDim.new(0, 8)
        layout.Parent = holder

        local currentTheme = THEME
        local activeCards = {}
        local orderSeq = 0

        local function dismissCard(wrap)
            if not (wrap and wrap.Parent) then return end
            for i = #activeCards, 1, -1 do
                if activeCards[i] == wrap then table.remove(activeCards, i) end
            end
            local card = wrap:FindFirstChild("Card")
            if card then
                Util.tween(card, 0.22, { Position = UDim2.new(0, 350, 0, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quint)
            end
            task.delay(0.24, function()
                if wrap and wrap.Parent then wrap:Destroy() end
            end)
        end

        local function show(title, msg, kind, duration)
            if not holder or not holder.Parent then return end
            duration = duration or 3.8
            orderSeq = orderSeq + 1

            while #activeCards >= 4 do
                local oldest = table.remove(activeCards, 1)
                dismissCard(oldest)
            end

            local accent = currentTheme.Accent2 or currentTheme.Accent
            local glyph = "◈"
            if kind == "err" or kind == "error" then
                accent = currentTheme.Danger or Color3.fromRGB(244, 63, 94)
                glyph = "!"
            elseif kind == "warn" then
                accent = currentTheme.Warn or Color3.fromRGB(250, 204, 88)
                glyph = "★"
            elseif kind == "ok" or kind == "success" then
                accent = currentTheme.Success or Color3.fromRGB(52, 211, 153)
                glyph = "✓"
            end

            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 62)
            wrap.BackgroundTransparency = 1
            wrap.ClipsDescendants = true
            wrap.LayoutOrder = orderSeq
            wrap.ZIndex = 95
            wrap.Parent = holder
            table.insert(activeCards, wrap)

            local card = Instance.new("TextButton")
            card.Name = "Card"
            card.Size = UDim2.new(1, 0, 1, 0)
            card.Position = UDim2.new(0, 340, 0, 0)
            card.BackgroundColor3 = Color3.fromRGB(13, 12, 24)
            card.BackgroundTransparency = 0.05
            card.Text = ""
            card.AutoButtonColor = false
            card.ClipsDescendants = true
            card.ZIndex = 96
            card.Parent = wrap
            Util.corner(card, 12)
            Util.stroke(card, accent, 1.4, 0.16)

            local glowBar = Instance.new("Frame")
            glowBar.Size = UDim2.new(0, 3, 1, -14)
            glowBar.Position = UDim2.new(0, 0, 0, 7)
            glowBar.BackgroundColor3 = accent
            glowBar.BorderSizePixel = 0
            glowBar.ZIndex = 97
            glowBar.Parent = card
            Util.corner(glowBar, 2)

            local badge = Instance.new("TextLabel")
            badge.Size = UDim2.new(0, 30, 0, 30)
            badge.Position = UDim2.new(0, 12, 0.5, -15)
            badge.BackgroundColor3 = accent
            badge.BackgroundTransparency = 0.82
            badge.Text = glyph
            badge.Font = Enum.Font.GothamBold
            badge.TextSize = 13
            badge.TextColor3 = accent
            badge.ZIndex = 97
            badge.Parent = card
            Util.corner(badge, 9)

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, -96, 0, 16)
            tLbl.Position = UDim2.new(0, 50, 0, 10)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = tostring(title or "VELYCH")
            tLbl.Font = Enum.Font.GothamBold
            tLbl.TextSize = 11
            tLbl.TextColor3 = currentTheme.Text
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.TextTruncate = Enum.TextTruncate.AtEnd
            tLbl.ZIndex = 97
            tLbl.Parent = card

            local timeLbl = Instance.new("TextLabel")
            timeLbl.Size = UDim2.new(0, 38, 0, 14)
            timeLbl.Position = UDim2.new(1, -46, 0, 10)
            timeLbl.BackgroundTransparency = 1
            timeLbl.Text = os.date("%H:%M")
            timeLbl.Font = Enum.Font.Gotham
            timeLbl.TextSize = 9
            timeLbl.TextColor3 = currentTheme.SubText
            timeLbl.TextXAlignment = Enum.TextXAlignment.Right
            timeLbl.ZIndex = 97
            timeLbl.Parent = card

            local mLbl = Instance.new("TextLabel")
            mLbl.Size = UDim2.new(1, -60, 0, 24)
            mLbl.Position = UDim2.new(0, 50, 0, 27)
            mLbl.BackgroundTransparency = 1
            mLbl.Text = tostring(msg or "")
            mLbl.Font = Enum.Font.Gotham
            mLbl.TextSize = 10
            mLbl.TextColor3 = currentTheme.SubText
            mLbl.TextXAlignment = Enum.TextXAlignment.Left
            mLbl.TextYAlignment = Enum.TextYAlignment.Top
            mLbl.TextTruncate = Enum.TextTruncate.AtEnd
            mLbl.TextWrapped = true
            mLbl.ZIndex = 97
            mLbl.Parent = card

            local prog = Instance.new("Frame")
            prog.Size = UDim2.new(1, 0, 0, 2)
            prog.Position = UDim2.new(0, 0, 1, -2)
            prog.BackgroundColor3 = accent
            prog.BackgroundTransparency = 0.15
            prog.BorderSizePixel = 0
            prog.ZIndex = 98
            prog.Parent = card

            Util.tween(card, 0.28, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Util.tween(prog, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

            card.MouseButton1Click:Connect(function()
                dismissCard(wrap)
            end)

            task.delay(duration, function()
                dismissCard(wrap)
            end)
        end

        return {
            show = show,
            refreshTheme = function(t) currentTheme = t end,
            destroy = function()
                if holder and holder.Parent then holder:Destroy() end
            end
        }
    end

    return Toast
end