-- VELYCH // Core/MusicalAura.lua
-- Aura Musical 3D: 12 barras neon orbitando o personagem que pulsam conforme as notas do Piano!
return function(Util)
    local Aura = {}
    Aura.__index = Aura

    function Aura.new()
        local self = setmetatable({}, Aura)
        self.enabled = false
        self.parts = {}
        self.energy = {}
        self.conn = nil
        return self
    end

    function Aura:clear()
        for _, p in ipairs(self.parts) do
            if p and p.Parent then pcall(function() p:Destroy() end) end
        end
        self.parts = {}
        self.energy = {}
    end

    function Aura:pulse(midi)
        if not self.enabled or #self.parts == 0 then return end
        local idx = ((tonumber(midi) or 60) % #self.parts) + 1
        self.energy[idx] = 1.0
        local nxt = (idx % #self.parts) + 1
        self.energy[nxt] = math.max(self.energy[nxt] or 0, 0.55)
    end

    function Aura:setEnabled(v, notify)
        self.enabled = (v == true)
        if self.conn then
            pcall(function() self.conn:Disconnect() end)
            self.conn = nil
        end
        self:clear()
        if not self.enabled then
            if notify then notify("Aura Musical 3D", "Desativada.", "ok") end
            return
        end

        for i = 1, 12 do
            local p = Instance.new("Part")
            p.Name = "Velych_MusicBar_" .. i
            p.Size = Vector3.new(0.28, 0.6, 0.28)
            p.Anchored = true
            p.CanCollide = false
            p.Material = Enum.Material.Neon
            p.Color = Color3.fromRGB(139, 92, 246)
            p.Transparency = 0.15
            p.Parent = workspace
            self.parts[i] = p
            self.energy[i] = 0.1
        end

        if notify then notify("Aura Musical 3D", "Barras neon 3D sincronizadas com o piano!", "ok") end

        local rs = game:GetService("RunService")
        local angle = 0
        self.conn = rs.RenderStepped:Connect(function(dt)
            if not self.enabled then return end
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            angle = angle + dt * 1.4
            for i, p in ipairs(self.parts) do
                if p and p.Parent then
                    local e = math.max(0.08, (self.energy[i] or 0.08) - dt * 2.2)
                    self.energy[i] = e
                    local a = angle + (i / #self.parts) * math.pi * 2
                    local r = 3.4
                    local h = 0.5 + e * 3.2
                    p.Size = Vector3.new(0.28, h, 0.28)
                    p.Color = Color3.fromHSV(0.75 + e * 0.12, 0.78, 1)
                    p.CFrame = CFrame.new(hrp.Position + Vector3.new(math.cos(a) * r, -1.2 + h * 0.5, math.sin(a) * r))
                end
            end
        end)
    end

    return Aura
end
