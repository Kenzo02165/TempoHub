-- VELYCH // Core/SmartNav.lua
-- Navegacao Espacial Real com PathfindingService + Trilha Neon 3D (desvia de paredes e pula obstaculos).
return function(Util)
    local SmartNav = {}
    SmartNav.__index = SmartNav

    function SmartNav.new()
        local self = setmetatable({}, SmartNav)
        self.active = false
        self.trailParts = {}
        return self
    end

    function SmartNav:clearTrail()
        for _, p in ipairs(self.trailParts) do
            if p and p.Parent then pcall(function() p:Destroy() end) end
        end
        self.trailParts = {}
    end

    function SmartNav:stop()
        self.active = false
        self:clearTrail()
    end

    function SmartNav:walkToPosition(targetPos, notify, label)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local ch = lp and lp.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum) then
            if notify then notify("SmartNav", "Personagem nao encontrado.", "warn") end
            return
        end

        self:stop()
        self.active = true

        local pfs = game:GetService("PathfindingService")
        local path = pfs:CreatePath({ AgentRadius = 2.5, AgentHeight = 5, AgentCanJump = true })
        local ok = pcall(function() path:ComputeAsync(hrp.Position, targetPos) end)
        if not ok or path.Status ~= Enum.PathStatus.Success then
            self.active = false
            if notify then notify("SmartNav", "Caminho bloqueado ou inacessivel.", "warn") end
            return
        end

        local waypoints = path:GetWaypoints()
        if notify then notify("SmartNav", "Navegando ate " .. tostring(label or "destino") .. " (" .. tostring(#waypoints) .. " pontos)...", "ok") end

        -- Desenha trilha neon roxa no mapa
        for i, wp in ipairs(waypoints) do
            if i % 2 == 0 then
                local dot = Instance.new("Part")
                dot.Shape = Enum.PartType.Ball
                dot.Size = Vector3.new(0.6, 0.6, 0.6)
                dot.Anchored = true
                dot.CanCollide = false
                dot.Material = Enum.Material.Neon
                dot.Color = Color3.fromRGB(168, 85, 247)
                dot.Position = wp.Position + Vector3.new(0, 1.2, 0)
                dot.Parent = workspace
                table.insert(self.trailParts, dot)
            end
        end

        task.spawn(function()
            for _, wp in ipairs(waypoints) do
                if not self.active or not hum.Parent then break end
                if wp.Action == Enum.PathWaypointAction.Jump then
                    hum.Jump = true
                end
                hum:MoveTo(wp.Position)
                hum.MoveToFinished:Wait()
            end
            self:clearTrail()
            if self.active and notify then
                notify("SmartNav", "Chegou ao destino: " .. tostring(label or "alvo") .. "!", "ok")
            end
            self.active = false
        end)
    end

    function SmartNav:goToNearestPlayer(notify)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local myHrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not myHrp then return end
        local best, bestDist = nil, math.huge
        for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
            if plr ~= lp and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local d = (plr.Character.HumanoidRootPart.Position - myHrp.Position).Magnitude
                if d < bestDist then best, bestDist = plr, d end
            end
        end
        if best then
            self:walkToPosition(best.Character.HumanoidRootPart.Position, notify, best.DisplayName)
        elseif notify then
            notify("SmartNav", "Nenhum outro jogador encontrado.", "warn")
        end
    end

    return SmartNav
end
