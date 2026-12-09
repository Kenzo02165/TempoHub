return function(Util, notify)
    local Universal = {}
    Universal.__index = Universal

    function Universal.new()
        local self = setmetatable({}, Universal)
        self.walkSpeed = 16
        self.lockSpeed = false
        self.jumpPower = 50
        self.lockJump = false
        self.infJump = false
        self.noclip = false
        self.fly = false
        self.flySpeed = 60
        self.fullbright = false
        self.antiAfk = true
        self.playerEsp = false

        self.connections = {}
        self.espObjects = {}
        self.lightingBackup = nil
        self.flyBV = nil
        self.flyBG = nil
        self.notify = notify or function() end
        self:_startLoops()
        return self
    end

    function Universal:setNotify(fn)
        self.notify = fn or function() end
    end

    function Universal:addHighlight(target, color, tag)
        if not target or not target.Parent then return end
        local name = "TH_HL_" .. tag
        for _, ex in ipairs(target:GetChildren()) do
            if ex.Name == name then
                ex.FillColor = color
                ex.OutlineColor = color
                return
            end
        end
        local hl = Instance.new("Highlight")
        hl.Name = name
        hl.FillColor = color
        hl.OutlineColor = color
        hl.FillTransparency = 0.65
        hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = target
        hl.Parent = target
        table.insert(self.espObjects, { inst = hl, tag = tag })
    end

    function Universal:clearEsp(tag)
        for i = #self.espObjects, 1, -1 do
            local item = self.espObjects[i]
            if not tag or item.tag == tag then
                if item.inst and item.inst.Parent then item.inst:Destroy() end
                table.remove(self.espObjects, i)
            end
        end
    end

    function Universal:_stopFly()
        if self.flyBV then pcall(function() self.flyBV:Destroy() end) self.flyBV = nil end
        if self.flyBG then pcall(function() self.flyBG:Destroy() end) self.flyBG = nil end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end

    function Universal:setFly(enabled)
        self.fly = enabled
        if not enabled then
            self:_stopFly()
            return
        end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local char = lp and lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end

        self:_stopFly()
        hum.PlatformStand = true
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        self.flyBV = bv

        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.P = 9e4
        bg.CFrame = hrp.CFrame
        bg.Parent = hrp
        self.flyBG = bg
    end

    function Universal:_startLoops()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if not lp then return end
        local uis = Util.Services.UserInputService

        table.insert(self.connections, Util.Services.RunService.Stepped:Connect(function()
            local char = lp.Character
            if not char then return end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if self.lockSpeed then hum.WalkSpeed = self.walkSpeed end
                if self.lockJump then
                    hum.UseJumpPower = true
                    hum.JumpPower = self.jumpPower
                end
            end
            if self.noclip then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        p.CanCollide = false
                    end
                end
            end
            if self.fly and self.flyBV and self.flyBG then
                local cam = workspace.CurrentCamera
                if cam then
                    local dir = Vector3.zero
                    if uis:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
                    if uis:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
                    if uis:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
                    if uis:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
                    if uis:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
                    if uis:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
                    if dir.Magnitude > 0 then dir = dir.Unit * self.flySpeed end
                    self.flyBV.Velocity = dir
                    self.flyBG.CFrame = cam.CFrame
                end
            end
        end))

        table.insert(self.connections, uis.JumpRequest:Connect(function()
            if not self.infJump then return end
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end))

        table.insert(self.connections, lp.Idled:Connect(function()
            if self.antiAfk and Util.Services.VirtualUser then
                pcall(function()
                    Util.Services.VirtualUser:CaptureController()
                    Util.Services.VirtualUser:ClickButton2(Vector2.new())
                end)
            end
        end))
    end

    function Universal:setFullbright(enabled)
        self.fullbright = enabled
        local L = Util.Services.Lighting
        if not L then return end
        if enabled then
            if not self.lightingBackup then
                self.lightingBackup = {
                    Brightness = L.Brightness,
                    ClockTime = L.ClockTime,
                    FogEnd = L.FogEnd,
                    GlobalShadows = L.GlobalShadows
                }
            end
            L.Brightness = 2.2
            L.ClockTime = 14
            L.FogEnd = 100000
            L.GlobalShadows = false
        elseif self.lightingBackup then
            L.Brightness = self.lightingBackup.Brightness
            L.ClockTime = self.lightingBackup.ClockTime
            L.FogEnd = self.lightingBackup.FogEnd
            L.GlobalShadows = self.lightingBackup.GlobalShadows
        end
    end

    function Universal:setPlayerEsp(enabled)
        self.playerEsp = enabled
        self:clearEsp("PLAYER")
        if not enabled or not Util.Services.Players then return end
        local lp = Util.Services.Players.LocalPlayer
        task.spawn(function()
            while self.playerEsp do
                for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                    if plr ~= lp and plr.Character then
                        self:addHighlight(plr.Character, Color3.fromRGB(96, 175, 255), "PLAYER")
                    end
                end
                task.wait(1.2)
            end
        end)
    end

    function Universal:teleportTo(vec3)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(vec3)
            self.notify("Teleporte", "Posicao atualizada.", "ok")
        end
    end

    function Universal:rejoin()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if Util.Services.TeleportService and lp then
            pcall(function()
                Util.Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
            end)
        end
    end

    function Universal:serverHop()
        pcall(function()
            local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
            local data = Util.Services.HttpService:JSONDecode(game:HttpGet(url))
            if data and type(data.data) == "table" then
                for _, srv in ipairs(data.data) do
                    if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                        Util.Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, Util.Services.Players.LocalPlayer)
                        return
                    end
                end
            end
            self.notify("Server Hop", "Nenhum outro servidor disponivel.", "warn")
        end)
    end

    function Universal:destroy()
        self.lockSpeed = false
        self.lockJump = false
        self.infJump = false
        self.noclip = false
        self.playerEsp = false
        self:setFly(false)
        self:setFullbright(false)
        self:clearEsp()
        for _, c in ipairs(self.connections) do
            pcall(function() c:Disconnect() end)
        end
        self.connections = {}
    end

    return Universal
end
