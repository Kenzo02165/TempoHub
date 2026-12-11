-- TempoHub v3.0 // UI/ActiveList.lua
-- HUD Minimalista no canto superior direito mostrando apenas funcoes ativas
return function(Util)
    local ActiveList = {}

    function ActiveList.create(screenGui, THEME, getFlagsFn, aliveFn)
        local wrap = Instance.new("Frame")
        wrap.Name = "TempoHub_ActiveList"
        wrap.Size = UDim2.new(0, 178, 0, 0)
        wrap.Position = UDim2.new(1, -190, 0, 56)
        wrap.AutomaticSize = Enum.AutomaticSize.Y
        wrap.BackgroundTransparency = 1
        wrap.ZIndex = 45
        wrap.Parent = screenGui

        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 4)
        lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = wrap

        local visible = true
        local lastKey = ""

        local function rebuild(items)
            for _, c in ipairs(wrap:GetChildren()) do
                if c:IsA("Frame") then c:Destroy() end
            end
            for i, name in ipairs(items) do
                local pill = Instance.new("Frame")
                pill.Size = UDim2.new(0, math.clamp(#name * 7 + 22, 76, 174), 0, 22)
                pill.BackgroundColor3 = THEME.Bg
                pill.BackgroundTransparency = 0.18
                pill.LayoutOrder = i
                pill.ZIndex = 46
                pill.Parent = wrap
                Util.corner(pill, 5)
                Util.stroke(pill, THEME.Border, 1, 0.35)

                local bar = Instance.new("Frame")
                bar.Size = UDim2.new(0, 3, 1, -4)
                bar.Position = UDim2.new(1, -4, 0, 2)
                bar.BackgroundColor3 = THEME.Accent
                bar.BorderSizePixel = 0
                bar.ZIndex = 47
                bar.Parent = pill
                Util.corner(bar, 2)

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -14, 1, 0)
                lbl.Position = UDim2.new(0, 6, 0, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = name
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextSize = 10
                lbl.TextColor3 = THEME.Text
                lbl.TextXAlignment = Enum.TextXAlignment.Right
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.ZIndex = 47
                lbl.Parent = pill
            end
        end

        task.spawn(function()
            while aliveFn and aliveFn() and wrap and wrap.Parent do
                if visible and getFlagsFn then
                    local ok, items = pcall(getFlagsFn)
                    if ok and type(items) == "table" then
                        local k = table.concat(items, "|")
                        if k ~= lastKey then
                            lastKey = k
                            rebuild(items)
                        end
                    end
                end
                task.wait(0.6)
            end
        end)

        return {
            frame = wrap,
            setVisible = function(v)
                visible = (v == true)
                wrap.Visible = visible
                if visible then lastKey = "" end
            end,
            refreshTheme = function(t)
                THEME = t
                lastKey = ""
            end,
            destroy = function()
                if wrap and wrap.Parent then wrap:Destroy() end
            end
        }
    end

    return ActiveList
end
