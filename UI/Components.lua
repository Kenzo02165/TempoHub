-- TempoHub v4.0 // Kit de Componentes Ultra-Animados (Glass + Sub-Abas + Grid 2 Colunas + Toggles Elasticos)
return function(Util)
    local Components = {}

    function Components.create(THEME, hookTheme, hasPremium, notify, playSfxFn)
        local UI = {}
        local function sfx(k)
            if playSfxFn then playSfxFn(k) end
        end

        function UI.addSection(parent, title)
            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 24)
            wrap.BackgroundTransparency = 1
            wrap.ZIndex = 7
            wrap.Parent = parent

            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 6, 0, 6)
            dot.Position = UDim2.new(0, 2, 0.5, -3)
            dot.BackgroundColor3 = THEME.Accent
            dot.BorderSizePixel = 0
            dot.ZIndex = 8
            dot.Parent = wrap
            Util.corner(dot, 3)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -18, 1, 0)
            lbl.Position = UDim2.new(0, 14, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = string.upper(tostring(title or ""))
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 10
            lbl.TextColor3 = THEME.SubText
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.ZIndex = 8
            lbl.Parent = wrap

            local line = Instance.new("Frame")
            line.Size = UDim2.new(1, 0, 0, 1)
            line.Position = UDim2.new(0, 0, 1, -1)
            line.BackgroundColor3 = THEME.Border
            line.BackgroundTransparency = 0.55
            line.BorderSizePixel = 0
            line.ZIndex = 7
            line.Parent = wrap

            hookTheme(function()
                dot.BackgroundColor3 = THEME.Accent
                line.BackgroundColor3 = THEME.Border
            end)
            return wrap
        end

        function UI.createSubTabs(parent, names)
            local bar = Instance.new("ScrollingFrame")
            bar.Size = UDim2.new(1, 0, 0, 34)
            bar.BackgroundColor3 = THEME.Input
            bar.BackgroundTransparency = 0.32
            bar.BorderSizePixel = 0
            bar.ScrollBarThickness = 0
            bar.AutomaticCanvasSize = Enum.AutomaticSize.X
            bar.CanvasSize = UDim2.new(0, 0, 0, 0)
            bar.ZIndex = 8
            bar.Parent = parent
            Util.corner(bar, 8)
            local barSt = Util.stroke(bar, THEME.Border, 1, 0.25)
            Util.pad(bar, 3, 4, 3, 4)

            local lay = Instance.new("UIListLayout")
            lay.FillDirection = Enum.FillDirection.Horizontal
            lay.Padding = UDim.new(0, 4)
            lay.VerticalAlignment = Enum.VerticalAlignment.Center
            lay.Parent = bar

            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, 0, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.BackgroundTransparency = 1
            holder.ZIndex = 7
            holder.Parent = parent

            local subPages = {}
            local btns = {}
            local activeName = names[1]

            local function selectSub(name)
                activeName = name
                for n, pg in pairs(subPages) do
                    local isAct = (n == name)
                    pg.Visible = isAct
                    if isAct then
                        pg.Position = UDim2.new(0, 14, 0, 0)
                        Util.tween(pg, 0.22, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
                    end
                end
                for n, b in pairs(btns) do
                    local isAct = (n == name)
                    Util.tween(b, 0.2, {
                        BackgroundColor3 = isAct and THEME.Accent or THEME.Card,
                        BackgroundTransparency = isAct and 0.12 or 0.72,
                        TextColor3 = isAct and Color3.fromRGB(12, 14, 20) or THEME.SubText
                    })
                end
            end

            for _, n in ipairs(names) do
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, math.max(76, #n * 7 + 22), 1, 0)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 0.72
                b.Text = n
                b.Font = Enum.Font.GothamBold
                b.TextSize = 11
                b.TextColor3 = THEME.SubText
                b.AutoButtonColor = false
                b.ZIndex = 9
                b.Parent = bar
                Util.corner(b, 6)
                b.MouseButton1Click:Connect(function()
                    sfx("click")
                    selectSub(n)
                end)
                btns[n] = b

                local pg = Instance.new("Frame")
                pg.Size = UDim2.new(1, 0, 0, 0)
                pg.AutomaticSize = Enum.AutomaticSize.Y
                pg.BackgroundTransparency = 1
                pg.Visible = false
                pg.ZIndex = 7
                pg.Parent = holder
                local pl = Instance.new("UIListLayout")
                pl.Padding = UDim.new(0, 7)
                pl.Parent = pg
                subPages[n] = pg
            end

            hookTheme(function()
                bar.BackgroundColor3 = THEME.Input
                barSt.Color = THEME.Border
                selectSub(activeName)
            end)

            selectSub(names[1])
            return subPages, selectSub
        end

        function UI.createGrid(parent, cellHeight)
            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 0)
            wrap.AutomaticSize = Enum.AutomaticSize.Y
            wrap.BackgroundTransparency = 1
            wrap.ZIndex = 7
            wrap.Parent = parent

            local g = Instance.new("UIGridLayout")
            g.CellSize = UDim2.new(0.5, -4, 0, cellHeight or 56)
            g.CellPadding = UDim2.new(0, 8, 0, 8)
            g.SortOrder = Enum.SortOrder.LayoutOrder
            g.Parent = wrap
            return wrap
        end

        function UI.addGridCard(gridParent, title, subtitle, badgeText, isActive, callback)
            local c = Instance.new("TextButton")
            c.BackgroundColor3 = THEME.Card
            c.BackgroundTransparency = isActive and 0.22 or 0.4
            c.Text = ""
            c.AutoButtonColor = false
            c.ZIndex = 7
            c.Parent = gridParent
            Util.corner(c, 8)
            local st = Util.stroke(c, isActive and THEME.Accent or THEME.Border, isActive and 1.5 or 1)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -18, 0, 17)
            t.Position = UDim2.new(0, 10, 0, 8)
            t.BackgroundTransparency = 1
            t.Text = title
            t.Font = Enum.Font.GothamBold
            t.TextSize = 11
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextTruncate = Enum.TextTruncate.AtEnd
            t.ZIndex = 8
            t.Parent = c

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -18, 0, 14)
            s.Position = UDim2.new(0, 10, 0, 27)
            s.BackgroundTransparency = 1
            s.Text = subtitle or ""
            s.Font = Enum.Font.Gotham
            s.TextSize = 10
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.TextTruncate = Enum.TextTruncate.AtEnd
            s.ZIndex = 8
            s.Parent = c

            if badgeText and badgeText ~= "" then
                local bdg = Instance.new("TextLabel")
                bdg.Size = UDim2.new(0, 56, 0, 16)
                bdg.Position = UDim2.new(1, -64, 0, 8)
                bdg.BackgroundColor3 = THEME.Accent
                bdg.BackgroundTransparency = isActive and 0.15 or 0.8
                bdg.Text = badgeText
                bdg.Font = Enum.Font.GothamBold
                bdg.TextSize = 9
                bdg.TextColor3 = isActive and Color3.fromRGB(12, 14, 20) or THEME.Accent
                bdg.ZIndex = 8
                bdg.Parent = c
                Util.corner(bdg, 4)
            end

            c.MouseEnter:Connect(function()
                Util.tween(st, 0.14, { Color = THEME.Accent })
                Util.tween(c, 0.14, { BackgroundTransparency = 0.2 })
            end)
            c.MouseLeave:Connect(function()
                Util.tween(st, 0.16, { Color = isActive and THEME.Accent or THEME.Border })
                Util.tween(c, 0.16, { BackgroundTransparency = isActive and 0.22 or 0.4 })
            end)
            c.MouseButton1Click:Connect(function()
                sfx("click")
                if callback then callback() end
            end)

            hookTheme(function()
                c.BackgroundColor3 = THEME.Card
                st.Color = isActive and THEME.Accent or THEME.Border
            end)
            return c
        end

        function UI.addToggle(parent, title, subtitle, defaultVal, callback, opts)
            local isPrem = opts and opts.premium
            local state = defaultVal == true

            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 44)
            row.BackgroundColor3 = THEME.Card
            row.BackgroundTransparency = 0.36
            row.Text = ""
            row.AutoButtonColor = false
            row.ZIndex = 7
            row.Parent = parent
            Util.corner(row, 8)
            local st = Util.stroke(row, state and THEME.Accent or THEME.Border, 1, state and 0.2 or 0.35)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -76, 0, 16)
            t.Position = UDim2.new(0, 12, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = isPrem and (title .. "  [VIP]") or title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 11
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.ZIndex = 8
            t.Parent = row

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -76, 0, 14)
            s.Position = UDim2.new(0, 12, 0, 23)
            s.BackgroundTransparency = 1
            s.Text = subtitle or ""
            s.Font = Enum.Font.Gotham
            s.TextSize = 10
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.TextTruncate = Enum.TextTruncate.AtEnd
            s.ZIndex = 8
            s.Parent = row

            local pill = Instance.new("Frame")
            pill.Size = UDim2.new(0, 40, 0, 22)
            pill.Position = UDim2.new(1, -52, 0.5, -11)
            pill.BackgroundColor3 = state and THEME.Accent or THEME.Input
            pill.BorderSizePixel = 0
            pill.ZIndex = 8
            pill.Parent = row
            Util.corner(pill, 11)
            local pSt = Util.stroke(pill, state and THEME.Accent or THEME.Border, 1)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 16, 0, 16)
            knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
            knob.BackgroundColor3 = Color3.new(1, 1, 1)
            knob.BorderSizePixel = 0
            knob.ZIndex = 9
            knob.Parent = pill
            Util.corner(knob, 8)

            local function sync()
                Util.tween(pill, 0.2, { BackgroundColor3 = state and THEME.Accent or THEME.Input })
                Util.tween(pSt, 0.2, { Color = state and THEME.Accent or THEME.Border })
                Util.tween(st, 0.2, { Color = state and THEME.Accent or THEME.Border, Transparency = state and 0.2 or 0.35 })
                Util.tween(knob, 0.24, {
                    Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
                }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end

            row.MouseEnter:Connect(function()
                Util.tween(row, 0.14, { BackgroundTransparency = 0.2 })
                Util.tween(st, 0.14, { Color = THEME.Accent })
            end)
            row.MouseLeave:Connect(function()
                Util.tween(row, 0.16, { BackgroundTransparency = 0.36 })
                Util.tween(st, 0.16, { Color = state and THEME.Accent or THEME.Border })
            end)
            row.MouseButton1Click:Connect(function()
                if isPrem and not hasPremium() then
                    notify("Premium", "Recurso exclusivo VIP / Dono.", "warn")
                    return
                end
                state = not state
                sfx("toggle")
                sync()
                if callback then callback(state) end
            end)

            hookTheme(function()
                row.BackgroundColor3 = THEME.Card
                sync()
            end)
            return row
        end

        function UI.addSlider(parent, title, minVal, maxVal, defaultVal, step, suffix, callback, opts)
            local isPrem = opts and opts.premium
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 0, 48)
            box.BackgroundColor3 = THEME.Card
            box.BackgroundTransparency = 0.36
            box.ZIndex = 7
            box.Parent = parent
            Util.corner(box, 8)
            local st = Util.stroke(box, THEME.Border, 1, 0.35)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -90, 0, 16)
            t.Position = UDim2.new(0, 12, 0, 7)
            t.BackgroundTransparency = 1
            t.Text = isPrem and (title .. "  [VIP]") or title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 11
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.ZIndex = 8
            t.Parent = box

            local valL = Instance.new("TextLabel")
            valL.Size = UDim2.new(0, 70, 0, 18)
            valL.Position = UDim2.new(1, -82, 0, 6)
            valL.BackgroundColor3 = THEME.Input
            valL.BackgroundTransparency = 0.25
            valL.Text = tostring(defaultVal) .. (suffix or "")
            valL.Font = Enum.Font.GothamBold
            valL.TextSize = 10
            valL.TextColor3 = THEME.Accent
            valL.ZIndex = 8
            valL.Parent = box
            Util.corner(valL, 5)

            local track = Instance.new("TextButton")
            track.Size = UDim2.new(1, -24, 0, 6)
            track.Position = UDim2.new(0, 12, 0, 32)
            track.BackgroundColor3 = THEME.Input
            track.Text = ""
            track.AutoButtonColor = false
            track.ZIndex = 8
            track.Parent = box
            Util.corner(track, 3)

            local initR = math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1)
            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(initR, 0, 1, 0)
            fill.BackgroundColor3 = THEME.Accent
            fill.BorderSizePixel = 0
            fill.ZIndex = 8
            fill.Parent = track
            Util.corner(fill, 3)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 14, 0, 14)
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Position = UDim2.new(initR, 0, 0.5, 0)
            knob.BackgroundColor3 = Color3.new(1, 1, 1)
            knob.BorderSizePixel = 0
            knob.ZIndex = 9
            knob.Parent = track
            Util.corner(knob, 7)
            Util.stroke(knob, THEME.Accent, 1.5)

            local dragging = false
            local function upd(x)
                local aw = track.AbsoluteSize.X
                if aw <= 0 then return end
                local r = math.clamp((x - track.AbsolutePosition.X) / aw, 0, 1)
                local sn = math.clamp(math.floor(((minVal + r * (maxVal - minVal)) / step) + 0.5) * step, minVal, maxVal)
                sn = math.floor(sn * 100 + 0.5) / 100
                local fr = (sn - minVal) / (maxVal - minVal)
                fill.Size = UDim2.new(fr, 0, 1, 0)
                knob.Position = UDim2.new(fr, 0, 0.5, 0)
                valL.Text = tostring(sn) .. (suffix or "")
                if callback then callback(sn) end
            end

            track.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    if isPrem and not hasPremium() then notify("Premium", "Exclusivo VIP / Dono.", "warn") return end
                    dragging = true
                    Util.tween(knob, 0.12, { Size = UDim2.new(0, 17, 0, 17) })
                    upd(inp.Position.X)
                end
            end)
            Util.Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then upd(inp.Position.X) end
            end)
            Util.Services.UserInputService.InputEnded:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                    dragging = false
                    Util.tween(knob, 0.15, { Size = UDim2.new(0, 14, 0, 14) })
                end
            end)

            hookTheme(function()
                box.BackgroundColor3 = THEME.Card
                st.Color = THEME.Border
                fill.BackgroundColor3 = THEME.Accent
                valL.TextColor3 = THEME.Accent
            end)
        end

        function UI.addActionCard(parent, title, subtitle, actionText, callback, opts)
            local isPrem = opts and opts.premium
            local c = Instance.new("TextButton")
            c.Size = UDim2.new(1, 0, 0, 42)
            c.BackgroundColor3 = THEME.Card
            c.BackgroundTransparency = 0.36
            c.Text = ""
            c.AutoButtonColor = false
            c.ZIndex = 7
            c.Parent = parent
            Util.corner(c, 8)
            local st = Util.stroke(c, THEME.Border, 1, 0.35)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -104, 0, 16)
            t.Position = UDim2.new(0, 12, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = isPrem and (title .. "  [VIP]") or title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 11
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextTruncate = Enum.TextTruncate.AtEnd
            t.ZIndex = 8
            t.Parent = c

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -104, 0, 13)
            s.Position = UDim2.new(0, 12, 0, 23)
            s.BackgroundTransparency = 1
            s.Text = subtitle or ""
            s.Font = Enum.Font.Gotham
            s.TextSize = 10
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.TextTruncate = Enum.TextTruncate.AtEnd
            s.ZIndex = 8
            s.Parent = c

            local pill = Instance.new("TextLabel")
            pill.Size = UDim2.new(0, 82, 0, 24)
            pill.Position = UDim2.new(1, -92, 0.5, -12)
            pill.BackgroundColor3 = THEME.Input
            pill.BackgroundTransparency = 0.25
            pill.Text = actionText or ">"
            pill.Font = Enum.Font.GothamBold
            pill.TextSize = 10
            pill.TextColor3 = THEME.SubText
            pill.ZIndex = 8
            pill.Parent = c
            Util.corner(pill, 6)

            c.MouseEnter:Connect(function()
                Util.tween(c, 0.14, { BackgroundTransparency = 0.18 })
                Util.tween(st, 0.14, { Color = THEME.Accent, Transparency = 0.1 })
                Util.tween(pill, 0.14, { BackgroundColor3 = THEME.Accent, TextColor3 = Color3.fromRGB(12, 14, 20) })
            end)
            c.MouseLeave:Connect(function()
                Util.tween(c, 0.16, { BackgroundTransparency = 0.36 })
                Util.tween(st, 0.16, { Color = THEME.Border, Transparency = 0.35 })
                Util.tween(pill, 0.16, { BackgroundColor3 = THEME.Input, TextColor3 = THEME.SubText })
            end)
            c.MouseButton1Click:Connect(function()
                if isPrem and not hasPremium() then notify("Premium", "Exclusivo VIP / Dono.", "warn") return end
                sfx("click")
                if callback then callback() end
            end)

            hookTheme(function()
                c.BackgroundColor3 = THEME.Card
                st.Color = THEME.Border
                pill.BackgroundColor3 = THEME.Input
            end)
            return c
        end

        function UI.addInput(parent, placeholder, multiLine)
            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, multiLine and 88 or 34)
            box.BackgroundColor3 = THEME.Input
            box.BackgroundTransparency = 0.18
            box.PlaceholderText = placeholder or ""
            box.Text = ""
            box.Font = multiLine and Enum.Font.Code or Enum.Font.Gotham
            box.TextSize = 11
            box.TextColor3 = THEME.Text
            box.PlaceholderColor3 = THEME.SubText
            box.ClearTextOnFocus = false
            box.MultiLine = multiLine == true
            box.TextWrapped = multiLine == true
            box.ZIndex = 8
            box.Parent = parent
            Util.corner(box, 7)
            local st = Util.stroke(box, THEME.Border, 1, 0.25)
            Util.pad(box, multiLine and 6 or 0, 10, multiLine and 6 or 0, 10)
            box.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent, Transparency = 0 }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.16, { Color = THEME.Border, Transparency = 0.25 }) end)
            hookTheme(function()
                box.BackgroundColor3 = THEME.Input
                st.Color = THEME.Border
            end)
            return box
        end

        return UI
    end

    return Components
end
