-- VELYCH // UI/Watermark.lua
return function(Util)
    local Watermark = {}

    function Watermark.create(screenGui, THEME, account, universal, isAliveFn, isStreamerFn)
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 456, 0, 28)
        pill.Position = UDim2.new(0.5, -228, 0, 10)
        pill.BackgroundColor3 = THEME.Bg
        pill.BackgroundTransparency = 0.18
        pill.Active = true
        pill.ZIndex = 50
        pill.Parent = screenGui
        Util.corner(pill, 14)
        local st = Util.stroke(pill, THEME.Border, 1.2, 0.28)

        local accentDot = Instance.new("Frame")
        accentDot.Size = UDim2.new(0, 6, 0, 6)
        accentDot.Position = UDim2.new(0, 11, 0.5, -3)
        accentDot.BackgroundColor3 = THEME.Accent
        accentDot.BorderSizePixel = 0
        accentDot.ZIndex = 51
        accentDot.Parent = pill
        Util.corner(accentDot, 3)

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -28, 1, 0)
        lbl.Position = UDim2.new(0, 24, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "VELYCH  •  60 FPS  •  0 ms"
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 11
        lbl.TextColor3 = THEME.Text
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.ZIndex = 51
        lbl.Parent = pill

        local drag = Util.makeDraggable(pill, pill)

        local sessionStart = os.clock()
        local function fmtSession(sec)
            sec = math.max(0, math.floor(sec))
            local h = math.floor(sec / 3600)
            local m = math.floor((sec % 3600) / 60)
            local s = sec % 60
            if h > 0 then return string.format("%02dh%02dm", h, m) end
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
                lbl.Text = string.format("VELYCH [%s]  •  %s  •  %d FPS  •  %d ms%s", displayUser, fmtSession(os.clock() - sessionStart), fps, ping, activeStr)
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
                if rsConn then pcall(function() rsConn:Disconnect() end) end
                if drag then drag.destroy() end
                if pill and pill.Parent then pill:Destroy() end
            end
        }
    end

    return Watermark
end