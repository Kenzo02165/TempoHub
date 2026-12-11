-- TempoHub v2.9 // Core/Autopilot.lua
-- Controle Seguro do Personagem pela Velych AI + Auto-Rota de Waypoints (Pathfinding + MoveTo)
return function(Util)
    local Autopilot = {}
    Autopilot.__index = Autopilot

    local PathfindingService = nil
    pcall(function() PathfindingService = game:GetService("PathfindingService") end)

    function Autopilot.new(onStatusChange)
        local self = setmetatable({}, Autopilot)
        self.onStatusChange = onStatusChange
        self.runId = 0
        self.status = nil
        self.spinConn = nil
        self.routeActive = false
        self.routePause = 2.0
        self.routeUseWalk = true
        return self
    end

    function Autopilot:_setStatus(txt)
        self.status = txt
        if self.onStatusChange then
            pcall(self.onStatusChange, txt)
        end
    end

    function Autopilot:_getChar()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local char = lp and lp.Character
        if not char then return nil, nil, nil end
        return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
    end

    function Autopilot:stop()
        self.runId = self.runId + 1
        self.routeActive = false
        if self.spinConn then
            pcall(function() self.spinConn:Disconnect() end)
            self.spinConn = nil
        end
        local _, hum, hrp = self:_getChar()
        if hum and hrp then
            pcall(function() hum:MoveTo(hrp.Position) end)
        end
        self:_setStatus(nil)
    end

    function Autopilot:_walkDirect(targetPos, myId, timeoutSec)
        local _, hum, hrp = self:_getChar()
        if not (hum and hrp) then return false end
        local t0 = os.clock()
        local limit = timeoutSec or 14
        local lastDist = (hrp.Position - targetPos).Magnitude
        local stuckTicks = 0

        if PathfindingService then
            local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
            local okP = pcall(function() path:ComputeAsync(hrp.Position, targetPos) end)
            if okP and path.Status == Enum.PathStatus.Success then
                local wps = path:GetWaypoints()
                for i = 2, #wps do
                    if self.runId ~= myId then return false end
                    local wp = wps[i]
                    local _, h2, r2 = self:_getChar()
                    if not (h2 and r2) then return false end
                    if wp.Action == Enum.PathWaypointAction.Jump then h2.Jump = true end
                    h2:MoveTo(wp.Position)
                    local wT0 = os.clock()
                    while self.runId == myId and (os.clock() - wT0) < 3.5 do
                        local _, hc, rc = self:_getChar()
                        if not (hc and rc) then return false end
                        if (rc.Position - wp.Position).Magnitude <= 4.2 then break end
                        task.wait(0.08)
                    end
                end
                return self.runId == myId
            end
        end

        -- Fallback direto via MoveTo com salto anti-obstaculo
        while self.runId == myId and (os.clock() - t0) < limit do
            local _, hc, rc = self:_getChar()
            if not (hc and rc) then return false end
            local dist = (rc.Position - targetPos).Magnitude
            if dist <= 4.5 then return true end
            hc:MoveTo(targetPos)
            if math.abs(lastDist - dist) < 0.35 then
                stuckTicks = stuckTicks + 1
                if stuckTicks >= 4 then
                    hc.Jump = true
                    stuckTicks = 0
                end
            else
                stuckTicks = 0
            end
            lastDist = dist
            task.wait(0.18)
        end
        return false
    end

    function Autopilot:_findPlayer(query)
        local q = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if q == "" then return nil end
        local lp = Util.Services.Players.LocalPlayer
        for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
            if plr ~= lp then
                if plr.Name:lower():find(q, 1, true) or plr.DisplayName:lower():find(q, 1, true) then
                    return plr
                end
            end
        end
        return nil
    end

    function Autopilot:walkToPlayer(query)
        local plr = self:_findPlayer(query)
        if not plr then return false, "Jogador '" .. tostring(query) .. "' nao encontrado." end
        self:stop()
        local myId = self.runId
        self:_setStatus("Indo ate @" .. plr.Name)
        task.spawn(function()
            local tChar = plr.Character
            local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
            if tHrp then
                self:_walkDirect(tHrp.Position, myId, 20)
            end
            if self.runId == myId then self:_setStatus(nil) end
        end)
        return true, "Andando ate " .. plr.DisplayName .. " (@" .. plr.Name .. ")!"
    end

    function Autopilot:followPlayer(query)
        local plr = self:_findPlayer(query)
        if not plr then return false, "Jogador '" .. tostring(query) .. "' nao encontrado." end
        self:stop()
        local myId = self.runId
        self:_setStatus("Seguindo @" .. plr.Name)
        task.spawn(function()
            local stuck = 0
            local lastPos = nil
            while self.runId == myId and plr and plr.Parent do
                local _, hum, hrp = self:_getChar()
                local tHrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if hum and hrp and tHrp then
                    local dist = (hrp.Position - tHrp.Position).Magnitude
                    if dist > 5.5 then
                        hum:MoveTo(tHrp.Position)
                        if lastPos and (hrp.Position - lastPos).Magnitude < 0.4 then
                            stuck = stuck + 1
                            if stuck >= 3 then hum.Jump = true stuck = 0 end
                        else
                            stuck = 0
                        end
                        lastPos = hrp.Position
                    end
                end
                task.wait(0.22)
            end
            if self.runId == myId then self:_setStatus(nil) end
        end)
        return true, "Seguindo " .. plr.DisplayName .. " (@" .. plr.Name .. ")!"
    end

    function Autopilot:walkToWaypoint(waypoints, query)
        if type(waypoints) ~= "table" or #waypoints == 0 then
            return false, "Voce ainda nao tem Waypoints salvos neste jogo."
        end
        local q = tostring(query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        local chosen = nil
        for _, wp in ipairs(waypoints) do
            if q == "" or tostring(wp.name or ""):lower():find(q, 1, true) then
                chosen = wp
                break
            end
        end
        if not chosen then return false, "Waypoint '" .. tostring(query) .. "' nao encontrado." end
        self:stop()
        local myId = self.runId
        self:_setStatus("Indo p/ " .. tostring(chosen.name))
        task.spawn(function()
            self:_walkDirect(Vector3.new(chosen.x, chosen.y, chosen.z), myId, 25)
            if self.runId == myId then self:_setStatus(nil) end
        end)
        return true, "Andando ate o waypoint " .. tostring(chosen.name) .. "!"
    end

    function Autopilot:startRoute(waypoints, pauseSec, useWalk)
        if type(waypoints) ~= "table" or #waypoints < 2 then
            return false, "Salve pelo menos 2 Waypoints para iniciar a Auto-Rota!"
        end
        self:stop()
        local myId = self.runId
        self.routeActive = true
        self.routePause = tonumber(pauseSec) or self.routePause or 2.0
        if useWalk ~= nil then self.routeUseWalk = (useWalk == true) end

        task.spawn(function()
            local idx = 1
            while self.runId == myId and self.routeActive do
                if #waypoints == 0 then break end
                if idx > #waypoints then idx = 1 end
                local wp = waypoints[idx]
                local target = Vector3.new(wp.x, wp.y, wp.z)
                self:_setStatus(string.format("Rota %d/%d: %s", idx, #waypoints, tostring(wp.name)))
                if self.routeUseWalk then
                    self:_walkDirect(target, myId, 22)
                else
                    local _, _, hrp = self:_getChar()
                    if hrp then pcall(function() hrp.CFrame = CFrame.new(target + Vector3.new(0, 2.5, 0)) end) end
                end
                local pEnd = os.clock() + math.max(0.3, self.routePause)
                while self.runId == myId and self.routeActive and os.clock() < pEnd do
                    task.wait(0.1)
                end
                idx = idx + 1
            end
            if self.runId == myId then
                self.routeActive = false
                self:_setStatus(nil)
            end
        end)
        return true, "Auto-Rota iniciada (" .. tostring(#waypoints) .. " pontos)!"
    end

    function Autopilot:jump(count)
        local n = math.clamp(math.floor(tonumber(count) or 1), 1, 10)
        task.spawn(function()
            for _ = 1, n do
                local _, hum = self:_getChar()
                if hum then hum.Jump = true end
                task.wait(0.55)
            end
        end)
    end

    function Autopilot:sit(state)
        local _, hum = self:_getChar()
        if hum then hum.Sit = (state == true) end
    end

    function Autopilot:spin(enabled)
        if self.spinConn then
            pcall(function() self.spinConn:Disconnect() end)
            self.spinConn = nil
        end
        if not enabled then
            if self.status == "Girando (Spin)" then self:_setStatus(nil) end
            return
        end
        self:_setStatus("Girando (Spin)")
        self.spinConn = Util.Services.RunService.Heartbeat:Connect(function(dt)
            local _, _, hrp = self:_getChar()
            if hrp then
                hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(260) * dt, 0)
            end
        end)
    end

    function Autopilot:wander(enabled)
        if not enabled then
            self:stop()
            return
        end
        self:stop()
        local myId = self.runId
        self:_setStatus("IA Explorando Mapa")
        task.spawn(function()
            while self.runId == myId do
                local _, _, hrp = self:_getChar()
                if hrp then
                    local ang = math.random() * math.pi * 2
                    local dist = math.random(14, 34)
                    local dest = hrp.Position + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
                    self:_walkDirect(dest, myId, 8)
                end
                task.wait(1.0)
            end
            if self.runId == myId then self:_setStatus(nil) end
        end)
    end

    function Autopilot:emote(name)
        local em = tostring(name or "dance"):lower():gsub("[^%w]", "")
        if em == "" then em = "dance" end
        local cmd = "/e " .. em
        pcall(function()
            local tcs = game:GetService("TextChatService")
            local ch = tcs and tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral")
            if ch then ch:SendAsync(cmd) return end
        end)
        pcall(function()
            local rs = game:GetService("ReplicatedStorage")
            local ev = rs:FindFirstChild("DefaultChatSystemChatEvents")
            local say = ev and ev:FindFirstChild("SayMessageRequest")
            if say then say:FireServer(cmd, "All") end
        end)
    end

    function Autopilot:destroy()
        self:stop()
    end

    return Autopilot
end
