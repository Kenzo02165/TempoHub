return function(Util)
    local Watermark = {}

    function Watermark.create(screenGui, THEME, account, universal, isAliveFn, isStreamerFn)
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 450, 0, 28)
        pill.Position = UDim2.new(0.5, -225, 0, 10)
        pill.BackgroundColor3 = THEME.Bg
        pill.BackgroundTransparency = 0.22
        pill.Active = true
        pill.ZIndex = 50
        pill.Parent = screenGui
        Util.corner(pill, 7)
        local st = Util.stroke(pill, THEME.Border, 1.3)

        local accentDot = Instance.new("Frame")
        accentDot.Size = UDim2.new(0, 6, 0, 6)
        accentDot.Position = UDim2.new(0, 10, 0.5, -3)
        accentDot.BackgroundColor3 = THEME.Accent
        accentDot.BorderSizePixel = 0
        accentDot.ZIndex = 51
        accentDot.Parent = pill
        Util.corner(accentDot, 3)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -26, 1, 0)
        lbl.Position = UDim2.new(0, 22, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "VELYCH  •  60 FPS  •  0 ms"
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 11
        lbl.TextColor3 = THEME.Text
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 51
        lbl.Parent = pill

        -- Arrastável
        local dragConns = {}
        do
            local dragging, dragStart, startPos
            pill.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    dragStart = inp.Position
                    startPos = pill.Position
                end
            end)
            table.insert(dragConns, Util.Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    local d = inp.Position - dragStart
                    pill.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                end
            end))
            table.insert(dragConns, Util.Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))
        end

        local sessionStart = os.clock()
        local function fmtSession(sec)
            sec = math.max(0, math.floor(sec))
            local h = math.floor(sec / 3600)
            local m = math.floor((sec % 3600) / 60)
            local s = sec % 60
            if h > 0 then
                return string.format("%02dh%02dm", h, m)
            end
            return string.format("%02d:%02d", m, s)
        end

        local frames, lastTick, fps = 0, os.clock(), 60
        local rsConn = Util.Services.RunService.RenderStepped:Connect(function()
            frames = frames + 1
            local now = os.clock()
            if now - lastTick >= 0.5 then
                fps = math.floor((frames / (now - lastTick)) + 0.5)
                frames = 0
                lastTick = now
            end
        end)

        task.spawn(function()
            local stats = game:GetService("Stats")
            while isAliveFn() and pill.Parent do
                local ping = 0
                pcall(function()
                    local net = stats and stats.Network and stats.Network.ServerStatsItem
                    local dp = net and net["Data Ping"]
                    if dp then ping = math.floor(dp:GetValue() + 0.5) end
                end)

                local flags = {}
                if universal.autoClick then table.insert(flags, "AutoClick") end
                if universal.fly then table.insert(flags, "Fly") end
                if universal.noclip then table.insert(flags, "Noclip") end
                if universal.playerEsp then table.insert(flags, "ESP") end
                local activeStr = (#flags > 0) and ("  •  " .. table.concat(flags, " / ")) or ""

                local displayUser = (isStreamerFn and isStreamerFn()) and "STREAMER" or account.username
                local sessStr = fmtSession(os.clock() - sessionStart)
                lbl.Text = string.format("VELYCH [%s]  •  %s  •  %d FPS  •  %d ms%s", displayUser, sessStr, fps, ping, activeStr)
                task.wait(0.5)
            end
            if rsConn then rsConn:Disconnect() end
        end)

        return {
            frame = pill,
            setVisible = function(v) pill.Visible = v end,
            refreshTheme = function(t)
                pill.BackgroundColor3 = t.Bg
                st.Color = t.Border
                accentDot.BackgroundColor3 = t.Accent
                lbl.TextColor3 = t.Text
            end,
            destroy = function()
                if rsConn then rsConn:Disconnect() end
                for _, c in ipairs(dragConns) do pcall(function() c:Disconnect() end) end
                if pill and pill.Parent then pill:Destroy() end
            end
        }
    end

    return Watermark
end
