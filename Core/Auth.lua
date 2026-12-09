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

    function Auth.new()
        local self = setmetatable({}, Auth)
        self.sessionid = nil
        self.initialized = false
        self.activeEndpoint = nil
        self.lastUser = ""
        self.hasLocalUser = false
        self.savedTheme = nil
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
                savedTheme = self.savedTheme
            }))
        end)
    end

    function Auth:hasRegisteredAccount()
        return self.hasLocalUser
    end

    function Auth:_request(params)
        local bodyStr = buildQuery(params)
        local reqFn = getHttpRequester()
        local lastDetail = "Sem resposta"
        local endpointsToTry = self.activeEndpoint and { self.activeEndpoint } or KEYAUTH_CFG.endpoints

        for _, ep in ipairs(endpointsToTry) do
            -- 1. GET via game:HttpGet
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

            -- 2. GET e POST via request/http_request
            if reqFn then
                local okReqGet, resGet = pcall(reqFn, {
                    Url = ep .. "?" .. bodyStr,
                    Method = "GET"
                })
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
        if force then
            self.activeEndpoint = nil
        end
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
        if expNum > 4102444800 then
            expNum = 0 -- trata datas muito distantes/lifetime como vitalicia
        end
        return {
            username = info.username or username,
            tier = tostring(firstSub.subscription or "VIP"),
            expiresAt = expNum,
            activatedAt = tonumber(info.createdate) or os.time(),
            key = (rawKey and rawKey ~= "") and rawKey or "KEYAUTH-VINCULADA",
            hwid = info.hwid or Util.getHwid()
        }
    end

    function Auth:register(username, password, rawKey)
        local user = (username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = password or ""
        local key = (rawKey or ""):gsub("^%s+", ""):gsub("%s+$", "")

        if #user < 3 then return false, "Usuario deve ter pelo menos 3 caracteres." end
        if #pass < 4 then return false, "Senha deve ter pelo menos 4 caracteres." end
        if key == "" then return false, "Informe sua Key do KeyAuth." end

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
            return false, tostring(data.message or "Erro ao registrar no KeyAuth.")
        end

        local acc = self:_buildAccount(user, key, data)
        self.lastUser = acc.username
        self.hasLocalUser = true
        self.currentAccount = acc
        self:save()
        return true, acc
    end

    function Auth:login(username, password)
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
            return false, tostring(data.message or "Usuario ou senha invalidos.")
        end

        local acc = self:_buildAccount(user, nil, data)
        self.lastUser = acc.username
        self.hasLocalUser = true
        self.currentAccount = acc
        self:save()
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
        if not data then
            return true, "OfflineGrace"
        end
        if data.success ~= true then
            return false, tostring(data.message or "Sessao expirada ou revogada.")
        end
        return true, "OK"
    end

    return Auth
end
