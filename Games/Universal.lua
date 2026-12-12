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
        self.autoClick = false
        self.autoClickCps = 18
        self.autoClickMode = "Center" -- "Center" ou "Mouse"
        self.autoKeyE = false
        self.fpsBoost = false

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

    function Universal:setAutoClick(enabled)
        self.autoClick = enabled
        self._clickRunId = (self._clickRunId or 0) + 1
        local myId = self._clickRunId
        if not enabled then return end
        task.spawn(function()
            local uis = Util.Services.UserInputService
            local vim = Util.Services.VIM
            local vu = Util.Services.VirtualUser
            while self.autoClick and self._clickRunId == myId do
                local cps = math.clamp(self.autoClickCps or 18, 1, 60)
                local delaySec = 1 / cps
                pcall(function()
                    if vim then
                        local pos
                        if self.autoClickMode == "Mouse" and uis then
                            pos = uis:GetMouseLocation()
                        else
                            local cam = workspace.CurrentCamera
                            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
                            pos = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
                        end
                        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
                        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
                    elseif vu then
                        vu:CaptureController()
                        vu:ClickButton1(Vector2.new())
                    end
                end)
                task.wait(delaySec)
            end
        end)
    end

    function Universal:setAutoKeyE(enabled)
        self.autoKeyE = enabled
        self._keyERunId = (self._keyERunId or 0) + 1
        local myId = self._keyERunId
        if not enabled then return end
        task.spawn(function()
            local vim = Util.Services.VIM
            while self.autoKeyE and self._keyERunId == myId do
                if vim then
                    pcall(function()
                        vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                        task.wait(0.05)
                        vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                    end)
                end
                task.wait(0.25)
            end
        end)
    end

    function Universal:applyFpsBoost()
        if self.fpsBoost then return end
        self.fpsBoost = true
        pcall(function()
            local L = Util.Services.Lighting
            if L then
                L.GlobalShadows = false
                for _, eff in ipairs(L:GetChildren()) do
                    if eff:IsA("PostEffect") or eff:IsA("BlurEffect") or eff:IsA("SunRaysEffect") or eff:IsA("BloomEffect") then
                        eff.Enabled = false
                    end
                end
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                    obj.Enabled = false
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                end
            end
        end)
        self.notify("FPS Boost", "Sombras e particulas reduzidas.", "ok")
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
        self._espRunId = (self._espRunId or 0) + 1
        local myId = self._espRunId
        self:clearEsp("PLAYER")
        if not enabled or not Util.Services.Players then return end
        local lp = Util.Services.Players.LocalPlayer
        task.spawn(function()
            while self.playerEsp and self._espRunId == myId do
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

    function Universal:queueAutoReinject()
        if not self.autoReinject then return end
        local qFn = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
        if qFn then
            pcall(qFn, 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/Loader.lua"))()')
        end
    end

    function Universal:joinPlace(placeId, name)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if not Util.Services.TeleportService or not lp then return end
        self:queueAutoReinject()
        self.notify("Portal", "Conectando em " .. tostring(name or placeId) .. "...", "ok")
        task.spawn(function()
            local ok, err = pcall(function()
                Util.Services.TeleportService:Teleport(placeId, lp)
            end)
            if not ok then
                self.notify("Portal", "Falha ao teleportar: " .. tostring(err), "err")
            end
        end)
    end

    function Universal:rejoin()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if Util.Services.TeleportService and lp then
            self:queueAutoReinject()
            pcall(function()
                Util.Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
            end)
        end
    end

    function Universal:serverHop(mode)
        local order = (mode == "full") and "Desc" or "Asc"
        self:queueAutoReinject()
        self.notify("Server Hop", (mode == "full") and "Buscando servidor cheio..." or "Buscando servidor vazio...", "ok")
        task.spawn(function()
            pcall(function()
                local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", game.PlaceId, order)
                local data = Util.Services.HttpService:JSONDecode(game:HttpGet(url))
                if data and type(data.data) == "table" then
                    for _, srv in ipairs(data.data) do
                        if srv.id ~= game.JobId and srv.playing < srv.maxPlayers and srv.playing > 0 then
                            Util.Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, Util.Services.Players.LocalPlayer)
                            return
                        end
                    end
                end
                self.notify("Server Hop", "Nenhum outro servidor disponivel.", "warn")
            end)
        end)
    end

    function Universal:spectatePlayer(plr)
        local cam = workspace.CurrentCamera
        if not cam then return end
        if plr and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                self._spectating = true
                cam.CameraSubject = hum
                self.notify("Camera", "Espectando " .. plr.Name, "ok")
            end
        end
    end

    function Universal:setInstantInteract(enabled)
        self.instantInteract = enabled
        if self._promptConn then self._promptConn:Disconnect() self._promptConn = nil end
        if not enabled then return end
        local function patch(obj)
            if obj:IsA("ProximityPrompt") then
                pcall(function() obj.HoldDuration = 0 end)
            end
        end
        for _, d in ipairs(workspace:GetDescendants()) do patch(d) end
        self._promptConn = workspace.DescendantAdded:Connect(function(d)
            if self.instantInteract then patch(d) end
        end)
        self.notify("Interacao Instantanea", "Segurar E zerado em baus, portas e NPCs!", "ok")
    end

    function Universal:applyUltraFps()
        self:applyFpsBoost()
        pcall(function()
            local L = Util.Services.Lighting
            if L then
                L.GlobalShadows = false
                L.FogEnd = 1000000
                for _, e in ipairs(L:GetChildren()) do
                    if e:IsA("PostEffect") or e:IsA("Atmosphere") or e:IsA("Clouds") then
                        e.Enabled = false
                    end
                end
            end
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("BasePart") then
                    d.Material = Enum.Material.SmoothPlastic
                    d.Reflectance = 0
                elseif d:IsA("Decal") or d:IsA("Texture") then
                    d.Transparency = 1
                end
            end
        end)
        self.notify("Ultra-FPS", "Modo Anti-Lag Extremo aplicado!", "ok")
    end

    function Universal:setClickTp(enabled)
        self.clickTp = enabled
        if self._clickTpConn then self._clickTpConn:Disconnect() self._clickTpConn = nil end
        if not enabled then return end
        local uis = Util.Services.UserInputService
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        self._clickTpConn = uis.InputBegan:Connect(function(inp, gp)
            if gp or not self.clickTp then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 and (uis:IsKeyDown(Enum.KeyCode.LeftControl) or uis:IsKeyDown(Enum.KeyCode.RightControl)) then
                local mouse = lp and lp:GetMouse()
                if mouse and mouse.Hit then
                    self:teleportTo(mouse.Hit.Position + Vector3.new(0, 3.5, 0))
                end
            end
        end)
        self.notify("Click-TP", "Segure CTRL + Clique para teleportar!", "ok")
    end

    function Universal:setAirWalk(enabled)
        self.airWalk = enabled
        if self._airConn then self._airConn:Disconnect() self._airConn = nil end
        if self._airPart then pcall(function() self._airPart:Destroy() end) self._airPart = nil end
        if not enabled then return end

        local p = Instance.new("Part")
        p.Name = "TempoHub_AirWalk"
        p.Size = Vector3.new(10, 1, 10)
        p.Anchored = true
        p.CanCollide = true
        p.Transparency = 0.82
        p.Material = Enum.Material.ForceField
        p.Color = Color3.fromRGB(98, 168, 255)
        p.Parent = workspace
        self._airPart = p

        local uis = Util.Services.UserInputService
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local yLevel = hrp and (hrp.Position.Y - 3.4) or 10

        self._airConn = Util.Services.RunService.Heartbeat:Connect(function(dt)
            if not self.airWalk or not (self._airPart and self._airPart.Parent) then return end
            local h = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if not h then return end
            if uis:IsKeyDown(Enum.KeyCode.Space) then yLevel = yLevel + 28 * dt end
            if uis:IsKeyDown(Enum.KeyCode.LeftControl) then yLevel = yLevel - 28 * dt end
            if h.Position.Y - 3.4 > yLevel + 2 then yLevel = h.Position.Y - 3.4 end
            self._airPart.CFrame = CFrame.new(h.Position.X, yLevel, h.Position.Z)
        end)
        self.notify("Air Walk", "Plataforma no ar ativa (Space sobe / Ctrl desce)!", "ok")
    end

    function Universal:setGravity(val)
        if not self._origGravity then self._origGravity = workspace.Gravity end
        workspace.Gravity = math.clamp(tonumber(val) or 196.2, 15, 300)
    end

    function Universal:doDash()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not (hrp and cam) then return end
        local dir = Vector3.new(cam.CFrame.LookVector.X, 0.15, cam.CFrame.LookVector.Z).Unit
        pcall(function()
            hrp.AssemblyLinearVelocity = dir * 95
        end)
    end

    function Universal:copyAvatar(targetPlr)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if not (hum and targetPlr) then return false, "Personagem indisponivel." end
        local ok, err = pcall(function()
            local desc = Util.Services.Players:GetHumanoidDescriptionFromUserId(targetPlr.UserId)
            if desc then hum:ApplyDescriptionClientServer(desc) end
        end)
        if not ok then
            ok, err = pcall(function()
                local desc = Util.Services.Players:GetHumanoidDescriptionFromUserId(targetPlr.UserId)
                if desc then hum:ApplyDescription(desc) end
            end)
        end
        return ok, ok and ("Avatar de " .. targetPlr.DisplayName .. " aplicado (visual local)!") or "Jogo bloqueou alteracao de avatar."
    end

    function Universal:restoreAvatar()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if lp then return self:copyAvatar(lp) end
        return false, "Erro ao restaurar."
    end

    function Universal:setAutoReequip(enabled)
        self.autoReequip = enabled
        self._reequipRunId = (self._reequipRunId or 0) + 1
        local myId = self._reequipRunId
        if not enabled then return end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if not lp then return end
        local lastToolName = nil
        task.spawn(function()
            while self.autoReequip and self._reequipRunId == myId do
                pcall(function()
                    local char = lp.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    local bp = lp:FindFirstChild("Backpack")
                    if char and hum and bp then
                        local held = char:FindFirstChildOfClass("Tool")
                        if held then
                            lastToolName = held.Name
                        elseif lastToolName then
                            local found = bp:FindFirstChild(lastToolName)
                            if found and found:IsA("Tool") then
                                hum:EquipTool(found)
                            end
                        end
                    end
                end)
                task.wait(0.8)
            end
        end)
        self.notify("Auto-Reequipar", "Segure uma ferramenta para trava-la equipada!", "ok")
    end

    function Universal:setAntiFling(enabled)
        self.antiFling = enabled
        if self._antiFlingConn then self._antiFlingConn:Disconnect() self._antiFlingConn = nil end
        if not enabled then return end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        self._antiFlingConn = Util.Services.RunService.Stepped:Connect(function()
            if not self.antiFling then return end
            for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    for _, part in ipairs(plr.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end
            local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hrp.AssemblyAngularVelocity.Magnitude > 35 then
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
                if hrp.AssemblyLinearVelocity.Magnitude > 180 and not self.fly then
                    hrp.AssemblyLinearVelocity = Vector3.zero
                end
            end
        end)
        self.notify("Anti-Fling", "Protecao contra empurroes e fling ativada!", "ok")
    end

    function Universal:setAntiVoid(enabled)
        self.antiVoid = enabled
        if self._antiVoidConn then self._antiVoidConn:Disconnect() self._antiVoidConn = nil end
        if not enabled then return end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local lastSafeCF = nil
        self._antiVoidConn = Util.Services.RunService.Heartbeat:Connect(function()
            if not self.antiVoid then return end
            local char = lp and lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not (hrp and hum) then return end
            local minY = (workspace.FallenPartsDestroyHeight or -500) + 35
            if hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > minY + 10 then
                lastSafeCF = hrp.CFrame
            elseif hrp.Position.Y < minY and lastSafeCF then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.CFrame = lastSafeCF + Vector3.new(0, 4, 0)
            end
        end)
        self.notify("Anti-Void", "Salva-queda automatico ativado!", "ok")
    end

    function Universal:setAutoReconnect(enabled)
        self.autoReconnect = enabled
        if self._reconnConn then self._reconnConn:Disconnect() self._reconnConn = nil end
        if not enabled then return end
        local ok, gs = pcall(function() return game:GetService("GuiService") end)
        if ok and gs and gs.ErrorMessageChanged then
            self._reconnConn = gs.ErrorMessageChanged:Connect(function(msg)
                if self.autoReconnect and msg and msg ~= "" then
                    self:queueAutoReinject()
                    task.delay(2.0, function()
                        pcall(function()
                            Util.Services.TeleportService:Teleport(game.PlaceId, Util.Services.Players.LocalPlayer)
                        end)
                    end)
                end
            end)
        end
        self.notify("Auto-Reconnect", "Reconectara automaticamente se cair do servidor!", "ok")
    end

    function Universal:stopFollow()
        self._followTarget = nil
        if self._followConn then self._followConn:Disconnect() self._followConn = nil end
    end

    function Universal:setMuteGameAudio(enabled)
        self.muteGameAudio = enabled
        if self._muteConn then self._muteConn:Disconnect() self._muteConn = nil end
        if not enabled then
            if self._mutedBackup then
                for snd, vol in pairs(self._mutedBackup) do
                    if snd and snd.Parent then pcall(function() snd.Volume = vol end) end
                end
                self._mutedBackup = nil
            end
            self.notify("Audio do Jogo", "Sons do jogo restaurados.", "ok")
            return
        end
        self._mutedBackup = {}
        local function muteOne(s)
            if s:IsA("Sound") and s.Name ~= "TempoHub_BGM" then
                if self._mutedBackup[s] == nil then self._mutedBackup[s] = s.Volume end
                pcall(function() s.Volume = 0 end)
            end
        end
        for _, d in ipairs(game:GetDescendants()) do pcall(muteOne, d) end
        self._muteConn = game.DescendantAdded:Connect(function(d)
            if self.muteGameAudio then pcall(muteOne, d) end
        end)
        self.notify("Audio do Jogo", "Jogo mutado — apenas sua musica do TempoHub tocando!", "ok")
    end

    function Universal:respawnInPlace()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local char = lp and lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum) then return end
        local savedCF = hrp.CFrame
        self.notify("Respawn", "Resetando e voltando para a mesma posicao...", "ok")
        local conn
        conn = lp.CharacterAdded:Connect(function(newChar)
            if conn then conn:Disconnect() end
            local newHrp = newChar:WaitForChild("HumanoidRootPart", 8)
            if newHrp then
                task.wait(0.15)
                pcall(function() newHrp.CFrame = savedCF end)
                self.notify("Respawn", "De volta a sua posicao!", "ok")
            end
        end)
        hum.Health = 0
    end

    function Universal:setBunnyHop(enabled)
        self.bunnyHop = enabled
        if self._bhopConn then self._bhopConn:Disconnect() self._bhopConn = nil end
        if not enabled then return end
        local uis = Util.Services.UserInputService
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        self._bhopConn = Util.Services.RunService.Heartbeat:Connect(function()
            if not self.bunnyHop then return end
            if uis:IsKeyDown(Enum.KeyCode.Space) then
                local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.FloorMaterial ~= Enum.Material.Air then
                    hum.Jump = true
                end
            end
        end)
    end

    function Universal:setAntiSit(enabled)
        self.antiSit = enabled
        if self._antiSitConn then self._antiSitConn:Disconnect() self._antiSitConn = nil end
        if not enabled then return end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        self._antiSitConn = Util.Services.RunService.Heartbeat:Connect(function()
            if not self.antiSit then return end
            local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Sit then
                hum.Sit = false
                hum.Jump = true
            end
        end)
    end

    function Universal:setFollowPlayer(targetPlr)
        self:stopFollow()
        if not targetPlr then return end
        self._followTarget = targetPlr
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        self._followConn = Util.Services.RunService.Heartbeat:Connect(function()
            if not (self._followTarget and self._followTarget.Parent) then
                self:stopFollow()
                return
            end
            local myHrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local tHrp = self._followTarget.Character and self._followTarget.Character:FindFirstChild("HumanoidRootPart")
            if myHrp and tHrp then
                local goal = tHrp.CFrame * CFrame.new(0, 0, 4.5)
                if (myHrp.Position - goal.Position).Magnitude > 2.5 then
                    myHrp.CFrame = myHrp.CFrame:Lerp(goal, 0.22)
                end
            end
        end)
        self.notify("Seguir Amigo", "Seguindo " .. targetPlr.DisplayName .. "!", "ok")
    end

    function Universal:setAutoSprint(enabled)
        self.autoSprint = (enabled == true)
        if self._sprintConn then
            pcall(function() self._sprintConn:Disconnect() end)
            self._sprintConn = nil
        end
        if not self.autoSprint then return end
        self._sprintConn = Util.Services.RunService.Heartbeat:Connect(function()
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local char = lp and lp.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.MoveDirection.Magnitude > 0.05 then
                local minPace = self.lockSpeed and math.max(16, self.walkSpeed) or 23
                if hum.WalkSpeed < minPace then
                    hum.WalkSpeed = minPace
                end
            end
            if char then
                for _, attr in ipairs({ "Stamina", "Energy", "Sprint", "stamina", "energy" }) do
                    local cur = char:GetAttribute(attr)
                    if type(cur) == "number" and cur < 100 then
                        pcall(function() char:SetAttribute(attr, 100) end)
                    end
                end
                for _, ch in ipairs(char:GetChildren()) do
                    if (ch:IsA("NumberValue") or ch:IsA("IntValue")) and ch.Name:lower():find("stamina", 1, true) then
                        if ch.Value < 100 then pcall(function() ch.Value = 100 end) end
                    end
                end
            end
        end)
    end

    function Universal:setFpsCap(cap)
        local fn = setfpscap or (syn and syn.set_fps_cap)
        if fn then
            pcall(fn, cap)
            self.notify("FPS Cap", (cap == 0) and "FPS Ilimitado!" or ("Limite definido: " .. tostring(cap) .. " FPS"), "ok")
        else
            self.notify("FPS Cap", "Seu executor nao suporta setfpscap.", "warn")
        end
    end

    function Universal:setAfkEcoMode(enabled, screenGui, onDismiss)
        self.afkEco = enabled
        if Util.Services.RunService and Util.Services.RunService.Set3dRenderingEnabled then
            pcall(function() Util.Services.RunService:Set3dRenderingEnabled(not enabled) end)
        end
        if self._afkOverlay then pcall(function() self._afkOverlay:Destroy() end) self._afkOverlay = nil end
        if enabled and screenGui then
            local ov = Instance.new("TextButton")
            ov.Name = "TempoHub_AfkEco"
            ov.Size = UDim2.new(1, 0, 1, 0)
            ov.BackgroundColor3 = Color3.fromRGB(9, 8, 18)
            ov.Text = "VELYCH  •  Modo AFK Ultra-Economico Ativo (Render 3D OFF)\nClique em qualquer lugar para voltar ao 3D"
            ov.Font = Enum.Font.GothamBold
            ov.TextSize = 15
            ov.TextColor3 = Color3.fromRGB(238, 236, 255)
            ov.ZIndex = 2
            ov.Parent = screenGui
            ov.MouseButton1Click:Connect(function()
                self:setAfkEcoMode(false, screenGui)
                if onDismiss then pcall(onDismiss) end
            end)
            self._afkOverlay = ov
        end
    end

    function Universal:stopSpectate(silent)
        if silent and not self._spectating then return end
        self._spectating = false
        local cam = workspace.CurrentCamera
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if cam and hum then
            cam.CameraSubject = hum
            if not silent then
                self.notify("Camera", "Camera restaurada para voce.", "ok")
            end
        end
    end

    function Universal:destroy()
        self.lockSpeed = false
        self.lockJump = false
        self.infJump = false
        self.noclip = false
        self.playerEsp = false
        self.autoClick = false
        self.autoKeyE = false
        self:setFly(false)
        self:setFullbright(false)
        self:setInstantInteract(false)
        self:setAfkEcoMode(false)
        self:setClickTp(false)
        self:setAirWalk(false)
        self:setAntiFling(false)
        self:setAntiVoid(false)
        self:setAutoReconnect(false)
        self:setMuteGameAudio(false)
        self:setBunnyHop(false)
        self:setAntiSit(false)
        self:setAutoSprint(false)
        self:stopFollow()
        self.autoReequip = false
        if self._origGravity then workspace.Gravity = self._origGravity end
        self:clearEsp()
        for _, c in ipairs(self.connections) do
            pcall(function() c:Disconnect() end)
        end
        self.connections = {}
    end

    return Universal
end
