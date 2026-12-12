-- TempoHub v3.6 // Motor de Visuais de Alta Precisao (ESP Box, Esqueleto, Nome, Vida, Tracers, Chams, Chapeu Chines 3D, Anel e Camera)
return function(Util)
    local Visuals = {}
    Visuals.__index = Visuals

    local HAS_DRAWING = (type(Drawing) == "table" or type(Drawing) == "userdata") and (pcall(function() return Drawing.new end))

    -- Conexoes anatomicas R15 e R6 para Esqueleto preciso
    local BONES_R15 = {
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
        { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
        { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" }
    }
    local BONES_R6 = {
        { "Head", "Torso" },
        { "Torso", "Left Arm" },
        { "Torso", "Right Arm" },
        { "Torso", "Left Leg" },
        { "Torso", "Right Leg" }
    }

    local function newDraw(kind, props)
        if not HAS_DRAWING then return nil end
        local ok, obj = pcall(Drawing.new, kind)
        if not ok or not obj then return nil end
        if props then
            for k, v in pairs(props) do
                pcall(function() obj[k] = v end)
            end
        end
        return obj
    end

    local function removeDraw(obj)
        if obj then
            pcall(function() obj.Visible = false obj:Remove() end)
        end
    end

    function Visuals.new()
        local self = setmetatable({}, Visuals)
        self.cfg = {
            enabled = false,
            box = false,
            skeleton = false,
            name = false,
            distance = true,
            health = false,
            tracer = false,
            chams = false,
            teamCheck = false,
            rainbow = false,
            maxDist = 1200,
            color = Color3.fromRGB(235, 76, 86),

            -- Cosmeticos 3D Locais
            chinaHat = false,
            footRing = false,
            trail = false,
            hatRainbow = true,
            hatColor = Color3.fromRGB(235, 76, 86),

            -- Camera & Ambiente
            fov = 70,
            lockFov = false,
            noFog = false,

            -- Radar & Puxador de Itens Soltos + Freecam
            itemRadar = false,
            itemFilter = "",
            itemMaxDist = 1500,
            itemIncludeHidden = true,
            itemAutoCollect = false,
            itemRealCollectTp = false,
            itemRareAlert = false,
            freecam = false,
            freecamSpeed = 1.6
        }

        self._espMap = {}       -- [Player] = { box, boxOut, name, hpBg, hpBar, tracer, bones = {}, chams }
        self._itemTags = {}     -- [Instance] = { id, assetId, gui, lbl, hl }
        self._itemSeq = 0
        self._pullingAll = false
        self._onRareItem = nil
        self._freecamCF = nil
        self._freecamConn = nil
        self._bodyBackup = nil
        self._auraInst = nil
        self._shaderInsts = {}
        self._shaderLightBackup = nil
        self._xrayBackup = nil
        self._hatLines = {}     -- Linhas/segmentos do Chapeu Chines 3D
        self._ringLines = {}    -- Linhas do Anel Neon 3D no pe
        self._hatPart = nil     -- Fallback 3D Part caso executor nao tenha Drawing
        self._trailInst = nil
        self._conns = {}
        self._alive = true
        self:_startLoop()
        return self
    end

    function Visuals:_getColor(isHat)
        local useRb = isHat and self.cfg.hatRainbow or self.cfg.rainbow
        if useRb then
            return Color3.fromHSV((os.clock() * 0.25) % 1, 0.85, 1)
        end
        return isHat and self.cfg.hatColor or self.cfg.color
    end

    function Visuals:_ensureEspEntry(plr)
        if self._espMap[plr] then return self._espMap[plr] end
        local e = {
            boxOut = newDraw("Square", { Filled = false, Thickness = 3, Color = Color3.new(0, 0, 0), Visible = false }),
            box = newDraw("Square", { Filled = false, Thickness = 1.5, Color = self.cfg.color, Visible = false }),
            hpBg = newDraw("Line", { Thickness = 4, Color = Color3.new(0, 0, 0), Visible = false }),
            hpBar = newDraw("Line", { Thickness = 2, Color = Color3.fromRGB(78, 220, 120), Visible = false }),
            name = newDraw("Text", { Size = 13, Center = true, Outline = true, Color = Color3.new(1, 1, 1), Visible = false }),
            tracer = newDraw("Line", { Thickness = 1.2, Color = self.cfg.color, Visible = false }),
            bones = {},
            chams = nil
        }
        for i = 1, #BONES_R15 do
            e.bones[i] = newDraw("Line", { Thickness = 1.4, Color = self.cfg.color, Visible = false })
        end
        self._espMap[plr] = e
        return e
    end

    function Visuals:_hideEntry(e)
        if not e then return end
        if e.box then e.box.Visible = false end
        if e.boxOut then e.boxOut.Visible = false end
        if e.hpBg then e.hpBg.Visible = false end
        if e.hpBar then e.hpBar.Visible = false end
        if e.name then e.name.Visible = false end
        if e.tracer then e.tracer.Visible = false end
        for _, b in ipairs(e.bones) do if b then b.Visible = false end end
        if e.chams then e.chams.Enabled = false end
    end

    function Visuals:_removePlayer(plr)
        local e = self._espMap[plr]
        if not e then return end
        removeDraw(e.box)
        removeDraw(e.boxOut)
        removeDraw(e.hpBg)
        removeDraw(e.hpBar)
        removeDraw(e.name)
        removeDraw(e.tracer)
        for _, b in ipairs(e.bones) do removeDraw(b) end
        if e.chams then pcall(function() e.chams:Destroy() end) end
        self._espMap[plr] = nil
    end

    -- Projeta a bounding box 3D real do personagem na tela para uma Box 2D precisa
    local function getCharBounds2D(cam, char)
        local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
        if not ok or not cf or not size then return nil end
        local hx, hy, hz = size.X * 0.42, size.Y * 0.5, size.Z * 0.42
        local minX, minY = math.huge, math.huge
        local maxX, maxY = -math.huge, -math.huge
        local anyOnScreen = false

        for _, sx in ipairs({ -hx, hx }) do
            for _, sy in ipairs({ -hy, hy }) do
                for _, sz in ipairs({ -hz, hz }) do
                    local wp = (cf * CFrame.new(sx, sy, sz)).Position
                    local vp, on = cam:WorldToViewportPoint(wp)
                    if vp.Z > 0 then
                        if on then anyOnScreen = true end
                        if vp.X < minX then minX = vp.X end
                        if vp.Y < minY then minY = vp.Y end
                        if vp.X > maxX then maxX = vp.X end
                        if vp.Y > maxY then maxY = vp.Y end
                    end
                end
            end
        end
        if not anyOnScreen or minX == math.huge then return nil end
        return minX, minY, math.max(4, maxX - minX), math.max(6, maxY - minY)
    end

    -- Renderiza Chapeu Chines 3D (cone suave girando acima da cabeca do LocalPlayer)
    function Visuals:_updateChinaHat(cam, lp, col)
        local segs = 20
        if not self.cfg.chinaHat then
            for _, l in ipairs(self._hatLines) do if l then l.Visible = false end end
            if self._hatPart then pcall(function() self._hatPart:Destroy() end) self._hatPart = nil end
            return
        end

        local head = lp and lp.Character and lp.Character:FindFirstChild("Head")
        if not head then
            for _, l in ipairs(self._hatLines) do if l then l.Visible = false end end
            return
        end

        if HAS_DRAWING then
            local needed = segs * 2
            while #self._hatLines < needed do
                table.insert(self._hatLines, newDraw("Line", { Thickness = 1.6, Visible = false }))
            end
            local baseCenter = head.Position + Vector3.new(0, 0.72, 0)
            local apexWorld = baseCenter + Vector3.new(0, 0.92, 0)
            local apex2D, apexOn = cam:WorldToViewportPoint(apexWorld)
            local radius = 1.65
            local spin = os.clock() * 0.9

            local ringPts = {}
            for i = 0, segs - 1 do
                local ang = spin + (i / segs) * math.pi * 2
                local wp = baseCenter + Vector3.new(math.cos(ang) * radius, 0, math.sin(ang) * radius)
                local vp = cam:WorldToViewportPoint(wp)
                ringPts[i + 1] = vp
            end

            for i = 1, segs do
                local p1 = ringPts[i]
                local p2 = ringPts[(i % segs) + 1]
                local rimLine = self._hatLines[i]
                local ribLine = self._hatLines[segs + i]

                if rimLine then
                    if p1.Z > 0 and p2.Z > 0 then
                        rimLine.From = Vector2.new(p1.X, p1.Y)
                        rimLine.To = Vector2.new(p2.X, p2.Y)
                        rimLine.Color = col
                        rimLine.Visible = true
                    else
                        rimLine.Visible = false
                    end
                end
                if ribLine then
                    if apex2D.Z > 0 and p1.Z > 0 and (i % 2 == 1) then
                        ribLine.From = Vector2.new(apex2D.X, apex2D.Y)
                        ribLine.To = Vector2.new(p1.X, p1.Y)
                        ribLine.Color = col
                        ribLine.Visible = true
                    else
                        ribLine.Visible = false
                    end
                end
            end
        else
            -- Fallback 3D Part para executores sem Drawing API
            if not (self._hatPart and self._hatPart.Parent) then
                local p = Instance.new("Part")
                p.Name = "TempoHub_ChinaHat"
                p.Anchored = true
                p.CanCollide = false
                p.Material = Enum.Material.Neon
                p.Size = Vector3.new(3.2, 1.0, 3.2)
                p.Transparency = 0.25
                local mesh = Instance.new("SpecialMesh")
                mesh.MeshType = Enum.MeshType.FileMesh
                mesh.MeshId = "rbxassetid://1033714"
                mesh.Scale = Vector3.new(1.7, 0.95, 1.7)
                mesh.Parent = p
                p.Parent = workspace
                self._hatPart = p
            end
            self._hatPart.Color = col
            self._hatPart.CFrame = CFrame.new(head.Position + Vector3.new(0, 1.1, 0)) * CFrame.Angles(0, os.clock() * 1.1, 0)
        end
    end

    -- Renderiza Anel Neon 3D nos pes do LocalPlayer
    function Visuals:_updateFootRing(cam, lp, col)
        local segs = 24
        if not (self.cfg.footRing and HAS_DRAWING) then
            for _, l in ipairs(self._ringLines) do if l then l.Visible = false end end
            return
        end
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            for _, l in ipairs(self._ringLines) do if l then l.Visible = false end end
            return
        end
        while #self._ringLines < segs do
            table.insert(self._ringLines, newDraw("Line", { Thickness = 2, Visible = false }))
        end
        local center = hrp.Position - Vector3.new(0, 2.8, 0)
        local radius = 2.6 + math.sin(os.clock() * 3) * 0.2
        local spin = -os.clock() * 1.4
        local pts = {}
        for i = 0, segs - 1 do
            local ang = spin + (i / segs) * math.pi * 2
            pts[i + 1] = cam:WorldToViewportPoint(center + Vector3.new(math.cos(ang) * radius, 0, math.sin(ang) * radius))
        end
        for i = 1, segs do
            local l = self._ringLines[i]
            local p1, p2 = pts[i], pts[(i % segs) + 1]
            if l and p1.Z > 0 and p2.Z > 0 then
                l.From = Vector2.new(p1.X, p1.Y)
                l.To = Vector2.new(p2.X, p2.Y)
                l.Color = col
                l.Visible = true
            elseif l then
                l.Visible = false
            end
        end
    end

    function Visuals:setTrail(enabled)
        self.cfg.trail = enabled
        if self._trailInst then pcall(function() self._trailInst:Destroy() end) self._trailInst = nil end
        if not enabled then return end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local a0 = Instance.new("Attachment", hrp)
        a0.Position = Vector3.new(0, 1.2, 0)
        local a1 = Instance.new("Attachment", hrp)
        a1.Position = Vector3.new(0, -1.2, 0)
        local tr = Instance.new("Trail")
        tr.Name = "TempoHub_Trail"
        tr.Attachment0 = a0
        tr.Attachment1 = a1
        tr.Lifetime = 0.65
        tr.LightEmission = 0.8
        tr.Color = ColorSequence.new(self:_getColor(true))
        tr.Parent = hrp
        self._trailInst = tr
    end

    function Visuals:setClockTime(hour)
        if Util.Services.Lighting then
            if self._origClock == nil then self._origClock = Util.Services.Lighting.ClockTime end
            pcall(function() Util.Services.Lighting.ClockTime = hour end)
        end
    end

    function Visuals:setNoFog(enabled)
        self.cfg.noFog = enabled
        if Util.Services.Lighting then
            if enabled and self._origFogEnd == nil then self._origFogEnd = Util.Services.Lighting.FogEnd end
            pcall(function() Util.Services.Lighting.FogEnd = enabled and 1000000 or (self._origFogEnd or 1000) end)
        end
    end

    local ITEM_KEYWORDS = { "coin", "moeda", "chest", "bau", "fruit", "fruta", "gem", "diamond", "key", "chave", "phone", "celular", "drop", "gift", "present", "loot", "orb", "money", "cash" }

    function Visuals:clearItems()
        for inst, pack in pairs(self._itemTags) do
            if pack.gui then pcall(function() pack.gui:Destroy() end) end
            if pack.hl then pcall(function() pack.hl:Destroy() end) end
            self._itemTags[inst] = nil
        end
    end

    local function getItemAssetId(obj)
        local ok, id = pcall(function()
            if obj:IsA("Tool") and obj.TextureId ~= "" then return obj.TextureId:match("%d+") end
            if obj:IsA("MeshPart") and obj.MeshId ~= "" then return obj.MeshId:match("%d+") end
            local m = obj:FindFirstChildWhichIsA("SpecialMesh", true)
            if m and m.MeshId ~= "" then return m.MeshId:match("%d+") end
            local attr = obj:GetAttribute("ItemId") or obj:GetAttribute("ID") or obj:GetAttribute("Id")
            if attr then return tostring(attr) end
        end)
        return (ok and id and tostring(id)) or nil
    end

    function Visuals:getNearbyItems()
        local out = {}
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local myPos = (lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")) and lp.Character.HumanoidRootPart.Position or Vector3.new()
        for inst, pack in pairs(self._itemTags) do
            if inst and inst.Parent then
                local pos = inst:IsA("BasePart") and inst.Position or (inst:IsA("Model") and inst:GetPivot().Position)
                if pos then
                    table.insert(out, {
                        id = pack.id or 0,
                        assetId = pack.assetId,
                        inst = inst,
                        name = inst.Name,
                        pos = pos,
                        dist = math.floor((pos - myPos).Magnitude)
                    })
                end
            end
        end
        table.sort(out, function(a, b) return a.dist < b.dist end)
        return out
    end

    -- Puxa/coleta um item real no mapa (TouchInterest + ProximityPrompt + ClickDetector + Modo Coleta Real TP)
    function Visuals:pullItemInstance(inst)
        if not (inst and inst.Parent) then return false, "Item nao existe mais no mapa." end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local char = lp and lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp then return false, "Personagem nao encontrado." end

        local targetPart = inst:IsA("BasePart") and inst or inst:FindFirstChild("Handle") or (inst:IsA("Model") and inst.PrimaryPart) or inst:FindFirstChildWhichIsA("BasePart")
        local savedCF = nil

        -- Modo Coleta Real: vai ate o item por ~0.14s para o servidor validar distancia e depois volta!
        if self.cfg.itemRealCollectTp and targetPart then
            savedCF = hrp.CFrame
            pcall(function()
                hrp.CFrame = targetPart.CFrame + Vector3.new(0, 2.5, 0)
            end)
            task.wait(0.14)
        end

        local acted = false
        -- 1. Se for Tool solta no chao, tenta equipar direto no inventario
        if inst:IsA("Tool") and hum then
            pcall(function() hum:EquipTool(inst) acted = true end)
        end
        -- 2. Dispara ClickDetector (itens que precisa clicar com o mouse!)
        if fireclickdetector then
            if inst:IsA("ClickDetector") then
                pcall(fireclickdetector, inst) acted = true
            end
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("ClickDetector") then
                    pcall(fireclickdetector, d)
                    acted = true
                end
            end
        end
        -- 3. Dispara ProximityPrompt (itens de segurar/apertar E)
        if fireproximityprompt then
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    pcall(fireproximityprompt, d)
                    acted = true
                end
            end
        end
        -- 4. Dispara TouchInterest (moedas, orbes, frutas, drops)
        if targetPart then
            if firetouchinterest then
                pcall(function()
                    firetouchinterest(hrp, targetPart, 0)
                    task.wait(0.05)
                    firetouchinterest(hrp, targetPart, 1)
                    acted = true
                end)
            end
            if not self.cfg.itemRealCollectTp and not targetPart.Anchored then
                pcall(function() targetPart.CFrame = hrp.CFrame acted = true end)
            end
        end

        if savedCF and hrp and hrp.Parent then
            task.wait(0.06)
            pcall(function() hrp.CFrame = savedCF end)
            acted = true
        end

        return acted, acted and ("Coletado: " .. inst.Name) or "Item ancorado (ative 'Modo Coleta Real TP')."
    end

    function Visuals:pullItemByQuery(query)
        query = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if query == "" then return false, "Informe o #ID, AssetId ou Nome do item." end
        local numId = tonumber(query:gsub("^#", ""))
        local qLow = query:lower()

        for _, item in ipairs(self:getNearbyItems()) do
            if (numId and item.id == numId)
                or (item.assetId and tostring(item.assetId) == query)
                or item.name:lower():find(qLow, 1, true) then
                return self:pullItemInstance(item.inst)
            end
        end
        -- Busca direta no workspace mesmo se o radar estiver desligado (inclusive ocultos)
        for _, obj in ipairs(workspace:GetDescendants()) do
            if (obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("BasePart")) and not obj:FindFirstChildOfClass("Humanoid") then
                local aid = getItemAssetId(obj)
                if (aid and aid == query) or obj.Name:lower():find(qLow, 1, true) then
                    return self:pullItemInstance(obj)
                end
            end
        end
        return false, "Nenhum item encontrado no mapa com '" .. query .. "'."
    end

    function Visuals:scanAllWorkspaceItems()
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local myPos = (lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")) and lp.Character.HumanoidRootPart.Position or Vector3.new()
        local filt = tostring(self.cfg.itemFilter or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        local found = {}
        local seen = {}

        for _, obj in ipairs(workspace:GetDescendants()) do
            if #found >= 45 then break end
            if not seen[obj] and (obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("BasePart")) and not obj:FindFirstChildOfClass("Humanoid") then
                local ln = obj.Name:lower()
                local match = false
                if filt ~= "" then
                    match = (ln:find(filt, 1, true) ~= nil)
                elseif obj:IsA("Tool") then
                    match = true
                else
                    for _, kw in ipairs(ITEM_KEYWORDS) do
                        if ln:find(kw, 1, true) then match = true break end
                    end
                end
                if match then
                    local part = obj:IsA("BasePart") and obj or obj:FindFirstChild("Handle") or (obj:IsA("Model") and obj.PrimaryPart) or obj:FindFirstChildWhichIsA("BasePart")
                    if part then
                        local dist = math.floor((part.Position - myPos).Magnitude)
                        if dist <= self.cfg.itemMaxDist then
                            seen[obj] = true
                            local pack = self._itemTags[obj]
                            local idNum = (pack and pack.id) or (#found + 1)
                            table.insert(found, {
                                id = idNum,
                                assetId = getItemAssetId(obj),
                                inst = obj,
                                name = obj.Name,
                                pos = part.Position,
                                dist = dist
                            })
                        end
                    end
                end
            end
        end
        table.sort(found, function(a, b) return a.dist < b.dist end)
        return found
    end

    function Visuals:stopPullAll()
        self._pullingAll = false
    end

    function Visuals:startPullAllLoop(onDone)
        if self._pullingAll then return false, "Ja esta puxando itens!" end
        self._pullingAll = true
        task.spawn(function()
            local totalPulled = 0
            while self._alive and self._pullingAll do
                local list = self:scanAllWorkspaceItems()
                if #list == 0 then
                    task.wait(0.8)
                else
                    for _, item in ipairs(list) do
                        if not (self._alive and self._pullingAll) then break end
                        local ok = self:pullItemInstance(item.inst)
                        if ok then totalPulled = totalPulled + 1 end
                        task.wait(0.08)
                    end
                    task.wait(0.4)
                end
            end
            self._pullingAll = false
            if onDone then pcall(onDone, totalPulled) end
        end)
        return true, "Puxando todos os itens do mapa para voce!"
    end

    function Visuals:pullAllNearby()
        local count = 0
        for _, item in ipairs(self:getNearbyItems()) do
            if item.dist <= self.cfg.itemMaxDist then
                local ok = self:pullItemInstance(item.inst)
                if ok then count = count + 1 end
            end
        end
        return count
    end

    function Visuals:setNoCameraClip(enabled)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        if not lp then return end
        pcall(function()
            lp.DevCameraOcclusionMode = enabled and Enum.DevCameraOcclusionMode.Invisicam or Enum.DevCameraOcclusionMode.Zoom
        end)
    end

    function Visuals:setXRay(enabled)
        if not enabled then
            if self._xrayBackup then
                for p, oldT in pairs(self._xrayBackup) do
                    if p and p.Parent then pcall(function() p.LocalTransparencyModifier = oldT end) end
                end
                self._xrayBackup = nil
            end
            return
        end
        self._xrayBackup = {}
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Transparency < 0.5 and (not lp or not lp.Character or not d:IsDescendantOf(lp.Character)) then
                if not d.Parent:FindFirstChildOfClass("Humanoid") then
                    self._xrayBackup[d] = d.LocalTransparencyModifier
                    pcall(function() d.LocalTransparencyModifier = 0.68 end)
                end
            end
        end
    end

    -- Shaders & Ceu Cinematografico (Bloom + ColorCorrection + SunRays)
    function Visuals:applyShaderPreset(preset)
        local L = Util.Services.Lighting
        if not L then return end
        for _, inst in ipairs(self._shaderInsts) do pcall(function() inst:Destroy() end) end
        self._shaderInsts = {}

        if not self._shaderLightBackup then
            self._shaderLightBackup = {
                ClockTime = L.ClockTime, Brightness = L.Brightness,
                Ambient = L.Ambient, OutdoorAmbient = L.OutdoorAmbient,
                FogColor = L.FogColor, FogEnd = L.FogEnd
            }
        end

        if preset == "Original" then
            for k, v in pairs(self._shaderLightBackup) do pcall(function() L[k] = v end) end
            return
        end

        local function addFx(cls, props)
            local obj = Instance.new(cls)
            obj.Name = "TempoHub_Shader_" .. cls
            for k, v in pairs(props) do pcall(function() obj[k] = v end) end
            obj.Parent = L
            table.insert(self._shaderInsts, obj)
        end

        if preset == "Cyberpunk" then
            L.ClockTime = 22.5
            L.Brightness = 1.6
            L.Ambient = Color3.fromRGB(48, 26, 82)
            L.OutdoorAmbient = Color3.fromRGB(32, 48, 96)
            addFx("BloomEffect", { Intensity = 0.65, Size = 28, Threshold = 0.85 })
            addFx("ColorCorrectionEffect", { TintColor = Color3.fromRGB(220, 210, 255), Contrast = 0.18, Saturation = 0.28 })
        elseif preset == "Sunset" then
            L.ClockTime = 17.7
            L.Brightness = 2.1
            L.Ambient = Color3.fromRGB(95, 58, 42)
            L.OutdoorAmbient = Color3.fromRGB(145, 92, 62)
            addFx("BloomEffect", { Intensity = 0.45, Size = 24, Threshold = 0.9 })
            addFx("SunRaysEffect", { Intensity = 0.22, Spread = 0.85 })
            addFx("ColorCorrectionEffect", { TintColor = Color3.fromRGB(255, 232, 205), Contrast = 0.14, Saturation = 0.22 })
        elseif preset == "Winter" then
            L.ClockTime = 10.5
            L.Brightness = 2.3
            L.Ambient = Color3.fromRGB(115, 138, 168)
            L.OutdoorAmbient = Color3.fromRGB(148, 175, 205)
            addFx("BloomEffect", { Intensity = 0.35, Size = 20, Threshold = 0.95 })
            addFx("ColorCorrectionEffect", { TintColor = Color3.fromRGB(224, 240, 255), Contrast = 0.1, Saturation = -0.08 })
        elseif preset == "CleanDay" then
            L.ClockTime = 13.5
            L.Brightness = 2.5
            L.Ambient = Color3.fromRGB(140, 145, 155)
            L.OutdoorAmbient = Color3.fromRGB(155, 160, 170)
            L.FogEnd = 1000000
            addFx("ColorCorrectionEffect", { Contrast = 0.12, Saturation = 0.12 })
        end
    end

    -- Estudio Visual do Personagem (Client-Side: Material ForceField/Neon, Headless Visual e Aura)
    function Visuals:setBodyMaterial(mode)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local char = lp and lp.Character
        if not char then return end
        if mode == "Original" then
            if self._bodyBackup then
                for part, old in pairs(self._bodyBackup) do
                    if part and part.Parent then
                        pcall(function() part.Material = old.mat part.Color = old.col end)
                    end
                end
                self._bodyBackup = nil
            end
            return
        end
        if not self._bodyBackup then
            self._bodyBackup = {}
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
                    self._bodyBackup[d] = { mat = d.Material, col = d.Color }
                end
            end
        end
        local mat = (mode == "ForceField") and Enum.Material.ForceField or Enum.Material.Neon
        local col = self:_getColor(true)
        for part in pairs(self._bodyBackup) do
            if part and part.Parent then
                pcall(function() part.Material = mat part.Color = col end)
            end
        end
    end

    function Visuals:setHeadless(enabled)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local head = lp and lp.Character and lp.Character:FindFirstChild("Head")
        if not head then return end
        pcall(function()
            head.Transparency = enabled and 1 or 0
            local face = head:FindFirstChildOfClass("Decal")
            if face then face.Transparency = enabled and 1 or 0 end
        end)
    end

    function Visuals:setAura(enabled)
        if self._auraInst then pcall(function() self._auraInst:Destroy() end) self._auraInst = nil end
        if not enabled then return end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local pe = Instance.new("ParticleEmitter")
        pe.Name = "TempoHub_Aura"
        pe.Color = ColorSequence.new(self:_getColor(true))
        pe.LightEmission = 1
        pe.Rate = 24
        pe.Lifetime = NumberRange.new(0.8, 1.4)
        pe.Speed = NumberRange.new(1.5, 3.5)
        pe.SpreadAngle = Vector2.new(180, 180)
        pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0) })
        pe.Parent = hrp
        self._auraInst = pe
    end

    -- Camera Livre (Freecam: WASD + Q/E + Shift, zero roll via yaw/pitch separados)
    function Visuals:setFreecam(enabled)
        self.cfg.freecam = enabled
        local cam = workspace.CurrentCamera
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if self._freecamConn then self._freecamConn:Disconnect() self._freecamConn = nil end

        if not enabled then
            if cam then cam.CameraType = Enum.CameraType.Custom end
            if hrp then hrp.Anchored = false end
            return
        end
        if not cam then return end
        local pitch, yaw = cam.CFrame:ToEulerAnglesYXZ()
        local fcPos = cam.CFrame.Position
        cam.CameraType = Enum.CameraType.Scriptable
        if hrp then hrp.Anchored = true end

        local uis = Util.Services.UserInputService
        self._freecamConn = Util.Services.RunService.RenderStepped:Connect(function(dt)
            if not self.cfg.freecam then return end
            local delta = uis:GetMouseDelta()
            if uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                yaw = yaw - delta.X * 0.004
                pitch = math.clamp(pitch - delta.Y * 0.004, -1.48, 1.48)
            end
            local rotCF = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
            local spd = (self.cfg.freecamSpeed or 1.6) * (uis:IsKeyDown(Enum.KeyCode.LeftShift) and 110 or 45) * dt
            local move = Vector3.new()
            if uis:IsKeyDown(Enum.KeyCode.W) then move = move + rotCF.LookVector end
            if uis:IsKeyDown(Enum.KeyCode.S) then move = move - rotCF.LookVector end
            if uis:IsKeyDown(Enum.KeyCode.D) then move = move + rotCF.RightVector end
            if uis:IsKeyDown(Enum.KeyCode.A) then move = move - rotCF.RightVector end
            if uis:IsKeyDown(Enum.KeyCode.E) or uis:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
            if uis:IsKeyDown(Enum.KeyCode.Q) or uis:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0, 1, 0) end
            fcPos = fcPos + move * spd
            self._freecamCF = CFrame.new(fcPos) * rotCF
            cam.CFrame = self._freecamCF
        end)
    end

    function Visuals:setItemRadar(enabled)
        self.cfg.itemRadar = enabled
        self:clearItems()
        if not enabled then return end
        task.spawn(function()
            while self._alive and self.cfg.itemRadar do
                local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                local myPos = (lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")) and lp.Character.HumanoidRootPart.Position or nil
                local filt = tostring(self.cfg.itemFilter or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")

                -- Limpa itens que sumiram
                for inst, pack in pairs(self._itemTags) do
                    if not (inst and inst.Parent) then
                        if pack.gui then pcall(function() pack.gui:Destroy() end) end
                        if pack.hl then pcall(function() pack.hl:Destroy() end) end
                        self._itemTags[inst] = nil
                    end
                end

                local count = 0
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if count >= 45 then break end
                    if (obj:IsA("Tool") or obj:IsA("Model") or obj:IsA("BasePart")) and not obj:FindFirstChildOfClass("Humanoid") then
                        local ln = obj.Name:lower()
                        local match = false
                        if filt ~= "" then
                            match = (ln:find(filt, 1, true) ~= nil)
                        elseif obj:IsA("Tool") then
                            match = true
                        else
                            for _, kw in ipairs(ITEM_KEYWORDS) do
                                if ln:find(kw, 1, true) then match = true break end
                            end
                        end

                        if match then
                            local adornee = obj:IsA("BasePart") and obj or obj:FindFirstChild("Handle") or (obj:IsA("Model") and obj.PrimaryPart) or obj:FindFirstChildWhichIsA("BasePart")
                            if adornee and myPos then
                                local dist = (adornee.Position - myPos).Magnitude
                                if dist <= self.cfg.itemMaxDist then
                                    count = count + 1
                                    local pack = self._itemTags[obj]
                                    if not pack then
                                        self._itemSeq = self._itemSeq + 1
                                        local aid = getItemAssetId(obj)
                                        local bb = Instance.new("BillboardGui")
                                        bb.Name = "TempoHub_ItemTag"
                                        bb.Size = UDim2.new(0, 185, 0, 24)
                                        bb.StudsOffset = Vector3.new(0, 2.2, 0)
                                        bb.AlwaysOnTop = true
                                        bb.Adornee = adornee
                                        bb.Parent = adornee

                                        local lbl = Instance.new("TextLabel")
                                        lbl.Size = UDim2.new(1, 0, 1, 0)
                                        lbl.BackgroundTransparency = 1
                                        lbl.Font = Enum.Font.GothamBold
                                        lbl.TextSize = 11
                                        lbl.TextColor3 = Color3.fromRGB(250, 212, 92)
                                        lbl.TextStrokeTransparency = 0.2
                                        lbl.Parent = bb

                                        local hl = Instance.new("Highlight")
                                        hl.Name = "TempoHub_ItemHL"
                                        hl.FillColor = Color3.fromRGB(250, 206, 72)
                                        hl.OutlineColor = Color3.fromRGB(255, 240, 150)
                                        hl.FillTransparency = 0.7
                                        hl.Adornee = obj
                                        hl.Parent = obj

                                        pack = { id = self._itemSeq, assetId = aid, gui = bb, lbl = lbl, hl = hl }
                                        self._itemTags[obj] = pack
                                        if self.cfg.itemRareAlert and self._onRareItem then
                                            pcall(self._onRareItem, obj.Name, pack.id, math.floor(dist))
                                        end
                                    end
                                    if pack.lbl then
                                        local idTag = pack.assetId and ("#" .. tostring(pack.id) .. " | ID:" .. pack.assetId) or ("#" .. tostring(pack.id))
                                        pack.lbl.Text = string.format("[%s] %s (%dm)", idTag, obj.Name, math.floor(dist))
                                    end
                                    if self.cfg.itemAutoCollect and (not pack._lastPull or os.clock() - pack._lastPull > 1.8) then
                                        pack._lastPull = os.clock()
                                        task.spawn(function() self:pullItemInstance(obj) end)
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait(1.4)
            end
            self:clearItems()
        end)
    end

    function Visuals:_startLoop()
        local Players = Util.Services.Players
        if Players then
            table.insert(self._conns, Players.PlayerRemoving:Connect(function(p)
                self:_removePlayer(p)
            end))
        end

        table.insert(self._conns, Util.Services.RunService.RenderStepped:Connect(function()
            if not self._alive then return end
            local cam = workspace.CurrentCamera
            if not cam then return end
            local lp = Players and Players.LocalPlayer

            if self.cfg.lockFov then
                cam.FieldOfView = self.cfg.fov
            end

            local hatCol = self:_getColor(true)
            self:_updateChinaHat(cam, lp, hatCol)
            self:_updateFootRing(cam, lp, hatCol)
            if self._trailInst and self._trailInst.Parent and self.cfg.hatRainbow then
                self._trailInst.Color = ColorSequence.new(hatCol)
            end

            local espActive = self.cfg.enabled and (self.cfg.box or self.cfg.skeleton or self.cfg.name or self.cfg.health or self.cfg.tracer or self.cfg.chams)
            if not espActive or not Players then
                for _, e in pairs(self._espMap) do self:_hideEntry(e) end
                return
            end

            local mainCol = self:_getColor(false)
            local vpSize = cam.ViewportSize
            local myPos = (lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")) and lp.Character.HumanoidRootPart.Position or cam.CFrame.Position

            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= lp then
                    local e = self:_ensureEspEntry(plr)
                    local char = plr.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    local skipTeam = self.cfg.teamCheck and lp and lp.Team ~= nil and plr.Team == lp.Team

                    if not (char and hrp and hum and hum.Health > 0) or skipTeam then
                        self:_hideEntry(e)
                    else
                        local dist = (hrp.Position - myPos).Magnitude
                        if dist > self.cfg.maxDist then
                            self:_hideEntry(e)
                        else
                            -- Chams (Highlight)
                            if self.cfg.chams then
                                if not (e.chams and e.chams.Parent == char) then
                                    if e.chams then pcall(function() e.chams:Destroy() end) end
                                    local hl = Instance.new("Highlight")
                                    hl.Name = "TempoHub_Chams"
                                    hl.FillTransparency = 0.65
                                    hl.OutlineTransparency = 0
                                    hl.Adornee = char
                                    hl.Parent = char
                                    e.chams = hl
                                end
                                e.chams.FillColor = mainCol
                                e.chams.OutlineColor = mainCol
                                e.chams.Enabled = true
                            elseif e.chams then
                                e.chams.Enabled = false
                            end

                            local x, y, w, h = getCharBounds2D(cam, char)
                            if x then
                                -- Box 2D
                                if e.box and e.boxOut then
                                    if self.cfg.box then
                                        e.boxOut.Position = Vector2.new(x, y)
                                        e.boxOut.Size = Vector2.new(w, h)
                                        e.boxOut.Visible = true
                                        e.box.Position = Vector2.new(x, y)
                                        e.box.Size = Vector2.new(w, h)
                                        e.box.Color = mainCol
                                        e.box.Visible = true
                                    else
                                        e.box.Visible = false
                                        e.boxOut.Visible = false
                                    end
                                end

                                -- Barra de Vida
                                if e.hpBg and e.hpBar then
                                    if self.cfg.health then
                                        local ratio = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
                                        local bx = x - 5
                                        e.hpBg.From = Vector2.new(bx, y)
                                        e.hpBg.To = Vector2.new(bx, y + h)
                                        e.hpBg.Visible = true
                                        e.hpBar.From = Vector2.new(bx, y + h)
                                        e.hpBar.To = Vector2.new(bx, y + h - (h * ratio))
                                        e.hpBar.Color = Color3.fromRGB(math.floor(255 * (1 - ratio)), math.floor(235 * ratio), 60)
                                        e.hpBar.Visible = true
                                    else
                                        e.hpBg.Visible = false
                                        e.hpBar.Visible = false
                                    end
                                end

                                -- Nome + Distancia
                                if e.name then
                                    if self.cfg.name then
                                        local txt = self.cfg.distance
                                            and string.format("%s [%dm]", plr.DisplayName, math.floor(dist))
                                            or plr.DisplayName
                                        e.name.Text = txt
                                        e.name.Position = Vector2.new(x + w * 0.5, y - 16)
                                        e.name.Color = Color3.new(1, 1, 1)
                                        e.name.Visible = true
                                    else
                                        e.name.Visible = false
                                    end
                                end

                                -- Tracer
                                if e.tracer then
                                    if self.cfg.tracer then
                                        e.tracer.From = Vector2.new(vpSize.X * 0.5, vpSize.Y)
                                        e.tracer.To = Vector2.new(x + w * 0.5, y + h)
                                        e.tracer.Color = mainCol
                                        e.tracer.Visible = true
                                    else
                                        e.tracer.Visible = false
                                    end
                                end
                            else
                                if e.box then e.box.Visible = false end
                                if e.boxOut then e.boxOut.Visible = false end
                                if e.hpBg then e.hpBg.Visible = false end
                                if e.hpBar then e.hpBar.Visible = false end
                                if e.name then e.name.Visible = false end
                                if e.tracer then e.tracer.Visible = false end
                            end

                            -- Esqueleto (R15 ou R6)
                            if self.cfg.skeleton then
                                local boneDefs = char:FindFirstChild("UpperTorso") and BONES_R15 or BONES_R6
                                for i, line in ipairs(e.bones) do
                                    local pair = boneDefs[i]
                                    if pair and line then
                                        local pA = char:FindFirstChild(pair[1])
                                        local pB = char:FindFirstChild(pair[2])
                                        if pA and pB then
                                            local vA = cam:WorldToViewportPoint(pA.Position)
                                            local vB = cam:WorldToViewportPoint(pB.Position)
                                            if vA.Z > 0 and vB.Z > 0 then
                                                line.From = Vector2.new(vA.X, vA.Y)
                                                line.To = Vector2.new(vB.X, vB.Y)
                                                line.Color = mainCol
                                                line.Visible = true
                                            else
                                                line.Visible = false
                                            end
                                        else
                                            line.Visible = false
                                        end
                                    elseif line then
                                        line.Visible = false
                                    end
                                end
                            else
                                for _, line in ipairs(e.bones) do if line then line.Visible = false end end
                            end
                        end
                    end
                end
            end
        end))
    end

    function Visuals:destroy()
        self._alive = false
        self._pullingAll = false
        for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
        self._conns = {}
        for plr in pairs(self._espMap) do self:_removePlayer(plr) end
        self:clearItems()
        self:setFreecam(false)
        self:setBodyMaterial("Original")
        self:setHeadless(false)
        self:setAura(false)
        self:setNoCameraClip(false)
        self:setXRay(false)
        self:applyShaderPreset("Original")
        for _, l in ipairs(self._hatLines) do removeDraw(l) end
        for _, l in ipairs(self._ringLines) do removeDraw(l) end
        self._hatLines = {}
        self._ringLines = {}
        if self._hatPart then pcall(function() self._hatPart:Destroy() end) self._hatPart = nil end
        if self._trailInst then pcall(function() self._trailInst:Destroy() end) self._trailInst = nil end
    end

    return Visuals
end
