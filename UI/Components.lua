-- TempoHub v3.1 // Pro Obsidian Glass UI Kit (Compacto, Translucido, Bordas 1px, Zero Emoji)
return function(Util)
    local Components = {}

    function Components.create(THEME, hookTheme, hasPremium, notify, playSfxFn)
        local UI = {}
        local orderMap = setmetatable({}, { __mode = "k" })
        local function nextOrder(parent)
            local n = (orderMap[parent] or 0) + 1
            orderMap[parent] = n
            return n
        end
        local function sfx(k)
            if playSfxFn then playSfxFn(k) end
        end

        function UI.addAccordion(parent, title, subtitle, defaultOpen)
            local isOpen = (defaultOpen ~= false)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 0, 0)
            box.AutomaticSize = Enum.AutomaticSize.Y
            box.BackgroundColor3 = Color3.fromRGB(13, 15, 22)
            box.BackgroundTransparency = 0.26
            box.LayoutOrder = nextOrder(parent)
            box.ZIndex = 7
            box.Parent = parent
            Util.corner(box, 7)
            local st = Util.stroke(box, THEME.Border, 1, 0.58)

            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 4)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            lay.Parent = box
            Util.pad(box, 5, 8, 7, 8)

            local hdr = Instance.new("TextButton")
            hdr.Size = UDim2.new(1, 0, 0, 24)
            hdr.BackgroundTransparency = 1
            hdr.Text = ""
            hdr.AutoButtonColor = false
            hdr.LayoutOrder = 1
            hdr.ZIndex = 8
            hdr.Parent = box

            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, 2, 0, 14)
            bar.Position = UDim2.new(0, 1, 0.5, -7)
            bar.BackgroundColor3 = THEME.Accent
            bar.BorderSizePixel = 0
            bar.ZIndex = 9
            bar.Parent = hdr
            Util.corner(bar, 1)

            local tLbl = Instance.new("TextLabel")
            tLbl.Size = UDim2.new(1, -34, 0, 14)
            tLbl.Position = UDim2.new(0, 9, 0, 0)
            tLbl.BackgroundTransparency = 1
            tLbl.Text = string.upper(tostring(title or ""))
            tLbl.Font = Enum.Font.GothamBold
            tLbl.TextSize = 10
            tLbl.TextColor3 = THEME.Text
            tLbl.TextXAlignment = Enum.TextXAlignment.Left
            tLbl.ZIndex = 9
            tLbl.Parent = hdr

            local sLbl = Instance.new("TextLabel")
            sLbl.Size = UDim2.new(1, -34, 0, 11)
            sLbl.Position = UDim2.new(0, 9, 0, 13)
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
            chev.Text = isOpen and "-" or "+"
            chev.Font = Enum.Font.GothamBold
            chev.TextSize = 13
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
            bLay.Padding = UDim.new(0, 4)
            bLay.SortOrder = Enum.SortOrder.LayoutOrder
            bLay.Parent = body

            hdr.MouseEnter:Connect(function() Util.tween(chev, 0.12, { TextColor3 = THEME.Accent }) end)
            hdr.MouseLeave:Connect(function() Util.tween(chev, 0.12, { TextColor3 = THEME.SubText }) end)
            hdr.MouseButton1Click:Connect(function()
                sfx("click")
                isOpen = not isOpen
                body.Visible = isOpen
                chev.Text = isOpen and "-" or "+"
            end)

            hookTheme(function()
                box.BackgroundColor3 = THEME.Sidebar
                st.Color = THEME.Border
                bar.BackgroundColor3 = THEME.Accent
            end)
            return body
        end

        function UI.addSection(parent, title)
            local wrap = Instance.new("Frame")
            wrap.Size = UDim2.new(1, 0, 0, 20)
            wrap.BackgroundTransparency = 1
            wrap.LayoutOrder = nextOrder(parent)
            wrap.ZIndex = 7
            wrap.Parent = parent

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -6, 0, 14)
            lbl.Position = UDim2.new(0, 2, 0, 2)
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
            line.BackgroundTransparency = 0.62
            line.BorderSizePixel = 0
            line.ZIndex = 7
            line.Parent = wrap

            hookTheme(function()
                line.BackgroundColor3 = THEME.Border
            end)
            return wrap
        end

        -- Sub-abas estilo Underline Profissional (barLine fora do UIListLayout!)
        function UI.createSubTabs(parent, names)
            local subWrap = Instance.new("Frame")
            subWrap.Size = UDim2.new(1, 0, 0, 30)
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
                    Util.tween(item.btn, 0.16, { TextColor3 = isAct and THEME.Text or THEME.SubText })
                    Util.tween(item.ul, 0.18, {
                        BackgroundColor3 = THEME.Accent,
                        BackgroundTransparency = isAct and 0 or 1,
                        Size = isAct and UDim2.new(1, -6, 0, 2) or UDim2.new(0, 0, 0, 2)
                    })
                end
            end

            for idx, n in ipairs(names) do
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(0, math.max(72, #n * 7 + 18), 1, -2)
                b.BackgroundTransparency = 1
                b.LayoutOrder = idx
                b.Text = n
                b.Font = Enum.Font.GothamSemibold
                b.TextSize = 11
                b.TextColor3 = THEME.SubText
                b.AutoButtonColor = false
                b.ZIndex = 9
                b.Parent = bar

                local ul = Instance.new("Frame")
                ul.Size = UDim2.new(0, 0, 0, 2)
                ul.Position = UDim2.new(0, 3, 1, -2)
                ul.BackgroundColor3 = THEME.Accent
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
                pl.Padding = UDim.new(0, 5)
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
            g.CellSize = UDim2.new(0.5, -3, 0, math.min(48, cellHeight or 44))
            g.CellPadding = UDim2.new(0, 6, 0, 6)
            g.SortOrder = Enum.SortOrder.LayoutOrder
            g.Parent = wrap
            return wrap
        end

        function UI.addGridCard(gridParent, title, subtitle, badgeText, isActive, callback)
            local c = Instance.new("TextButton")
            c.BackgroundColor3 = THEME.Card
            c.BackgroundTransparency = isActive and 0.34 or 0.56
            c.Text = ""
            c.AutoButtonColor = false
            c.ZIndex = 7
            c.Parent = gridParent
            Util.corner(c, 6)
            local st = Util.stroke(c, isActive and THEME.Accent or THEME.Border, 1, isActive and 0.15 or 0.58)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -60, 0, 15)
            t.Position = UDim2.new(0, 9, 0, 6)
            t.BackgroundTransparency = 1
            t.Text = title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 10
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextTruncate = Enum.TextTruncate.AtEnd
            t.ZIndex = 8
            t.Parent = c

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -18, 0, 12)
            s.Position = UDim2.new(0, 9, 0, 23)
            s.BackgroundTransparency = 1
            s.Text = subtitle or ""
            s.Font = Enum.Font.Gotham
            s.TextSize = 9
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.TextTruncate = Enum.TextTruncate.AtEnd
            s.ZIndex = 8
            s.Parent = c

            if badgeText and badgeText ~= "" then
                local bdg = Instance.new("TextLabel")
                bdg.Size = UDim2.new(0, 48, 0, 15)
                bdg.Position = UDim2.new(1, -54, 0, 6)
                bdg.BackgroundColor3 = THEME.Accent
                bdg.BackgroundTransparency = isActive and 0.18 or 0.84
                bdg.Text = badgeText
                bdg.Font = Enum.Font.GothamBold
                bdg.TextSize = 8
                bdg.TextColor3 = isActive and Color3.fromRGB(12, 14, 20) or THEME.Accent
                bdg.ZIndex = 8
                bdg.Parent = c
                Util.corner(bdg, 4)
            end

            c.MouseEnter:Connect(function()
                Util.tween(st, 0.12, { Color = THEME.Accent, Transparency = 0.25 })
                Util.tween(c, 0.12, { BackgroundTransparency = 0.34 })
            end)
            c.MouseLeave:Connect(function()
                Util.tween(st, 0.14, { Color = isActive and THEME.Accent or THEME.Border, Transparency = isActive and 0.15 or 0.58 })
                Util.tween(c, 0.14, { BackgroundTransparency = isActive and 0.34 or 0.56 })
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

        -- Toggle Minimalista 34px com Micro-Switch
        function UI.addToggle(parent, title, subtitle, defaultVal, callback, opts)
            local isPrem = opts and opts.premium
            local state = defaultVal == true

            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 34)
            row.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
            row.BackgroundTransparency = 0.28
            row.LayoutOrder = nextOrder(parent)
            row.Text = ""
            row.AutoButtonColor = false
            row.ZIndex = 7
            row.Parent = parent
            Util.corner(row, 6)
            local st = Util.stroke(row, state and THEME.Accent or THEME.Border, 1, state and 0.42 or 0.72)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -62, 0, 14)
            t.Position = UDim2.new(0, 10, 0, 4)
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
            sub.Size = UDim2.new(1, -62, 0, 11)
            sub.Position = UDim2.new(0, 10, 0, 19)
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
            track.Size = UDim2.new(0, 32, 0, 16)
            track.Position = UDim2.new(1, -42, 0.5, -8)
            track.BackgroundColor3 = state and THEME.Accent or THEME.Input
            track.BackgroundTransparency = state and 0.1 or 0.2
            track.BorderSizePixel = 0
            track.ZIndex = 8
            track.Parent = row
            Util.corner(track, 8)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 12, 0, 12)
            knob.Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
            knob.BackgroundColor3 = Color3.fromRGB(246, 248, 255)
            knob.BorderSizePixel = 0
            knob.ZIndex = 9
            knob.Parent = track
            Util.corner(knob, 6)

            local function render()
                Util.tween(track, 0.16, { BackgroundColor3 = state and THEME.Accent or THEME.Input })
                Util.tween(knob, 0.18, { Position = state and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6) }, Enum.EasingStyle.Quint)
                Util.tween(st, 0.16, { Color = state and THEME.Accent or THEME.Border, Transparency = state and 0.38 or 0.65 })
            end

            row.MouseEnter:Connect(function() Util.tween(row, 0.12, { BackgroundTransparency = 0.14 }) end)
            row.MouseLeave:Connect(function() Util.tween(row, 0.12, { BackgroundTransparency = 0.28 }) end)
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
                render()
            end)
            return row, function(v) state = v == true render() end
        end

        -- Slider Fino 40px
        function UI.addSlider(parent, title, minV, maxV, defV, step, suffix, callback, opts)
            local isPrem = opts and opts.premium
            local val = defV or minV
            step = step or 1
            suffix = suffix or ""

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, 0, 0, 40)
            card.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
            card.BackgroundTransparency = 0.28
            card.LayoutOrder = nextOrder(parent)
            card.ZIndex = 7
            card.Parent = parent
            Util.corner(card, 6)
            local st = Util.stroke(card, THEME.Border, 1, 0.72)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -76, 0, 14)
            lbl.Position = UDim2.new(0, 10, 0, 5)
            lbl.BackgroundTransparency = 1
            lbl.Text = isPrem and (title .. "  [VIP]") or title
            lbl.Font = Enum.Font.GothamSemibold
            lbl.TextSize = 10
            lbl.TextColor3 = THEME.Text
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.ZIndex = 8
            lbl.Parent = card

            local valL = Instance.new("TextLabel")
            valL.Size = UDim2.new(0, 64, 0, 14)
            valL.Position = UDim2.new(1, -72, 0, 5)
            valL.BackgroundTransparency = 1
            valL.Text = tostring(val) .. suffix
            valL.Font = Enum.Font.GothamBold
            valL.TextSize = 10
            valL.TextColor3 = THEME.Accent
            valL.TextXAlignment = Enum.TextXAlignment.Right
            valL.ZIndex = 8
            valL.Parent = card

            local bar = Instance.new("TextButton")
            bar.Size = UDim2.new(1, -20, 0, 12)
            bar.Position = UDim2.new(0, 10, 0, 22)
            bar.BackgroundTransparency = 1
            bar.Text = ""
            bar.AutoButtonColor = false
            bar.ZIndex = 8
            bar.Parent = card

            local bgLine = Instance.new("Frame")
            bgLine.Size = UDim2.new(1, 0, 0, 3)
            bgLine.Position = UDim2.new(0, 0, 0.5, -1)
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
            dot.Size = UDim2.new(0, 10, 0, 10)
            dot.Position = UDim2.new(1, -5, 0.5, -5)
            dot.BackgroundColor3 = Color3.fromRGB(246, 248, 255)
            dot.BorderSizePixel = 0
            dot.ZIndex = 10
            dot.Parent = fill
            Util.corner(dot, 5)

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
            Util.Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    updateFromX(inp.Position.X)
                end
            end)
            Util.Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)

            hookTheme(function()
                card.BackgroundColor3 = THEME.Card
                st.Color = THEME.Border
                valL.TextColor3 = THEME.Accent
                fill.BackgroundColor3 = THEME.Accent
            end)
            return card
        end

        -- Action Row Minimalista 36px (pill fosca limpa, sem caixas laranjas repetitivas)
        function UI.addActionCard(parent, title, subtitle, btnLabel, callback, opts)
            local isPrem = opts and opts.premium
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 36)
            row.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
            row.BackgroundTransparency = 0.28
            row.LayoutOrder = nextOrder(parent)
            row.Text = ""
            row.AutoButtonColor = false
            row.ZIndex = 7
            row.Parent = parent
            Util.corner(row, 6)
            local st = Util.stroke(row, THEME.Border, 1, 0.72)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -92, 0, 14)
            t.Position = UDim2.new(0, 10, 0, 4)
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
            s.Size = UDim2.new(1, -92, 0, 11)
            s.Position = UDim2.new(0, 10, 0, 19)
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
            badge.Size = UDim2.new(0, 72, 0, 20)
            badge.Position = UDim2.new(1, -80, 0.5, -10)
            badge.BackgroundColor3 = Color3.fromRGB(28, 32, 44)
            badge.BackgroundTransparency = 0.12
            badge.Text = btnLabel or "Executar"
            badge.Font = Enum.Font.GothamBold
            badge.TextSize = 9
            badge.TextColor3 = THEME.Text
            badge.ZIndex = 8
            badge.Parent = row
            Util.corner(badge, 5)

            row.MouseEnter:Connect(function()
                Util.tween(row, 0.12, { BackgroundTransparency = 0.14 })
                Util.tween(st, 0.12, { Color = THEME.Accent, Transparency = 0.45 })
                Util.tween(badge, 0.12, { BackgroundColor3 = THEME.Accent, BackgroundTransparency = 0.08, TextColor3 = Color3.fromRGB(12, 14, 20) })
            end)
            row.MouseLeave:Connect(function()
                Util.tween(row, 0.14, { BackgroundTransparency = 0.28 })
                Util.tween(st, 0.14, { Color = THEME.Border, Transparency = 0.72 })
                Util.tween(badge, 0.14, { BackgroundColor3 = Color3.fromRGB(28, 32, 44), BackgroundTransparency = 0.12, TextColor3 = THEME.Text })
            end)
            row.MouseButton1Click:Connect(function()
                if isPrem and not hasPremium() then
                    sfx("error")
                    notify("Recurso VIP", "Faca upgrade para usar " .. title .. ".", "warn")
                    return
                end
                sfx("click")
                if callback then callback() end
            end)

            hookTheme(function()
                st.Color = THEME.Border
            end)
            return row
        end

        function UI.addInput(parent, placeholder, multiLine)
            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, 0, 0, multiLine and 68 or 30)
            box.BackgroundColor3 = Color3.fromRGB(14, 16, 23)
            box.BackgroundTransparency = 0.18
            box.LayoutOrder = nextOrder(parent)
            box.PlaceholderText = placeholder or ""
            box.Text = ""
            box.Font = Enum.Font.Gotham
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
            Util.corner(box, 6)
            local st = Util.stroke(box, THEME.Border, 1, 0.45)
            Util.pad(box, multiLine and 6 or 0, 9, multiLine and 6 or 0, 9)

            box.Focused:Connect(function() Util.tween(st, 0.14, { Color = THEME.Accent, Transparency = 0.15 }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.14, { Color = THEME.Border, Transparency = 0.45 }) end)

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
