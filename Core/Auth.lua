-- TempoHub v3.5 // Auth seguro
-- O login passa pelo servidor (Cloudflare Worker), que confere a senha no KeyAuth e
-- devolve um token assinado. Nenhuma key, senha de Dono ou token secreto fica neste arquivo.
return function(Util, BASE_URL, HUB_VERSION)
    local Auth = {}
    Auth.__index = Auth

    local RELAY_URL = "https://tempohub-log.pvkis-pdc.workers.dev"
    local PROFILE_FILE = "TempoHub_Velych_Profile.json"

    local function getHttpRequester()
        local env = (getgenv and getgenv()) or _G
        return request
            or http_request
            or (http and http.request)
            or (syn and syn.request)
            or env.request
            or env.http_request
    end

    local function postJson(path, body)
        local reqFn = getHttpRequester()
        if not reqFn then
            return nil, "Seu executor nao suporta requisicoes HTTP (request)."
        end
        local okEnc, encoded = pcall(function()
            return Util.Services.HttpService:JSONEncode(body)
        end)
        if not okEnc then return nil, "Falha ao montar a requisicao." end

        local ok, res = pcall(reqFn, {
            Url = RELAY_URL .. path,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = encoded
        })
        if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then
            return nil, "Servidor TempoHub indisponivel. Tente novamente."
        end
        local okDec, decoded = pcall(function()
            return Util.Services.HttpService:JSONDecode(res.Body)
        end)
        if not okDec or type(decoded) ~= "table" then
            return nil, "Resposta invalida do servidor (HTTP " .. tostring(res.StatusCode) .. ")."
        end
        return decoded, nil
    end

    local function clientInfo(detected)
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        return {
            hwid = Util.getHwid(),
            roblox = lp and lp.Name or "?",
            robloxId = lp and tostring(lp.UserId) or "0",
            game = (detected and detected.gameName) or "Roblox",
            placeId = tostring(game.PlaceId),
            jobId = tostring(game.JobId or ""),
            executor = Util.getExecutorName(),
            version = tostring(HUB_VERSION or "3.5")
        }
    end

    function Auth.new()
        local self = setmetatable({}, Auth)
        self.lastUser = ""
        self.hasLocalUser = false
        self.savedTheme = nil
        self.savedWallpaper = nil
        self.securityLogs = {}
        self.currentAccount = nil
        self.token = nil
        self:load()
        return self
    end

    function Auth:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(PROFILE_FILE) then
                local data = Util.Services.HttpService:JSONDecode(readfile(PROFILE_FILE))
                if type(data) == "table" then
                    self.lastUser = tostring(data.lastUser or "")
                    self.hasLocalUser = (data.hasLocalUser == true) or (self.lastUser ~= "")
                    self.savedTheme = data.savedTheme
                    self.savedWallpaper = data.savedWallpaper
                    if type(data.securityLogs) == "table" then
                        self.securityLogs = data.securityLogs
                    end
                end
            end
        end)
    end

    -- Salva so preferencias. Token e flags de Dono NUNCA vao para o disco.
    function Auth:save()
        if not writefile then return end
        pcall(function()
            writefile(PROFILE_FILE, Util.Services.HttpService:JSONEncode({
                lastUser = self.lastUser,
                hasLocalUser = self.hasLocalUser,
                savedTheme = self.savedTheme,
                savedWallpaper = self.savedWallpaper,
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
            event = tostring(eventType),
            detail = tostring(detail or "")
        })
        while #self.securityLogs > 25 do
            table.remove(self.securityLogs)
        end
        self:save()
    end

    function Auth:_finishLogin(data, rawKey)
        local a = data.account or {}
        local acc = {
            username = tostring(a.username or "?"),
            tier = tostring(a.tier or "default"),
            isOwner = (a.isOwner == true),
            isPremium = (a.isPremium == true),
            expiresAt = tonumber(a.expiresAt) or 0,
            activatedAt = tonumber(a.createdAt) or os.time(),
            key = (rawKey and rawKey ~= "") and rawKey or "KEYAUTH-VINCULADA",
            hwid = Util.getHwid(),
            hubToken = data.token
        }
        self.token = data.token
        self.currentAccount = acc
        self.lastUser = acc.username
        self.hasLocalUser = true
        self:save()
        self:addLocalLog("Login", acc.username .. " (" .. acc.tier .. ")")
        return acc
    end

    function Auth:register(username, password, rawKey, detected)
        local user = tostring(username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = tostring(password or "")
        local key = tostring(rawKey or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if #user < 3 then return false, "Usuario deve ter pelo menos 3 caracteres." end
        if #pass < 4 then return false, "Senha deve ter pelo menos 4 caracteres." end
        if key == "" then return false, "Informe sua Key do KeyAuth." end

        local body = clientInfo(detected)
        body.username = user
        body.password = pass
        body.key = key

        local data, err = postJson("/auth/register", body)
        if not data then return false, err end
        if data.ok ~= true or type(data.token) ~= "string" then
            return false, tostring(data.error or "Falha ao registrar.")
        end
        return true, self:_finishLogin(data, key)
    end

    function Auth:login(username, password, detected)
        local user = tostring(username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = tostring(password or "")
        if user == "" or pass == "" then
            return false, "Preencha usuario e senha."
        end

        local body = clientInfo(detected)
        body.username = user
        body.password = pass

        local data, err = postJson("/auth/login", body)
        if not data then return false, err end
        if data.ok ~= true or type(data.token) ~= "string" then
            return false, tostring(data.error or "Usuario ou senha invalidos.")
        end
        return true, self:_finishLogin(data, nil)
    end

    -- Revalida a sessao no servidor (ban, manutencao, licenca) e renova o token.
    function Auth:verifyActiveSession()
        if not self.token then return false, "Sessao invalida." end
        local data = postJson("/auth/check", { auth = self.token })
        if not data then
            return true, "OfflineGrace" -- sem internet momentanea: nao derruba o usuario
        end
        if data.ok ~= true then
            return false, tostring(data.error or "Sessao expirada.")
        end
        if type(data.token) == "string" then
            self.token = data.token
            if self.currentAccount then self.currentAccount.hubToken = data.token end
        end
        return true, "OK"
    end

    function Auth:sendTelemetry(eventType, account, detected, extraMsg)
        self:addLocalLog(eventType, extraMsg or "")
        if not self.token then return false end
        local body = clientInfo(detected)
        body.auth = self.token
        body.event = tostring(eventType)
        body.extra = tostring(extraMsg or "")
        local data = postJson("/log", body)
        return data ~= nil and data.ok == true
    end

    function Auth:sendHeartbeat(account, detected, versionStr)
        if not self.token then return false end
        local info = clientInfo(detected)
        local data = postJson("/heartbeat", {
            auth = self.token,
            roblox = info.roblox,
            game = info.game,
            executor = info.executor,
            version = tostring(versionStr or HUB_VERSION or "3.5")
        })
        return data ~= nil and data.ok == true
    end

    function Auth:reportEvent(kind)
        if not self.token then return end
        task.spawn(function()
            postJson("/stats/event", { auth = self.token, kind = tostring(kind) })
        end)
    end

    -- Bans agora sao verificados no servidor (login e /auth/check). Mantido por compatibilidade.
    function Auth:checkRemoteBan()
        return false, nil
    end

    return Auth
end
