return function(Util)
    local Toast = {}

    function Toast.create(screenGui, THEME)
        local holder = Instance.new("Frame")
        holder.Name = "TempoHub_Toasts"
        holder.Size = UDim2.new(0, 300, 1, -24)
        holder.Position = UDim2.new(1, -314, 0, 12)
        holder.BackgroundTransparency = 1
        holder.ZIndex = 90
        holder.Parent = screenGui

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.Padding = UDim.new(0, 8)
        layout.Parent = holder

        local currentTheme = THEME

        local function show(title, msg, kind, duration)
            if not holder or not holder.Parent then return end
            duration = duration or 3.6
            local accent = currentTheme.Accent
            if kind == "err" or kind == "error" then
                accent = Color3.fromRGB(235, 87, 87)
            elseif kind == "warn" then
                accent = Color3.fromRGB(245, 194, 92)
            elseif kind == "ok" or kind == "success" then
                accent = Color3.fromRGB(78, 205, 138)
            end

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 62)
            card.BackgroundColor3 = currentTheme.Bg
            card.BackgroundTransparency = 0.14
            card.ClipsDescendants = true
            card.ZIndex = 91
            card.Parent = holder
            Util.corner(card, 9)
            Util.stroke(card, accent, 1.3)

            local barLeft = Instance.new("Frame")
            barLeft.Size = UDim2.new(0, 4, 1, 0)
            barLeft.BackgroundColor3 = accent
            barLeft.BorderSizePixel = 0
            barLeft.ZIndex = 92
            barLeft.Parent = card

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, -22, 0, 18)
            tLbl.Position = UDim2.new(0, 14, 0, 7)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = tostring(title or "TempoHub")
            tLbl.Font = Enum.Font.GothamBold
            tLbl.TextSize = 12
            tLbl.TextColor3 = currentTheme.Text
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.TextTruncate = Enum.TextTruncate.AtEnd
            tLbl.ZIndex = 92
            tLbl.Parent = card

            local mLbl = Instance.new("TextLabel")
            mLbl.Size = UDim2.new(1, -22, 0, 28)
            mLbl.Position = UDim2.new(0, 14, 0, 25)
            mLbl.BackgroundTransparency = 1
            mLbl.Text = tostring(msg or "")
            mLbl.Font = Enum.Font.Gotham
            mLbl.TextSize = 11
            mLbl.TextColor3 = currentTheme.SubText
            mLbl.TextXAlignment = Enum.TextXAlignment.Left
            mLbl.TextYAlignment = Enum.TextYAlignment.Top
            mLbl.TextWrapped = true
            mLbl.ZIndex = 92
            mLbl.Parent = card

            local prog = Instance.new("Frame")
            prog.Size = UDim2.new(1, 0, 0, 2)
            prog.Position = UDim2.new(0, 0, 1, -2)
            prog.BackgroundColor3 = accent
            prog.BorderSizePixel = 0
            prog.ZIndex = 93
            prog.Parent = card

            Util.tween(prog, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

            task.delay(duration, function()
                if card and card.Parent then
                    Util.tween(card, 0.2, { BackgroundTransparency = 1 })
                    task.wait(0.22)
                    if card and card.Parent then card:Destroy() end
                end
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
