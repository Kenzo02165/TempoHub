return function(Util)
    local ProfileMgr = {}
    ProfileMgr.__index = ProfileMgr

    local FILE_NAME = "TempoHub_GameProfiles.json"

    local DEFAULT_KEYBINDS = {
        ToggleMenu = "RightShift",
        PanicHide = "End",
        SelfDestruct = "Delete",
        AutoClick = "F6",
        Fly = "F7",
        Noclip = "F8",
        PlayerEsp = "F9"
    }

    function ProfileMgr.new()
        local self = setmetatable({}, ProfileMgr)
        self.data = {
            keybinds = {},
            watermark = true,
            activeHud = true,
            streamerMode = false,
            miniPlayer = true,
            uiSfx = true,
            uiScale = 1.0,
            uiOpacity = 0.22,
            voiceName = "Aoede",
            welcomeVoice = true,
            bgEffect = "NeonOrbs",
            radioSync = false,
            unlockMouse = true,
            staffDetector = false,
            staffAutoHop = false,
            autoReinject = true,
            autoCloudBackup = false,
            lang = "PT",
            savedServers = {},
            savedScripts = {},
            slots = {},
            games = {}
        }
        for k, v in pairs(DEFAULT_KEYBINDS) do
            self.data.keybinds[k] = v
        end
        self:load()
        return self
    end

    function ProfileMgr:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(FILE_NAME) then
                local dec = Util.Services.HttpService:JSONDecode(readfile(FILE_NAME))
                if type(dec) == "table" then
                    if type(dec.keybinds) == "table" then
                        for k, v in pairs(dec.keybinds) do
                            self.data.keybinds[k] = tostring(v)
                        end
                    end
                    if dec.watermark ~= nil then
                        self.data.watermark = (dec.watermark == true)
                    end
                    if dec.activeHud ~= nil then
                        self.data.activeHud = (dec.activeHud == true)
                    end
                    if tonumber(dec.uiScale) then
                        self.data.uiScale = math.clamp(tonumber(dec.uiScale), 0.8, 1.2)
                    end
                    if tonumber(dec.uiOpacity) then
                        self.data.uiOpacity = math.clamp(tonumber(dec.uiOpacity), 0.08, 0.72)
                    end
                    if type(dec.voiceName) == "string" then
                        self.data.voiceName = dec.voiceName
                    end
                    if dec.welcomeVoice ~= nil then
                        self.data.welcomeVoice = (dec.welcomeVoice == true)
                    end
                    if type(dec.slots) == "table" then
                        self.data.slots = dec.slots
                    end
                    if dec.streamerMode ~= nil then
                        self.data.streamerMode = (dec.streamerMode == true)
                    end
                    if dec.miniPlayer ~= nil then
                        self.data.miniPlayer = (dec.miniPlayer == true)
                    end
                    if dec.uiSfx ~= nil then
                        self.data.uiSfx = (dec.uiSfx == true)
                    end
                    if type(dec.bgEffect) == "string" then
                        self.data.bgEffect = dec.bgEffect
                    end
                    if dec.radioSync ~= nil then
                        self.data.radioSync = (dec.radioSync == true)
                    end
                    if dec.unlockMouse ~= nil then
                        self.data.unlockMouse = (dec.unlockMouse == true)
                    end
                    if dec.staffDetector ~= nil then
                        self.data.staffDetector = (dec.staffDetector == true)
                    end
                    if dec.staffAutoHop ~= nil then
                        self.data.staffAutoHop = (dec.staffAutoHop == true)
                    end
                    if dec.autoReinject ~= nil then
                        self.data.autoReinject = (dec.autoReinject == true)
                    end
                    if dec.autoCloudBackup ~= nil then
                        self.data.autoCloudBackup = (dec.autoCloudBackup == true)
                    end
                    if type(dec.lang) == "string" then
                        self.data.lang = dec.lang
                    end
                    if type(dec.savedServers) == "table" then
                        self.data.savedServers = dec.savedServers
                    end
                    if type(dec.savedScripts) == "table" then
                        self.data.savedScripts = dec.savedScripts
                    end
                    if type(dec.games) == "table" then
                        self.data.games = dec.games
                    end
                end
            end
        end)
    end

    function ProfileMgr:save()
        if not writefile then return end
        pcall(function()
            writefile(FILE_NAME, Util.Services.HttpService:JSONEncode(self.data))
        end)
    end

    function ProfileMgr:getGameProfile(placeId)
        local key = tostring(placeId or game.PlaceId)
        if type(self.data.games[key]) ~= "table" then
            self.data.games[key] = {
                walkSpeed = 16,
                jumpPower = 50,
                flySpeed = 60,
                autoClickCps = 18,
                waypoints = {}
            }
        end
        if type(self.data.games[key].waypoints) ~= "table" then
            self.data.games[key].waypoints = {}
        end
        return self.data.games[key]
    end

    function ProfileMgr:setGameSetting(placeId, field, value)
        local prof = self:getGameProfile(placeId)
        prof[field] = value
        self:save()
    end

    function ProfileMgr:addWaypoint(placeId, name, vec3)
        name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then name = "Ponto #" .. tostring(#self:getGameProfile(placeId).waypoints + 1) end
        local prof = self:getGameProfile(placeId)
        table.insert(prof.waypoints, {
            name = name,
            x = math.floor(vec3.X * 10 + 0.5) / 10,
            y = math.floor(vec3.Y * 10 + 0.5) / 10,
            z = math.floor(vec3.Z * 10 + 0.5) / 10
        })
        self:save()
        return prof.waypoints[#prof.waypoints]
    end

    function ProfileMgr:removeWaypoint(placeId, idx)
        local prof = self:getGameProfile(placeId)
        table.remove(prof.waypoints, idx)
        self:save()
    end

    function ProfileMgr:addSavedServer(label, placeId, jobId, gameName)
        label = tostring(label or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if label == "" then label = tostring(gameName or "Servidor") .. " #" .. tostring(#self.data.savedServers + 1) end
        table.insert(self.data.savedServers, 1, {
            label = label,
            placeId = placeId,
            jobId = tostring(jobId or ""),
            gameName = tostring(gameName or "Roblox")
        })
        while #self.data.savedServers > 12 do table.remove(self.data.savedServers) end
        self:save()
        return self.data.savedServers[1]
    end

    function ProfileMgr:clearSavedServers()
        self.data.savedServers = {}
        self:save()
    end

    function ProfileMgr:saveScript(name, code)
        name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        code = tostring(code or "")
        if code:gsub("%s+", "") == "" then return false, "Script vazio." end
        if name == "" then name = "Script #" .. tostring(#self.data.savedScripts + 1) end
        if type(self.data.savedScripts) ~= "table" then self.data.savedScripts = {} end
        for i, s in ipairs(self.data.savedScripts) do
            if s.name == name then
                s.code = code
                self:save()
                return true, name
            end
        end
        table.insert(self.data.savedScripts, 1, { name = name, code = code })
        while #self.data.savedScripts > 20 do table.remove(self.data.savedScripts) end
        self:save()
        return true, name
    end

    function ProfileMgr:deleteScript(name)
        if type(self.data.savedScripts) ~= "table" then return end
        for i, s in ipairs(self.data.savedScripts) do
            if s.name == name then
                table.remove(self.data.savedScripts, i)
                self:save()
                return
            end
        end
    end

    function ProfileMgr:getKeybind(action)
        local name = self.data.keybinds[action] or DEFAULT_KEYBINDS[action]
        local ok, kc = pcall(function() return Enum.KeyCode[name] end)
        return ok and kc or nil, name
    end

    function ProfileMgr:setKeybind(action, keyCode)
        if not keyCode then return end
        self.data.keybinds[action] = keyCode.Name
        self:save()
    end

    function ProfileMgr:exportCode(extraMeta)
        local payload = {
            v = 1,
            keybinds = self.data.keybinds,
            watermark = self.data.watermark,
            activeHud = self.data.activeHud,
            streamerMode = self.data.streamerMode,
            miniPlayer = self.data.miniPlayer,
            uiSfx = self.data.uiSfx,
            uiScale = self.data.uiScale,
            uiOpacity = self.data.uiOpacity,
            voiceName = self.data.voiceName,
            welcomeVoice = self.data.welcomeVoice,
            bgEffect = self.data.bgEffect,
            radioSync = self.data.radioSync,
            lang = self.data.lang,
            games = self.data.games,
            meta = extraMeta or {}
        }
        local json = Util.Services.HttpService:JSONEncode(payload)
        local hex = {}
        for i = 1, #json do
            hex[i] = string.format("%02X", string.byte(json, i))
        end
        return "VELYCH1-" .. table.concat(hex)
    end

    function ProfileMgr:importCode(code)
        code = tostring(code or ""):gsub("%s+", "")
        if code:sub(1, 8) ~= "VELYCH1-" then
            return false, "Codigo invalido (precisa comecar com VELYCH1-)."
        end
        local hex = code:sub(9)
        if #hex == 0 or (#hex % 2 ~= 0) then
            return false, "Codigo corrompido."
        end
        local bytes = {}
        for i = 1, #hex, 2 do
            local n = tonumber(hex:sub(i, i + 1), 16)
            if not n then return false, "Codigo corrompido." end
            bytes[#bytes + 1] = string.char(n)
        end
        local ok, dec = pcall(function()
            return Util.Services.HttpService:JSONDecode(table.concat(bytes))
        end)
        if not ok or type(dec) ~= "table" then
            return false, "Falha ao ler configuracao."
        end
        if type(dec.keybinds) == "table" then
            for k, v in pairs(dec.keybinds) do self.data.keybinds[k] = tostring(v) end
        end
        if dec.watermark ~= nil then self.data.watermark = (dec.watermark == true) end
        if dec.activeHud ~= nil then self.data.activeHud = (dec.activeHud == true) end
        if dec.streamerMode ~= nil then self.data.streamerMode = (dec.streamerMode == true) end
        if dec.miniPlayer ~= nil then self.data.miniPlayer = (dec.miniPlayer == true) end
        if dec.uiSfx ~= nil then self.data.uiSfx = (dec.uiSfx == true) end
        if tonumber(dec.uiScale) then self.data.uiScale = math.clamp(tonumber(dec.uiScale), 0.8, 1.2) end
        if tonumber(dec.uiOpacity) then self.data.uiOpacity = math.clamp(tonumber(dec.uiOpacity), 0.08, 0.72) end
        if type(dec.voiceName) == "string" then self.data.voiceName = dec.voiceName end
        if dec.welcomeVoice ~= nil then self.data.welcomeVoice = (dec.welcomeVoice == true) end
        if type(dec.bgEffect) == "string" then self.data.bgEffect = dec.bgEffect end
        if dec.radioSync ~= nil then self.data.radioSync = (dec.radioSync == true) end
        if type(dec.lang) == "string" then self.data.lang = dec.lang end
        if type(dec.games) == "table" then self.data.games = dec.games end
        self:save()
        return true, dec.meta or {}
    end

    return ProfileMgr
end
