-- TempoHub v3.5 // Chat, Nuvem e Enquetes
-- Usa o token assinado da sessao (account.hubToken). Nao existe mais token publico.
return function(Util)
    local CloudMod = {}

    local RELAY_URL = "https://tempohub-log.pvkis-pdc.workers.dev"

    local function getReq()
        local env = (getgenv and getgenv()) or _G
        return request or http_request or (http and http.request) or (syn and syn.request) or env.request or env.http_request
    end

    local function decode(raw)
        if type(raw) ~= "string" or raw:sub(1, 1) ~= "{" then return nil end
        local ok, dec = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
        return ok and type(dec) == "table" and dec or nil
    end

    local function postJson(path, account, bodyTbl)
        local reqFn = getReq()
        if not reqFn then return false, nil, "Executor sem suporte a HTTP POST." end
        if not (account and account.hubToken) then return false, nil, "Faca login novamente." end
        bodyTbl.auth = account.hubToken
        local ok, res = pcall(reqFn, {
            Url = RELAY_URL .. path,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = Util.Services.HttpService:JSONEncode(bodyTbl)
        })
        if not ok or type(res) ~= "table" then return false, nil, "Sem resposta do servidor." end
        local dec = decode(res.Body)
        if not dec then return false, nil, "Resposta invalida." end
        return dec.ok == true, dec, dec.error
    end

    local function getJson(path, account)
        if not (account and account.hubToken) then return false, nil, "Faca login novamente." end
        local sep = path:find("?", 1, true) and "&" or "?"
        local url = RELAY_URL .. path .. sep .. "auth=" .. Util.Services.HttpService:UrlEncode(account.hubToken) .. "&t=" .. tostring(os.time())
        local reqFn = getReq()
        local raw
        if reqFn then
            local ok, res = pcall(reqFn, { Url = url, Method = "GET" })
            if ok and type(res) == "table" then raw = res.Body end
        end
        if not raw then
            local ok, r = pcall(function() return game:HttpGet(url) end)
            if ok then raw = r end
        end
        local dec = decode(raw)
        if not dec then return false, nil, "Falha ao conectar." end
        return dec.ok == true, dec, dec.error
    end

    function CloudMod.fetchChat(account)
        local ok, dec = getJson("/chat", account)
        if ok and type(dec.messages) == "table" then return dec.messages end
        return {}
    end

    function CloudMod.sendChat(account, detected, text)
        return postJson("/chat", account, {
            game = (detected and detected.tabName) or "Roblox",
            text = tostring(text or "")
        })
    end

    function CloudMod.saveCloudConfig(account, payload)
        local ok, _, err = postJson("/cloud", account, { data = payload })
        return ok, err
    end

    function CloudMod.loadCloudConfig(account)
        local ok, dec, err = getJson("/cloud", account)
        if ok and dec and type(dec.data) == "table" then
            return true, dec.data, nil
        end
        return false, nil, err or "Nenhum backup encontrado na nuvem."
    end

    function CloudMod.votePoll(account, choice)
        return postJson("/poll/vote", account, { choice = choice })
    end

    -- Ranking publico (nao precisa de login)
    function CloudMod.fetchRanking()
        local ok, raw = pcall(function() return game:HttpGet(RELAY_URL .. "/ranking?t=" .. tostring(os.time())) end)
        if not ok then return nil end
        return decode(raw)
    end

    -- Controle do Dono dentro do Roblox (usa o token assinado da sessao)
    function CloudMod.ownerOverview(account)
        return postJson("/owner/overview", account, {})
    end

    function CloudMod.ownerAction(account, action, opts)
        return postJson("/owner/action", account, { action = action, opts = opts or {} })
    end

    return CloudMod
end
