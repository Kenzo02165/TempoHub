-- VELYCH // Core/GhostRecorder.lua
-- Gravador de Trajeto (CFrame + Pulos) + Reproducao de Holograma 3D Roxo (Ghost) e Auto-Replay.
return function(Util)
    local Ghost = {}
    Ghost.__index = Ghost

    function Ghost.new()
        local self = setmetatable({}, Ghost)
        self.frames = {}
        self.recording = false
        self.playingGhost = false
        self.playingSelf = false
        self.ghostModel = nil
        return self
    end

    local function getHrp()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local ch = lp and lp.Character
        return ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
    end

    function Ghost:startRecord(notify)
        if self.recording then return end
        self.frames = {}
        self.recording = true
        if notify then notify("Ghost 3D", "Gravando trajeto... Ande pelo mapa!", "ok") end
        task.spawn(function()
            local t0 = os.clock()
            while self.recording do
                local hrp, hum = getHrp()
                if hrp then
                    table.insert(self.frames, {
                        t = os.clock() - t0,
                        cf = hrp.CFrame,
                        jump = hum and (hum:GetState() == Enum.HumanoidStateType.Jumping) or false
                    })
                end
                task.wait(0.05) -- 20 FPS fluido
            end
        end)
    end

    function Ghost:stopRecord(notify)
        self.recording = false
        if notify then notify("Ghost 3D", "Gravacao salva: " .. tostring(#self.frames) .. " frames.", "ok") end
    end

    function Ghost:destroyGhost()
        self.playingGhost = false
        if self.ghostModel and self.ghostModel.Parent then
            pcall(function() self.ghostModel:Destroy() end)
        end
        self.ghostModel = nil
    end

    function Ghost:playGhost(notify)
        if #self.frames < 2 then
            if notify then notify("Ghost 3D", "Grave um trajeto primeiro!", "warn") end
            return
        end
        self:destroyGhost()
        self.playingGhost = true

        -- Cria Holograma 3D Roxo Neon
        local model = Instance.new("Model")
        model.Name = "Velych_Ghost3D"
        local part = Instance.new("Part")
        part.Name = "GhostBody"
        part.Size = Vector3.new(2.2, 4.8, 1.4)
        part.Anchored = true
        part.CanCollide = false
        part.Material = Enum.Material.Neon
        part.Color = Color3.fromRGB(139, 92, 246)
        part.Transparency = 0.42
        part.CFrame = self.frames[1].cf
        part.Parent = model

        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.fromRGB(192, 132, 252)
        hl.OutlineColor = Color3.fromRGB(244, 245, 255)
        hl.FillTransparency = 0.55
        hl.Parent = model

        model.Parent = workspace
        self.ghostModel = model
        if notify then notify("Ghost 3D", "Reproduzindo holograma 3D (" .. tostring(#self.frames) .. " frames)!", "ok") end

        task.spawn(function()
            for i = 1, #self.frames do
                if not self.playingGhost or not part.Parent then break end
                part.CFrame = self.frames[i].cf
                task.wait(0.05)
            end
            self:destroyGhost()
        end)
    end

    function Ghost:playSelf(notify)
        if #self.frames < 2 then
            if notify then notify("Ghost 3D", "Grave um trajeto primeiro!", "warn") end
            return
        end
        self.playingSelf = true
        if notify then notify("Auto-Replay", "Refazendo trajeto gravado...", "ok") end
        task.spawn(function()
            for i = 1, #self.frames do
                if not self.playingSelf then break end
                local hrp, hum = getHrp()
                if hrp then
                    hrp.CFrame = self.frames[i].cf
                    if self.frames[i].jump and hum then hum.Jump = true end
                end
                task.wait(0.05)
            end
            self.playingSelf = false
            if notify then notify("Auto-Replay", "Trajeto concluido!", "ok") end
        end)
    end

    function Ghost:stopAll()
        self.recording = false
        self.playingSelf = false
        self:destroyGhost()
    end

    return Ghost
end
