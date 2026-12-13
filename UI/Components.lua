-- VELYCH // UI/Components.lua
-- Kit UI Glassmorphism reativo a tema/transparencia, contraste automatico e cleanup de conexoes.
return function(Util)
    local Components = {}

    local function contrastInk(col)
        if not col then return Color3.new(1, 1, 1) end
        local lum = 0.299 * col.R + 0.587 * col.G + 0.114 * col.B
        return (lum > 0.60) and Color3.fromRGB(12, 12, 18) or Color3.fromRGB(248, 247, 255)
    end

    function Components.create(THEME, hookTheme, hasPremium, notify, playSfxFn)
        local UI = {}
        local orderMap = setmetatable({}, { __mode = "k" })
        local cleanups = {}

        local function nextOrder(parent)
            local n = (orderMap[parent] or 0) + 1
            orderMap[parent] = n
            return n
        end

        local function sfx(k)
            if playSfxFn then playSfxFn(k) end
        end

        local function cardAlpha(hover)
            if THEME.IsLight then
                return hover and 0.06 or 0.16
            end
            return hover and 0.04 or 0.10
        end

        function UI.cleanup()
            for _, fn in ipairs(cleanups) do
                pcall(fn)
            end
            cleanups = {}
        end

        function UI.addSection(parent, title)
            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 22)
            wrap.BackgroundTransparency = 1
            wrap.LayoutOrder = nextOrder(parent)
            wrap.ZIndex = 7
            wrap.Parent = parent

            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 4, 0, 4)
            dot.Position = UDim2.new(0, 2, 0.5, -2)
            dot.BackgroundColor3 = THEME.Accent2 or THEME.Accent
            dot.BorderSizePixel = 0
            dot.ZIndex = 8
            dot.Parent = wrap
            Util.corner(dot, 2)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -14, 0, 14)
            lbl.Position = UDim2.new(0, 10, 0, 3)
            lbl.BackgroundTransparency = 1
            lbl.Text = string.upper(tostring(title or ""))
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 9
            lbl.TextColor3 = THEME.SubText
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.ZIndex = 8
            lbl.Parent = wrap

            local line = Instance.new("Frame")
            line.Size = UDim2.new(1, 0, 0, 1)
            line.Position = UDim2.new(0, 0, 1, -1)
            line.BackgroundColor3 = THEME.Border
            line.BackgroundTransparency = 0.58
            line.BorderSizePixel = 0
            line.ZIndex = 7
            line.Parent = wrap

            hookTheme(function()
                dot.BackgroundColor3 = THEME.Accent2 or THEME.Accent
                lbl.TextColor3 = THEME.SubText
                line.BackgroundColor3 = THEME.Border
            end)
            return wrap
        end

        function UI.addInfoCard(parent, title, valueText, badgeText)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 0, 0)
            box.AutomaticSize = Enum.AutomaticSize.Y
            box.BackgroundColor3 = THEME.Card
            box.BackgroundTransparency = cardAlpha(false)
            box.LayoutOrder = nextOrder(parent)
            box.ZIndex = 7
            box.Parent = parent
            Util.corner(box, 9)
            local st = Util.stroke(box, THEME.Border, 1, 0.45)
            Util.pad(box, 9, 12, 9, 12)

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, badgeText and -84 or 0, 0, 14)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = tostring(title or "")
            tLbl.Font = Enum.Font.GothamBold
            tLbl.TextSize = 11
            tLbl.TextColor3 = THEME.Text
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.ZIndex = 8
            tLbl.Parent = box

            local vLbl = Instance.new("TextLabel")
            vLbl.Size = UDim2.new(1, 0, 0, 0)
            vLbl.Position = UDim2.new(0, 0, 0, 18)
            vLbl.AutomaticSize = Enum.AutomaticSize.Y
            vLbl.BackgroundTransparency = 1
            vLbl.Text = tostring(valueText or "")
            vLbl.Font = Enum.Font.Gotham
            vLbl.TextSize = 10
            vLbl.TextColor3 = THEME.SubText
            vLbl.TextWrapped = true
            vLbl.TextXAlignment = Enum.TextXAlignment.Left
            vLbl.ZIndex = 8
            vLbl.Parent = box

            local bdg = nil
            if badgeText and badgeText ~= "" then
                bdg = Instance.new("TextLabel")
                bdg.Size = UDim2.new(0, 76, 0, 18)
                bdg.Position = UDim2.new(1, -76, 0, -1)
                bdg.BackgroundColor3 = THEME.Accent
                bdg.BackgroundTransparency = 0.80
                bdg.Text = tostring(badgeText)
                bdg.Font = Enum.Font.GothamBold
                bdg.TextSize = 9
                bdg.TextColor3 = THEME.Accent2 or THEME.Accent
                bdg.ZIndex = 8
                bdg.Parent = box
                Util.corner(bdg, 6)
            end

            hookTheme(function()
                box.BackgroundColor3 = THEME.Card
                box.BackgroundTransparency = cardAlpha(false)
                st.Color = THEME.Border
                tLbl.TextColor3 = THEME.Text
                vLbl.TextColor3 = THEME.SubText
                if bdg then
                    bdg.BackgroundColor3 = THEME.Accent
                    bdg.TextColor3 = THEME.Accent2 or THEME.Accent
                end
            end)

            return box, function(newTitle, newVal, newBadge)
                if newTitle ~= nil then tLbl.Text = tostring(newTitle) end
                if newVal ~= nil then vLbl.Text = tostring(newVal) end
                if newBadge ~= nil and bdg then bdg.Text = tostring(newBadge) end
            end
        end

        function UI.addAccordion(parent, title, subtitle, defaultOpen)
            local isOpen = (defaultOpen ~= false)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 0, 0)
            box.AutomaticSize = Enum.AutomaticSize.Y
            box.BackgroundColor3 = THEME.Card
            box.BackgroundTransparency = cardAlpha(false)
            box.ClipsDescendants = true
            box.LayoutOrder = nextOrder(parent)
            box.ZIndex = 7
            box.Parent = parent
            Util.corner(box, 11)
            local st = Util.stroke(box, THEME.Border, 1.1, 0.25)

            local topAccent = Instance.new("Frame")
            topAccent.Size = UDim2.new(1, 20, 0, 2)
            topAccent.Position = UDim2.new(0, -10, 0, -7)
            topAccent.BackgroundColor3 = THEME.Accent
            topAccent.BorderSizePixel = 0
            topAccent.LayoutOrder = 0
            topAccent.ZIndex = 9
            topAccent.Parent = box

            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 5)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            lay.Parent = box
            Util.pad(box, 7, 10, 8, 10)

            local hdr = Instance.new("TextButton")
            hdr.Size = UDim2.new(1, 0, 0, 26)
            hdr.BackgroundTransparency = 1
            hdr.Text = ""
            hdr.AutoButtonColor = false
            hdr.LayoutOrder = 1
            hdr.ZIndex = 8
            hdr.Parent = box

            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, 3, 0, 15)
            bar.Position = UDim2.new(0, 0, 0.5, -7)
            bar.BackgroundColor3 = THEME.Accent
            bar.BorderSizePixel = 0
            bar.ZIndex = 9
            bar.Parent = hdr
            Util.corner(bar, 2)

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, -36, 0, 14)
            tLbl.Position = UDim2.new(0, 10, 0, 0)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = string.upper(tostring(title or ""))
            tLbl.Font = Enum.Font.GothamBold
            tLbl.TextSize = 10
            tLbl.TextColor3 = THEME.Text
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.ZIndex = 9
            tLbl.Parent = hdr

            local sLbl = Instance.new("TextLabel")
            sLbl.Size = UDim2.new(1, -36, 0, 11)
            sLbl.Position = UDim2.new(0, 10, 0, 14)
            sLbl.BackgroundTransparency = 1
            sLbl.Text = tostring(subtitle or "")
            sLbl.Font = Enum.Font.Gotham
            sLbl.TextSize = 9
            sLbl.TextColor3 = THEME.SubText
            sLbl.TextXAlignment = Enum.TextXAlignment.Left
            sLbl.TextTruncate = Enum.TextTruncate.AtEnd
            sLbl.ZIndex = 9
            sLbl.Parent = hdr

            local chev = Instance.new("TextLabel")
            chev.Size = UDim2.new(0, 20, 1, 0)
            chev.Position = UDim2.new(1, -20, 0, 0)
            chev.BackgroundTransparency = 1
            chev.Text = isOpen and "−" or "+"
            chev.Font = Enum.Font.GothamBold
            chev.TextSize = 14
            chev.TextColor3 = THEME.SubText
            chev.ZIndex = 9
            chev.Parent = hdr

            local body = Instance.new("Frame")
            body.Size = UDim2.new(1, 0, 0, 0)
            body.AutomaticSize = Enum.AutomaticSize.Y
            body.BackgroundTransparency = 1
            body.Visible = isOpen
            body.LayoutOrder = 2
            body.ZIndex = 7
            body.Parent = box
            local bLay = Instance.new("UIListLayout")
            bLay.Padding = UDim.new(0, 5)
            bLay.SortOrder = Enum.SortOrder.LayoutOrder
            bLay.Parent = body

            hdr.MouseEnter:Connect(function() Util.tween(chev, 0.12, { TextColor3 = THEME.Accent2 or THEME.Accent }) end)
            hdr.MouseLeave:Connect(function() Util.tween(chev, 0.12, { TextColor3 = THEME.SubText }) end)
            hdr.MouseButton1Click:Connect(function()
                sfx("click")
                isOpen = not isOpen
                body.Visible = isOpen
                chev.Text = isOpen and "−" or "+"
            end)

            hookTheme(function()
                box.BackgroundColor3 = THEME.Sidebar
                box.BackgroundTransparency = cardAlpha(false)
                st.Color = THEME.Border
                bar.BackgroundColor3 = THEME.Accent
                tLbl.TextColor3 = THEME.Text
                sLbl.TextColor3 = THEME.SubText
                chev.TextColor3 = THEME.SubText
            end)
            return body
        end

        function UI.createSubTabs(parent, names)
            local subWrap = Instance.new("Frame")
            subWrap.Size = UDim2.new(1, 0, 0, 32)
            subWrap.BackgroundTransparency = 1
            subWrap.LayoutOrder = nextOrder(parent)
            subWrap.ZIndex = 8
            subWrap.Parent = parent

            local barLine = Instance.new("Frame")
            barLine.Size = UDim2.new(1, 0, 0, 1)
            barLine.Position = UDim2.new(0, 0, 1, -1)
            barLine.BackgroundColor3 = THEME.Border
            barLine.BackgroundTransparency = 0.55
            barLine.BorderSizePixel = 0
            barLine.ZIndex = 7
            barLine.Parent = subWrap

            local bar = Instance.new("ScrollingFrame")
            bar.Size = UDim2.new(1, 0, 1, 0)
            bar.BackgroundTransparency = 1
            bar.BorderSizePixel = 0
            bar.ScrollBarThickness = 0
            bar.AutomaticCanvasSize = Enum.AutomaticSize.X
            bar.CanvasSize = UDim2.new(0, 0, 0, 0)
            bar.ZIndex = 8
            bar.Parent = subWrap

            local lay = Instance.new("UIListLayout")
            lay.FillDirection = Enum.FillDirection.Horizontal
            lay.Padding = UDim.new(0, 6)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            lay.VerticalAlignment = Enum.VerticalAlignment.Center
            lay.Parent = bar

            local holder = Instance.new("Frame")
            holder.Size = UDim2.new(1, 0, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.BackgroundTransparency = 1
            holder.LayoutOrder = nextOrder(parent)
            holder.ZIndex = 7
            holder.Parent = parent

            local subPages, btns = {}, {}
            local activeName = names[1]

            local function selectSub(name)
                activeName = name
                for n, pg in pairs(subPages) do
                    local isAct = (n == name)
                    pg.Visible = isAct
                    if isAct then
                        pg.Position = UDim2.new(0, 8, 0, 0)
                        Util.tween(pg, 0.18, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
                    end
                end
                for n, item in pairs(btns) do
                    local isAct = (n == name)
                    Util.tween(item.btn, 0.16, {
                        BackgroundTransparency = isAct and 0.78 or 1,
                        BackgroundColor3 = isAct and THEME.Accent or THEME.Card,
                        TextColor3 = isAct and THEME.Text or THEME.SubText
                    })
                    Util.tween(item.ul, 0.18, {
                        BackgroundColor3 = THEME.Accent2 or THEME.Accent,
                        BackgroundTransparency = isAct and 0 or 1,
                        Size = isAct and UDim2.new(1, -10, 0, 2) or UDim2.new(0, 0, 0, 2)
                    })
                end
            end

            for idx, n in ipairs(names) do
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, math.max(76, #n * 7 + 22), 1, -4)
                b.BackgroundColor3 = THEME.Card
                b.BackgroundTransparency = 1
                b.LayoutOrder = idx
                b.Text = n
                b.Font = Enum.Font.GothamSemibold
                b.TextSize = 11
                b.TextColor3 = THEME.SubText
                b.AutoButtonColor = false
                b.ZIndex = 9
                b.Parent = bar
                Util.corner(b, 7)

                local ul = Instance.new("Frame")
                ul.Size = UDim2.new(0, 0, 0, 2)
                ul.Position = UDim2.new(0, 5, 1, -2)
                ul.BackgroundColor3 = THEME.Accent2 or THEME.Accent
                ul.BackgroundTransparency = 1
                ul.BorderSizePixel = 0
                ul.ZIndex = 10
                ul.Parent = b
                Util.corner(ul, 1)

                b.MouseButton1Click:Connect(function()
                    sfx("click")
                    selectSub(n)
                end)
                btns[n] = { btn = b, ul = ul }

                local pg = Instance.new("Frame")
                pg.Size = UDim2.new(1, 0, 0, 0)
                pg.AutomaticSize = Enum.AutomaticSize.Y
                pg.BackgroundTransparency = 1
                pg.Visible = false
                pg.ZIndex = 7
                pg.Parent = holder
                local pl = Instance.new("UIListLayout")
                pl.Padding = UDim.new(0, 6)
                pl.SortOrder = Enum.SortOrder.LayoutOrder
                pl.Parent = pg
                subPages[n] = pg
            end

            hookTheme(function()
                barLine.BackgroundColor3 = THEME.Border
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
            wrap.LayoutOrder = nextOrder(parent)
            wrap.ZIndex = 7
            wrap.Parent = parent

            local g = Instance.new("UIGridLayout")
            g.CellSize = UDim2.new(0.5, -4, 0, math.min(54, cellHeight or 46))
            g.CellPadding = UDim2.new(0, 8, 0, 8)
            g.SortOrder = Enum.SortOrder.LayoutOrder
            g.Parent = wrap
            return wrap
        end

        function UI.addGridCard(gridParent, title, subtitle, badgeText, isActive, callback)
            local activeState = isActive == true
            local c = Instance.new("TextButton")
            c.BackgroundColor3 = THEME.Card
            c.BackgroundTransparency = activeState and cardAlpha(true) or cardAlpha(false)
            c.Text = ""
            c.AutoButtonColor = false
            c.ZIndex = 7
            c.Parent = gridParent
            Util.corner(c, 8)
            local st = Util.stroke(c, activeState and THEME.Accent or THEME.Border, 1, activeState and 0.14 or 0.52)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -64, 0, 15)
            t.Position = UDim2.new(0, 10, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = tostring(title or "")
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 10
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextTruncate = Enum.TextTruncate.AtEnd
            t.ZIndex = 8
            t.Parent = c

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -18, 0, 12)
            s.Position = UDim2.new(0, 10, 0, 24)
            s.BackgroundTransparency = 1
            s.Text = tostring(subtitle or "")
            s.Font = Enum.Font.Gotham
            s.TextSize = 9
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.TextTruncate = Enum.TextTruncate.AtEnd
            s.ZIndex = 8
            s.Parent = c

            local bdg = nil
            if badgeText and badgeText ~= "" then
                bdg = Instance.new("TextLabel")
                bdg.Size = UDim2.new(0, 50, 0, 16)
                bdg.Position = UDim2.new(1, -56, 0, 6)
                bdg.BackgroundColor3 = THEME.Accent
                bdg.BackgroundTransparency = activeState and 0.12 or 0.82
                bdg.Text = badgeText
                bdg.Font = Enum.Font.GothamBold
                bdg.TextSize = 8
                bdg.TextColor3 = activeState and contrastInk(THEME.Accent) or (THEME.Accent2 or THEME.Accent)
                bdg.ZIndex = 8
                bdg.Parent = c
                Util.corner(bdg, 5)
            end

            c.MouseEnter:Connect(function()
                Util.tween(st, 0.12, { Color = THEME.Accent, Transparency = 0.2 })
                Util.tween(c, 0.12, { BackgroundTransparency = cardAlpha(true) })
            end)
            c.MouseLeave:Connect(function()
                Util.tween(st, 0.14, { Color = activeState and THEME.Accent or THEME.Border, Transparency = activeState and 0.14 or 0.52 })
                Util.tween(c, 0.14, { BackgroundTransparency = activeState and cardAlpha(true) or cardAlpha(false) })
            end)
            c.MouseButton1Click:Connect(function()
                sfx("click")
                if callback then callback() end
            end)

            hookTheme(function()
                c.BackgroundColor3 = THEME.Card
                c.BackgroundTransparency = activeState and cardAlpha(true) or cardAlpha(false)
                st.Color = activeState and THEME.Accent or THEME.Border
                t.TextColor3 = THEME.Text
                s.TextColor3 = THEME.SubText
                if bdg then
                    bdg.BackgroundColor3 = THEME.Accent
                    bdg.TextColor3 = activeState and contrastInk(THEME.Accent) or (THEME.Accent2 or THEME.Accent)
                end
            end)
            return c
        end

        function UI.addToggle(parent, title, subtitle, defaultVal, callback, opts)
            local isPrem = opts and opts.premium
            local state = defaultVal == true

            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 38)
            row.BackgroundColor3 = THEME.Card
            row.BackgroundTransparency = cardAlpha(false)
            row.LayoutOrder = nextOrder(parent)
            row.Text = ""
            row.AutoButtonColor = false
            row.ZIndex = 7
            row.Parent = parent
            Util.corner(row, 8)
            local st = Util.stroke(row, state and THEME.Accent or THEME.Border, 1, state and 0.28 or 0.55)

            local stateDot = Instance.new("Frame")
            stateDot.Size = UDim2.new(0, 6, 0, 6)
            stateDot.Position = UDim2.new(0, 10, 0, 10)
            stateDot.BackgroundColor3 = state and (THEME.Success or THEME.Accent) or THEME.SubText
            stateDot.BackgroundTransparency = state and 0 or 0.5
            stateDot.BorderSizePixel = 0
            stateDot.ZIndex = 8
            stateDot.Parent = row
            Util.corner(stateDot, 3)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -74, 0, 14)
            t.Position = UDim2.new(0, 22, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = isPrem and (title .. "  [VIP]") or title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 10
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextTruncate = Enum.TextTruncate.AtEnd
            t.ZIndex = 8
            t.Parent = row

            local sub = Instance.new("TextLabel")
            sub.Size = UDim2.new(1, -74, 0, 11)
            sub.Position = UDim2.new(0, 22, 0, 21)
            sub.BackgroundTransparency = 1
            sub.Text = subtitle or ""
            sub.Font = Enum.Font.Gotham
            sub.TextSize = 9
            sub.TextColor3 = THEME.SubText
            sub.TextXAlignment = Enum.TextXAlignment.Left
            sub.TextTruncate = Enum.TextTruncate.AtEnd
            sub.ZIndex = 8
            sub.Parent = row

            local track = Instance.new("Frame")
            track.Size = UDim2.new(0, 34, 0, 18)
            track.Position = UDim2.new(1, -44, 0.5, -9)
            track.BackgroundColor3 = state and THEME.Accent or THEME.Input
            track.BackgroundTransparency = state and 0.05 or 0.15
            track.BorderSizePixel = 0
            track.ZIndex = 8
            track.Parent = row
            Util.corner(track, 9)
            local trackSt = Util.stroke(track, state and THEME.Accent or THEME.Border, 1, 0.45)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 12, 0, 12)
            knob.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
            knob.BackgroundColor3 = state and contrastInk(THEME.Accent) or THEME.Text
            knob.BorderSizePixel = 0
            knob.ZIndex = 9
            knob.Parent = track
            Util.corner(knob, 6)

            local function render()
                Util.tween(track, 0.16, { BackgroundColor3 = state and THEME.Accent or THEME.Input })
                trackSt.Color = state and THEME.Accent or THEME.Border
                Util.tween(knob, 0.18, {
                    Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
                    BackgroundColor3 = state and contrastInk(THEME.Accent) or THEME.SubText
                }, Enum.EasingStyle.Quint)
                Util.tween(st, 0.16, { Color = state and THEME.Accent or THEME.Border, Transparency = state and 0.25 or 0.55 })
                stateDot.BackgroundColor3 = state and (THEME.Success or THEME.Accent) or THEME.SubText
                stateDot.BackgroundTransparency = state and 0 or 0.55
            end

            row.MouseEnter:Connect(function() Util.tween(row, 0.12, { BackgroundTransparency = cardAlpha(true) }) end)
            row.MouseLeave:Connect(function() Util.tween(row, 0.12, { BackgroundTransparency = cardAlpha(false) }) end)
            row.MouseButton1Click:Connect(function()
                if isPrem and not hasPremium() then
                    sfx("error")
                    notify("Recurso VIP", "Faca upgrade para liberar " .. title .. ".", "warn")
                    return
                end
                sfx("toggle")
                state = not state
                render()
                if callback then callback(state) end
            end)

            hookTheme(function()
                row.BackgroundColor3 = THEME.Card
                row.BackgroundTransparency = cardAlpha(false)
                t.TextColor3 = THEME.Text
                sub.TextColor3 = THEME.SubText
                render()
            end)
            return row, function(v) state = v == true render() end
        end

        function UI.addSlider(parent, title, minV, maxV, defV, step, suffix, callback, opts)
            local isPrem = opts and opts.premium
            local val = defV or minV
            step = step or 1
            suffix = suffix or ""

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 42)
            card.BackgroundColor3 = THEME.Card
            card.BackgroundTransparency = cardAlpha(false)
            card.LayoutOrder = nextOrder(parent)
            card.ZIndex = 7
            card.Parent = parent
            Util.corner(card, 8)
            local st = Util.stroke(card, THEME.Border, 1, 0.55)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -80, 0, 14)
            lbl.Position = UDim2.new(0, 11, 0, 6)
            lbl.BackgroundTransparency = 1
            lbl.Text = isPrem and (title .. "  [VIP]") or title
            lbl.Font = Enum.Font.GothamSemibold
            lbl.TextSize = 10
            lbl.TextColor3 = THEME.Text
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.ZIndex = 8
            lbl.Parent = card

            local valL = Instance.new("TextLabel")
            valL.Size = UDim2.new(0, 66, 0, 14)
            valL.Position = UDim2.new(1, -76, 0, 6)
            valL.BackgroundTransparency = 1
            valL.Text = tostring(val) .. suffix
            valL.Font = Enum.Font.GothamBold
            valL.TextSize = 10
            valL.TextColor3 = THEME.Accent2 or THEME.Accent
            valL.TextXAlignment = Enum.TextXAlignment.Right
            valL.ZIndex = 8
            valL.Parent = card

            local bar = Instance.new("TextButton")
            bar.Size = UDim2.new(1, -22, 0, 14)
            bar.Position = UDim2.new(0, 11, 0, 23)
            bar.BackgroundTransparency = 1
            bar.Text = ""
            bar.AutoButtonColor = false
            bar.ZIndex = 8
            bar.Parent = card

            local bgLine = Instance.new("Frame")
            bgLine.Size = UDim2.new(1, 0, 0, 4)
            bgLine.Position = UDim2.new(0, 0, 0.5, -2)
            bgLine.BackgroundColor3 = THEME.Input
            bgLine.BorderSizePixel = 0
            bgLine.ZIndex = 8
            bgLine.Parent = bar
            Util.corner(bgLine, 2)

            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(math.clamp((val - minV) / math.max(0.0001, maxV - minV), 0, 1), 0, 1, 0)
            fill.BackgroundColor3 = THEME.Accent
            fill.BorderSizePixel = 0
            fill.ZIndex = 9
            fill.Parent = bgLine
            Util.corner(fill, 2)

            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 11, 0, 11)
            dot.Position = UDim2.new(1, -5, 0.5, -5)
            dot.BackgroundColor3 = Color3.fromRGB(248, 247, 255)
            dot.BorderSizePixel = 0
            dot.ZIndex = 10
            dot.Parent = fill
            Util.corner(dot, 6)
            Util.stroke(dot, THEME.Accent, 1.5, 0.1)

            local dragging = false
            local function updateFromX(x)
                local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
                local raw = minV + rel * (maxV - minV)
                local snapped = math.floor(raw / step + 0.5) * step
                snapped = math.clamp(math.floor(snapped * 100 + 0.5) / 100, minV, maxV)
                if snapped ~= val then
                    val = snapped
                    valL.Text = tostring(val) .. suffix
                    fill.Size = UDim2.new(math.clamp((val - minV) / math.max(0.0001, maxV - minV), 0, 1), 0, 1, 0)
                    if callback then callback(val) end
                end
            end

            bar.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    if isPrem and not hasPremium() then
                        sfx("error")
                        notify("Recurso VIP", "Faca upgrade para alterar " .. title .. ".", "warn")
                        return
                    end
                    dragging = true
                    updateFromX(inp.Position.X)
                end
            end)
            local c1 = Util.Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    updateFromX(inp.Position.X)
                end
            end)
            local c2 = Util.Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
            table.insert(cleanups, function()
                pcall(function() c1:Disconnect() end)
                pcall(function() c2:Disconnect() end)
            end)

            hookTheme(function()
                card.BackgroundColor3 = THEME.Card
                card.BackgroundTransparency = cardAlpha(false)
                st.Color = THEME.Border
                lbl.TextColor3 = THEME.Text
                valL.TextColor3 = THEME.Accent2 or THEME.Accent
                bgLine.BackgroundColor3 = THEME.Input
                fill.BackgroundColor3 = THEME.Accent
            end)
            return card, function(newV)
                val = math.clamp(tonumber(newV) or val, minV, maxV)
                valL.Text = tostring(val) .. suffix
                fill.Size = UDim2.new(math.clamp((val - minV) / math.max(0.0001, maxV - minV), 0, 1), 0, 1, 0)
            end
        end

        function UI.addActionCard(parent, title, subtitle, btnLabel, callback, opts)
            local isPrem = opts and opts.premium
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 38)
            row.BackgroundColor3 = THEME.Card
            row.BackgroundTransparency = cardAlpha(false)
            row.LayoutOrder = nextOrder(parent)
            row.Text = ""
            row.AutoButtonColor = false
            row.ZIndex = 7
            row.Parent = parent
            Util.corner(row, 8)
            local st = Util.stroke(row, THEME.Border, 1, 0.55)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -98, 0, 14)
            t.Position = UDim2.new(0, 11, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = isPrem and (title .. "  [VIP]") or title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 10
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextTruncate = Enum.TextTruncate.AtEnd
            t.ZIndex = 8
            t.Parent = row

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -98, 0, 11)
            s.Position = UDim2.new(0, 11, 0, 21)
            s.BackgroundTransparency = 1
            s.Text = subtitle or ""
            s.Font = Enum.Font.Gotham
            s.TextSize = 9
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.TextTruncate = Enum.TextTruncate.AtEnd
            s.ZIndex = 8
            s.Parent = row

            local badge = Instance.new("TextLabel")
            badge.Size = UDim2.new(0, 78, 0, 22)
            badge.Position = UDim2.new(1, -86, 0.5, -11)
            badge.BackgroundColor3 = THEME.Input
            badge.BackgroundTransparency = 0.08
            badge.Text = btnLabel or "Executar"
            badge.Font = Enum.Font.GothamBold
            badge.TextSize = 9
            badge.TextColor3 = THEME.Text
            badge.ZIndex = 8
            badge.Parent = row
            Util.corner(badge, 6)
            local bdgSt = Util.stroke(badge, THEME.Border, 1, 0.4)

            row.MouseEnter:Connect(function()
                Util.tween(row, 0.12, { BackgroundTransparency = cardAlpha(true) })
                Util.tween(st, 0.12, { Color = THEME.Accent, Transparency = 0.25 })
                Util.tween(badge, 0.12, { BackgroundColor3 = THEME.Accent, TextColor3 = contrastInk(THEME.Accent) })
            end)
            row.MouseLeave:Connect(function()
                Util.tween(row, 0.14, { BackgroundTransparency = cardAlpha(false) })
                Util.tween(st, 0.14, { Color = THEME.Border, Transparency = 0.55 })
                Util.tween(badge, 0.14, { BackgroundColor3 = THEME.Input, TextColor3 = THEME.Text })
            end)
            row.MouseButton1Click:Connect(function()
                if isPrem and not hasPremium() then
                    sfx("error")
                    notify("Recurso VIP", "Faca upgrade para usar " .. title .. ".", "warn")
                    return
                end
                sfx("click")
                if callback then callback(t, s, badge) end
            end)

            hookTheme(function()
                row.BackgroundColor3 = THEME.Card
                row.BackgroundTransparency = cardAlpha(false)
                st.Color = THEME.Border
                t.TextColor3 = THEME.Text
                s.TextColor3 = THEME.SubText
                badge.BackgroundColor3 = THEME.Input
                badge.TextColor3 = THEME.Text
                bdgSt.Color = THEME.Border
            end)
            return row, badge
        end

        function UI.addInput(parent, placeholder, multiLine)
            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, multiLine and 78 or 32)
            box.BackgroundColor3 = THEME.Input
            box.BackgroundTransparency = 0.16
            box.LayoutOrder = nextOrder(parent)
            box.PlaceholderText = placeholder or ""
            box.Text = ""
            box.Font = multiLine and Enum.Font.Code or Enum.Font.Gotham
            box.TextSize = 10
            box.TextColor3 = THEME.Text
            box.PlaceholderColor3 = THEME.SubText
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.TextYAlignment = multiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
            box.MultiLine = multiLine == true
            box.TextWrapped = multiLine == true
            box.ClearTextOnFocus = false
            box.ZIndex = 8
            box.Parent = parent
            Util.corner(box, 7)
            local st = Util.stroke(box, THEME.Border, 1, 0.42)
            Util.pad(box, multiLine and 7 or 0, 10, multiLine and 7 or 0, 10)

            box.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent, Transparency = 0.1 }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = THEME.Border, Transparency = 0.42 }) end)

            hookTheme(function()
                box.BackgroundColor3 = THEME.Input
                box.TextColor3 = THEME.Text
                box.PlaceholderColor3 = THEME.SubText
                st.Color = THEME.Border
            end)
            return box
        end

        return UI
    end

    return Components
end