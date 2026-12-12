-- VELYCH // UI/Radar2D.lua
return function(Util)
    local Radar2D = {}

    function Radar2D.create(screenGui, THEME, visuals, isAliveFn)
        local SIZE = 148
        local HALF = SIZE * 0.5
        local RANGE = 180

        local frame = Instance.new("Frame")
        frame.Name = "Velych_Radar2D"
        frame.Size = UDim2.new(0, SIZE, 0, SIZE)
        frame.Position = UDim2.new(0, 16, 0, 58)
        frame.BackgroundColor3 = THEME.Bg
        frame.BackgroundTransparency = 0.2
        frame.ClipsDescendants = true
        frame.Active = true
        frame.Visible = false
        frame.ZIndex = 52
        frame.Parent = screenGui
        Util.corner(frame, HALF)
        local st = Util.stroke(frame, THEME.Accent, 1.5, 0.22)

        local hLine = Instance.new("Frame")
        hLine.Size = UDim2.new(1, -16, 0, 1)
        hLine.Position = UDim2.new(0, 8, 0.5, 0)
        hLine.BackgroundColor3 = THEME.Border
        hLine.BackgroundTransparency = 0.55
        hLine.BorderSizePixel = 0
        hLine.ZIndex = 53
        hLine.Parent = frame

        local vLine = Instance.new("Frame")
        vLine.Size = UDim2.new(0, 1, 1, -16)
        vLine.Position = UDim2.new(0.5, 0, 0, 8)
        vLine.BackgroundColor3 = THEME.Border
        vLine.BackgroundTransparency = 0.55
        vLine.BorderSizePixel = 0
        vLine.ZIndex = 53
        vLine.Parent = frame

        local meDot = Instance.new("Frame")
        meDot.Size = UDim2.new(0, 8, 0, 8)
        meDot.Position = UDim2.new(0.5, -4, 0.5, -4)
        meDot.BackgroundColor3 = THEME.Success or Color3.fromRGB(52, 211, 153)
        meDot.BorderSizePixel = 0
        meDot.ZIndex = 56
        meDot.Parent = frame
        Util.corner(meDot, 4)

        local dotsFolder = Instance.new("Folder")
        dotsFolder.Name = "Dots"
        dotsFolder.Parent = frame

        local drag = Util.makeDraggable(frame, frame)
        local pool = {}

        local function getDot(idx, col, sz)
            local d = pool[idx]
            if not d then
                d = Instance.new("Frame")
                d.BorderSizePixel = 0
                d.ZIndex = 55
                d.Parent = dotsFolder
                Util.corner(d, 5)
                pool[idx] = d
            end
            d.Size = UDim2.new(0, sz, 0, sz)
            d.BackgroundColor3 = col
            d.Visible = true
            return d
        end

        local rsConn = Util.Services.RunService.RenderStepped:Connect(function()
            if not (isAliveFn() and frame.Visible) then return end
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local cam = workspace.CurrentCamera
            if not (hrp and cam) then return end

            local look = cam.CFrame.LookVector
            local yaw = math.atan2(look.X, look.Z)
            local cosY, sinY = math.cos(yaw), math.sin(yaw)
            local myPos = hrp.Position
            local maxR = HALF - 10
            local used = 0

            local function plot(worldPos, col, sz)
                local dx = worldPos.X - myPos.X
                local dz = worldPos.Z - myPos.Z
                local rx = (dx * cosY - dz * sinY) / RANGE
                local rz = (dx * sinY + dz * cosY) / RANGE
                local len = math.sqrt(rx * rx + rz * rz)
                if len > 1 then rx = rx / len rz = rz / len end
                used = used + 1
                local d = getDot(used, col, sz)
                d.Position = UDim2.new(0.5, math.floor(-rx * maxR - sz * 0.5), 0.5, math.floor(-rz * maxR - sz * 0.5))
            end

            for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if pHrp then plot(pHrp.Position, THEME.Accent2 or THEME.Accent, 6) end
                end
            end

            if visuals and visuals.cfg and visuals.cfg.itemRadar then
                for i, it in ipairs(visuals:getNearbyItems()) do
                    if i > 18 then break end
                    plot(it.pos, Color3.fromRGB(250, 208, 72), 5)
                end
            end

            for i = used + 1, #pool do pool[i].Visible = false end
        end)

        return {
            frame = frame,
            setVisible = function(v) frame.Visible = v end,
            setRange = function(r) RANGE = math.clamp(r, 60, 600) end,
            refreshTheme = function(t)
                THEME = t
                frame.BackgroundColor3 = t.Bg
                st.Color = t.Accent
                hLine.BackgroundColor3 = t.Border
                vLine.BackgroundColor3 = t.Border
            end,
            destroy = function()
                if rsConn then pcall(function() rsConn:Disconnect() end) end
                if drag then drag.destroy() end
                if frame and frame.Parent then frame:Destroy() end
            end
        }
    end

    return Radar2D
end