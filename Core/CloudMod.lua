return function(Util)
    local CloudMod = {}

    local RELAY_URL = "https://tempohub-log.pvkis-pdc.workers.dev"
    local RELAY_TOKEN = "5irD84Ph9OEf1xaqMJbZWwkjCsQdeuYIXHT3tSLA"

    local function getReq()
        local env = (getgenv and getgenv()) or _G
        return request or http_request or (http and http.request) or (syn and syn.request) or env.request or env.http_request
    end

    local function postJson(path, bodyTbl)
        local reqFn = getReq()
        if not reqFn then return false, nil, "Executor sem suporte a HTTP POST." end
        bodyTbl.token = RELAY_TOKEN
        local ok, res = pcall(reqFn, {
            Url = RELAY_URL .. path,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = Util.Services.HttpService:JSONEncode(bodyTbl)
        })
        if not ok or type(res) ~= "table" or type(res.Body) ~= "string" then
            return false, nil, "Sem resposta do servidor."
        end
        local okJ, dec = pcall(function() return Util.Services.HttpService:JSONDecode(res.Body) end)
        if not okJ or type(dec) ~= "table" then
            return false, nil, "Resposta invalida."
        end
        return (res.StatusCode == 200 and dec.ok ~= false), dec, dec.error
    end

    local function getJson(pathWithQuery)
        local ok, raw = pcall(function()
            return game:HttpGet(RELAY_URL .. pathWithQuery)
        end)
        if not ok or type(raw) ~= "string" or raw:sub(1, 1) ~= "{" then
            return false, nil, "Falha ao conectar."
        end
        local okJ, dec = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
        if not okJ or type(dec) ~= "table" then return false, nil, "JSON invalido." end
        return true, dec, dec.error
    end

    function CloudMod.fetchChat()
        local ok, dec = getJson("/chat?token=" .. Util.Services.HttpService:UrlEncode(RELAY_TOKEN) .. "&t=" .. tostring(os.time()))
        if ok and type(dec.messages) == "table" then
            return dec.messages
        end
        return {}
    end

    function CloudMod.sendChat(account, detected, text)
        return postJson("/chat", {
            user = (account and account.username) or "Usuario",
            tier = (account and account.tier) or "Free",
            isOwner = (account and account.isOwner == true),
            game = (detected and detected.tabName) or "Roblox",
            text = tostring(text or "")
        })
    end

    function CloudMod.saveCloudConfig(account, payload)
        if not account or not account.username then return false, "Conta invalida." end
        local ok, _, err = postJson("/cloud", {
            user = account.username,
            data = payload
        })
        return ok, err
    end

    function CloudMod.loadCloudConfig(account)
        if not account or not account.username then return false, nil, "Conta invalida." end
        local q = "/cloud?token=" .. Util.Services.HttpService:UrlEncode(RELAY_TOKEN)
            .. "&user=" .. Util.Services.HttpService:UrlEncode(account.username)
            .. "&t=" .. tostring(os.time())
        local ok, dec, err = getJson(q)
        if ok and dec and dec.ok and type(dec.data) == "table" then
            return true, dec.data, nil
        end
        return false, nil, err or "Nenhum backup encontrado na nuvem."
    end

    function CloudMod.votePoll(account, choice)
        local voter = ((account and account.username) or "?") .. ":" .. Util.getHwid():sub(1, 12)
        return postJson("/poll/vote", {
            voter = voter,
            choice = choice
        })
    end

    return CloudMod
end
