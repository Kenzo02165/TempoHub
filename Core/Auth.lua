return function(Util, BASE_URL)
    local Auth = {}
    Auth.__index = Auth

    local KEYAUTH_CFG = {
        name = "velych",
        ownerid = "WcuWDkywtH",
        version = "1.0",
        endpoints = {
            "https://keyauth.win/api/1.3/",
            "https://keyauth.win/api/1.2/",
            "https://keyauth.win/api/1.1/"
        }
    }

    -- Relay (Cloudflare Worker): a webhook do Discord fica guardada la, nunca neste arquivo
    local RELAY_URL = "https://tempohub-log.pvkis-pdc.workers.dev"
    local RELAY_TOKEN = "5irD84Ph9OEf1xaqMJbZWwkjCsQdeuYIXHT3tSLA"
    local DEFAULT_WEBHOOK = "" -- opcional: so para testes locais do Dono (nao coloque a real aqui)

    -- Identificadores do Dono (Key Principal + Usuarios do Dono)
    local OWNER_KEY_BYTES = {75,69,89,65,85,84,72,45,103,87,121,50,103,105,45,103,120,111,115,115,54,45,114,109,51,101,121,53,45,76,77,97,112,104,104,45,75,86,101,52,77,111,45,76,82,111,115,117,55}
    local function getOwnerKeyStr()
        local t = {}
        for i = 1, #OWNER_KEY_BYTES do t[i] = string.char(OWNER_KEY_BYTES[i]) end
        return table.concat(t)
    end
    local OWNER_KEY_HASH = Util.hash(getOwnerKeyStr())

    local OWNER_USERS = {
        ["kenzo"] = true,
        ["velych"] = true,
        ["pedromattos9876"] = true
    }

    local PROFILE_FILE = "TempoHub_Velych_Profile.json"

    local function buildQuery(params)
        local parts = {}
        for k, v in pairs(params) do
            table.insert(parts, Util.Services.HttpService:UrlEncode(tostring(k)) .. "=" .. Util.Services.HttpService:UrlEncode(tostring(v)))
        end
        return table.concat(parts, "&")
    end

    local function getHttpRequester()
        local env = (getgenv and getgenv()) or _G
        return request
            or http_request
            or (http and http.request)
            or (syn and syn.request)
            or env.request
            or env.http_request
    end

    local function tryDecodeJson(raw)
        if type(raw) ~= "string" or raw == "" then return nil end
        local trimmed = raw:gsub("^%s+", "")
        if trimmed:sub(1, 1) ~= "{" then return nil end
        local ok, decoded = pcall(function()
            return Util.Services.HttpService:JSONDecode(trimmed)
        end)
        if ok and type(decoded) == "table" then
            return decoded
        end
        return nil
    end

    local function isPremiumTierName(tierStr)
        local l = tostring(tierStr or ""):lower()
        return l:find("vip", 1, true) ~= nil
            or l:find("premium", 1, true) ~= nil
            or l:find("natal", 1, true) ~= nil
            or l:find("pro", 1, true) ~= nil
            or l:find("owner", 1, true) ~= nil
            or l:find("admin", 1, true) ~= nil
            or l:find("dono", 1, true) ~= nil
            or l:find("lifetime", 1, true) ~= nil
    end

    function Auth.new()
        local self = setmetatable({}, Auth)
        self.sessionid = nil
        self.initialized = false
        self.activeEndpoint = nil
        self.lastUser = ""
        self.hasLocalUser = false
        self.savedTheme = nil
        self.savedWallpaper = nil
        self.webhookUrl = DEFAULT_WEBHOOK
        self.savedOwnerFlag = false
        self.ownerHwid = ""
        self.securityLogs = {}
        self.currentAccount = nil
        self.announcement = "Velych x TempoHub • KeyAuth Conectado"
        self:load()
        return self
    end

    function Auth:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(PROFILE_FILE) then
                local data = Util.Services.HttpService:JSONDecode(readfile(PROFILE_FILE))
                if type(data) == "table" then
                    self.lastUser = data.lastUser or ""
                    self.hasLocalUser = (data.hasLocalUser == true) or (self.lastUser ~= "")
                    self.savedTheme = data.savedTheme
                    self.savedWallpaper = data.savedWallpaper
                    if type(data.webhookUrl) == "string" and data.webhookUrl ~= "" then
                        self.webhookUrl = data.webhookUrl
                    end
                    self.savedOwnerFlag = (data.savedOwnerFlag == true)
                    self.ownerHwid = data.ownerHwid or ""
                    if type(data.securityLogs) == "table" then
                        self.securityLogs = data.securityLogs
                    end
                end
            end
        end)
    end

    function Auth:save()
        if not writefile then return end
        pcall(function()
            writefile(PROFILE_FILE, Util.Services.HttpService:JSONEncode({
                lastUser = self.lastUser,
                hasLocalUser = self.hasLocalUser,
                savedTheme = self.savedTheme,
                savedWallpaper = self.savedWallpaper,
                webhookUrl = self.webhookUrl,
                savedOwnerFlag = self.savedOwnerFlag,
                ownerHwid = self.ownerHwid,
                securityLogs = self.securityLogs
            }))
        end)
    end

    function Auth:hasRegisteredAccount()
        return self.hasLocalUser
    end

    function Auth:addLocalLog(eventType, detail)
        table.insert(self.securityLogs, 1, {
            time = os.date("%d/%m %H:%M:%S"),
            event = eventType,
            detail = detail
        })
        while #self.securityLogs > 25 do
            table.remove(self.securityLogs)
        end
        self:save()
    end

    function Auth:sendTelemetry(eventType, accountOrUser, detected, extraMsg)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local rUser = lp and lp.Name or "Desconhecido"
        local rId = lp and tostring(lp.UserId) or "0"
        local hwid = Util.getHwid()
        local exec = Util.getExecutorName()
        local gName = (detected and detected.gameName) or "Desconhecido"
        local pId = (detected and tostring(detected.placeId)) or tostring(game.PlaceId)
        local jId = tostring(game.JobId or "")

        local hubUser = type(accountOrUser) == "table" and accountOrUser.username or tostring(accountOrUser or "?")
        local tier = type(accountOrUser) == "table" and accountOrUser.tier or "N/A"

        self:addLocalLog(eventType, string.format("%s (%s) • %s [%s]", hubUser, rUser, gName, hwid:sub(1, 10)))

        local reqFn = getHttpRequester()
        if not reqFn then return false end

        local relayReady = RELAY_URL:find("^https://") ~= nil and RELAY_TOKEN ~= "" and not RELAY_TOKEN:find("COLE_AQUI", 1, true)
        local directUrl = (self.webhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")

        if relayReady then
            local ok, res = pcall(reqFn, {
                Url = RELAY_URL,
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = Util.Services.HttpService:JSONEncode({
                    token = RELAY_TOKEN,
                    event = eventType,
                    hubUser = hubUser,
                    tier = tier,
                    roblox = rUser,
                    robloxId = rId,
                    game = gName,
                    placeId = pId,
                    jobId = jId,
                    executor = exec,
                    hwid = hwid,
                    extra = extraMsg or ""
                })
            })
            return ok and type(res) == "table" and res.StatusCode == 200
        end

        -- Fallback direto (somente se o Dono colocou uma webhook local na aba Admin)
        if directUrl == "" then return false end
        local isAlert = eventType:find("ALERTA", 1, true) ~= nil
        local embed = {
            title = isAlert and "ALERTA DE SEGURANCA / HWID" or "TempoHub • Acesso Registrado",
            color = isAlert and 15548997 or 5793266,
            fields = {
                { name = "Evento", value = eventType, inline = true },
                { name = "Usuario Hub / Plano", value = hubUser .. " (" .. tier .. ")", inline = true },
                { name = "Roblox", value = rUser .. " (`" .. rId .. "`)", inline = true },
                { name = "Jogo Atual", value = gName .. "\nPlaceId: `" .. pId .. "`", inline = true },
                { name = "Executor", value = exec, inline = true },
                { name = "HWID", value = "`" .. hwid .. "`", inline = false },
                { name = "JobId (Servidor)", value = "`" .. jId .. "`", inline = false }
            },
            footer = { text = "Velych // TempoHub Monitor" }
        }
        local ok = pcall(reqFn, {
            Url = directUrl,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = Util.Services.HttpService:JSONEncode({ username = "TempoHub Guard", embeds = { embed } })
        })
        return ok
    end

    function Auth:_request(params)
        local bodyStr = buildQuery(params)
        local reqFn = getHttpRequester()
        local lastDetail = "Sem resposta"
        local endpointsToTry = self.activeEndpoint and { self.activeEndpoint } or KEYAUTH_CFG.endpoints

        for _, ep in ipairs(endpointsToTry) do
            local okGet, getRes = pcall(function()
                return game:HttpGet(ep .. "?" .. bodyStr)
            end)
            if okGet and type(getRes) == "string" and getRes ~= "" then
                local decoded = tryDecodeJson(getRes)
                if decoded then
                    self.activeEndpoint = ep
                    return decoded, nil
                end
                lastDetail = getRes:gsub("<[^>]+>", " "):sub(1, 55)
            end

            if reqFn then
                local okReqGet, resGet = pcall(reqFn, { Url = ep .. "?" .. bodyStr, Method = "GET" })
                if okReqGet and type(resGet) == "table" and type(resGet.Body) == "string" and resGet.Body ~= "" then
                    local decoded = tryDecodeJson(resGet.Body)
                    if decoded then
                        self.activeEndpoint = ep
                        return decoded, nil
                    end
                    lastDetail = "HTTP " .. tostring(resGet.StatusCode or "?") .. ": " .. resGet.Body:gsub("<[^>]+>", " "):sub(1, 45)
                end

                local okReqPost, resPost = pcall(reqFn, {
                    Url = ep,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/x-www-form-urlencoded" },
                    Body = bodyStr
                })
                if okReqPost and type(resPost) == "table" and type(resPost.Body) == "string" and resPost.Body ~= "" then
                    local decoded = tryDecodeJson(resPost.Body)
                    if decoded then
                        self.activeEndpoint = ep
                        return decoded, nil
                    end
                    lastDetail = "HTTP " .. tostring(resPost.StatusCode or "?") .. ": " .. resPost.Body:gsub("<[^>]+>", " "):sub(1, 45)
                end
            end
        end

        if lastDetail:find("KeyAuth_Invalid", 1, true) then
            return nil, "App '" .. KEYAUTH_CFG.name .. "' nao encontrado no KeyAuth."
        end
        return nil, "Erro KeyAuth (" .. lastDetail .. ")"
    end

    function Auth:initSession(force)
        if force then self.activeEndpoint = nil end
        if self.initialized and self.sessionid and not force then
            return true, self.sessionid
        end

        local data, err = self:_request({
            type = "init",
            ver = KEYAUTH_CFG.version,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })
        if not data then return false, err end
        if data.success ~= true or type(data.sessionid) ~= "string" or data.sessionid == "" then
            return false, tostring(data.message or "Falha ao inicializar KeyAuth.")
        end

        self.sessionid = data.sessionid
        self.initialized = true

        local bl = self:_request({
            type = "checkblacklist",
            hwid = Util.getHwid(),
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })
        if bl and bl.success == true then
            self.sessionid = nil
            self.initialized = false
            return false, "Dispositivo bloqueado (Blacklist)."
        end

        return true, self.sessionid
    end

    function Auth:_buildAccount(username, rawKey, data)
        local info = (type(data.info) == "table") and data.info or {}
        local subs = (type(info.subscriptions) == "table") and info.subscriptions or {}
        local firstSub = subs[1] or {}
        local expNum = tonumber(firstSub.expiry) or 0
        if expNum > 4102444800 then expNum = 0 end

        local uname = info.username or username
        local subName = tostring(firstSub.subscription or "default")
        local keyMatch = rawKey and (Util.hash(rawKey) == OWNER_KEY_HASH)
        local isOwner = keyMatch
            or OWNER_USERS[uname:lower()]
            or (self.savedOwnerFlag and self.ownerHwid == Util.getHwid())
            or (subName:lower():find("owner", 1, true) ~= nil)

        local isPremium = isOwner or isPremiumTierName(subName)
        local displayTier = isOwner and "Dono (Owner)" or subName

        if isOwner then
            self.savedOwnerFlag = true
            self.ownerHwid = Util.getHwid()
        end

        return {
            username = uname,
            tier = displayTier,
            rawSub = subName,
            isOwner = isOwner,
            isPremium = isPremium,
            expiresAt = expNum,
            activatedAt = tonumber(info.createdate) or os.time(),
            key = (rawKey and rawKey ~= "") and rawKey or "KEYAUTH-VINCULADA",
            hwid = info.hwid or Util.getHwid()
        }
    end

    function Auth:register(username, password, rawKey, detected)
        local user = (username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = password or ""
        local key = (rawKey or ""):gsub("^%s+", ""):gsub("%s+$", "")

        if #user < 3 then return false, "Usuario deve ter pelo menos 3 caracteres." end
        if #pass < 4 then return false, "Senha deve ter pelo menos 4 caracteres." end
        if key == "" then return false, "Informe sua Key do KeyAuth." end

        -- Guard da Key do Dono (WRAD / HWID)
        if Util.hash(key) == OWNER_KEY_HASH and not OWNER_USERS[user:lower()] then
            self:sendTelemetry("ALERTA: Tentativa de uso da Key do Dono!", user, detected, "Usuario tentou registrar usando a Key do Dono.")
            return false, "Key exclusiva do Dono! Tentativa registrada."
        end

        local okInit, initErr = self:initSession(false)
        if not okInit then return false, initErr end

        local data, err = self:_request({
            type = "register",
            username = user,
            pass = pass,
            key = key,
            hwid = Util.getHwid(),
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })

        if data and not data.success and tostring(data.message):lower():find("session", 1, true) then
            if self:initSession(true) then
                data, err = self:_request({
                    type = "register",
                    username = user,
                    pass = pass,
                    key = key,
                    hwid = Util.getHwid(),
                    sessionid = self.sessionid,
                    name = KEYAUTH_CFG.name,
                    ownerid = KEYAUTH_CFG.ownerid
                })
            end
        end

        if not data then return false, err end
        if data.success ~= true or type(data.info) ~= "table" then
            local msg = tostring(data.message or "Erro ao registrar no KeyAuth.")
            if msg:lower():find("hwid", 1, true) or Util.hash(key) == OWNER_KEY_HASH then
                self:sendTelemetry("ALERTA HWID / Key no Registro", user, detected, msg)
            end
            return false, msg
        end

        local acc = self:_buildAccount(user, key, data)
        self.lastUser = acc.username
        self.hasLocalUser = true
        self.currentAccount = acc
        self:save()
        self:sendTelemetry("Registro Concluido", acc, detected)
        return true, acc
    end

    function Auth:login(username, password, detected)
        local user = (username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = password or ""
        if user == "" or pass == "" then
            return false, "Preencha usuario e senha."
        end

        local okInit, initErr = self:initSession(false)
        if not okInit then return false, initErr end

        local data, err = self:_request({
            type = "login",
            username = user,
            pass = pass,
            hwid = Util.getHwid(),
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })

        if data and not data.success and tostring(data.message):lower():find("session", 1, true) then
            if self:initSession(true) then
                data, err = self:_request({
                    type = "login",
                    username = user,
                    pass = pass,
                    hwid = Util.getHwid(),
                    sessionid = self.sessionid,
                    name = KEYAUTH_CFG.name,
                    ownerid = KEYAUTH_CFG.ownerid
                })
            end
        end

        if not data then return false, err end
        if data.success ~= true or type(data.info) ~= "table" then
            local msg = tostring(data.message or "Usuario ou senha invalidos.")
            if msg:lower():find("hwid", 1, true) or OWNER_USERS[user:lower()] then
                self:sendTelemetry("ALERTA HWID / Login Negado", user, detected, msg)
            end
            return false, msg
        end

        local acc = self:_buildAccount(user, nil, data)
        self.lastUser = acc.username
        self.hasLocalUser = true
        self.currentAccount = acc
        self:save()
        self:sendTelemetry("Login Efetuado", acc, detected)
        return true, acc
    end

    function Auth:verifyActiveSession()
        if not self.initialized or not self.sessionid then
            return false, "Sessao invalida."
        end
        local data = self:_request({
            type = "check",
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })
        if not data then return true, "OfflineGrace" end
        if data.success ~= true then
            return false, tostring(data.message or "Sessao expirada ou revogada.")
        end
        return true, "OK"
    end

    function Auth:sendHeartbeat(account, detected, versionStr)
        local reqFn = getHttpRequester()
        if not reqFn then return false end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local ok = pcall(reqFn, {
            Url = RELAY_URL .. "/heartbeat",
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = Util.Services.HttpService:JSONEncode({
                token = RELAY_TOKEN,
                hubUser = (account and account.username) or "?",
                roblox = lp and lp.Name or "?",
                game = (detected and detected.gameName) or "Roblox",
                executor = Util.getExecutorName(),
                hwid = Util.getHwid(),
                version = tostring(versionStr or "3.2")
            })
        })
        return ok
    end

    function Auth:checkRemoteBan(remoteConfig, account)
        if account and account.isOwner then return false, nil end
        if type(remoteConfig) ~= "table" or type(remoteConfig.banned) ~= "table" then
            return false, nil
        end
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local checks = {
            Util.getHwid():lower(),
            lp and lp.Name:lower() or "",
            (account and account.username and account.username:lower()) or ""
        }
        for _, entry in ipairs(remoteConfig.banned) do
            if type(entry) == "table" and entry.target then
                local t = tostring(entry.target):lower()
                for _, c in ipairs(checks) do
                    if c ~= "" and c == t then
                        return true, tostring(entry.reason or "Acesso bloqueado pelo administrador.")
                    end
                end
            end
        end
        return false, nil
    end

    return Auth
end
