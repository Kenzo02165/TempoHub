-- TempoHub v3.5 // Chat, Nuvem e Enquetes
-- Usa o token assinado da sessao (account.hubToken). Nao existe mais token publico.
return function(Util)
    local CloudMod = {}

    local RELAY_URL = (Util.Config and Util.Config.RelayUrl) or "https://tempohub-log.pvkis-pdc.workers.dev"

    local function postJson(path, account, bodyTbl)
        if not (account and account.hubToken) then return false, nil, "Faca login novamente." end
        bodyTbl.auth = account.hubToken
        local dec, err = Util.requestJson({
            Url = RELAY_URL .. path,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = bodyTbl
        })
        if not dec then return false, nil, err or "Sem resposta do servidor." end
        return dec.ok == true, dec, dec.error
    end

    local function getJson(path, account)
        if not (account and account.hubToken) then return false, nil, "Faca login novamente." end
        local sep = path:find("?", 1, true) and "&" or "?"
        local url = RELAY_URL .. path .. sep .. "auth=" .. Util.Services.HttpService:UrlEncode(account.hubToken) .. "&t=" .. tostring(os.time())
        local dec, err = Util.requestJson({ Url = url, Method = "GET" })
        if not dec then return false, nil, err or "Falha ao conectar." end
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

    -- Velych AI (Gemini API via Worker, com memoria + Raio-X do servidor)
    function CloudMod.askAI(account, detected, prompt, history, context)
        return postJson("/ai", account, {
            game = (detected and detected.gameName) or "Roblox",
            prompt = tostring(prompt or ""),
            history = type(history) == "table" and history or {},
            context = tostring(context or "")
        })
    end

    -- Voz Feminina Neural PT-BR (Gemini 2.5 Flash TTS -> WAV 24kHz ou MP3 fallback)
    local activeVoiceSound = nil
    function CloudMod.speakFemale(account, text, voiceName)
        if not (account and account.hubToken) then return false end
        local assetFn = getcustomasset or getsynasset
        if not (assetFn and writefile) then return false end
        text = tostring(text or ""):gsub("%s+", " "):sub(1, 195)
        if text == "" then return false end
        local vName = tostring(voiceName or "Aoede")

        local url = RELAY_URL .. "/tts?auth=" .. Util.Services.HttpService:UrlEncode(account.hubToken)
            .. "&voice=" .. Util.Services.HttpService:UrlEncode(vName)
            .. "&text=" .. Util.Services.HttpService:UrlEncode(text)
        local keyHash = Util.hash(vName .. "|" .. text):sub(1, 12)
        local wavFile = "TempoHub_TTS_" .. keyHash .. ".wav"
        local mp3File = "TempoHub_TTS_" .. keyHash .. ".mp3"

        task.spawn(function()
            pcall(function()
                local chosenFile = nil
                if isfile and isfile(wavFile) then
                    chosenFile = wavFile
                elseif isfile and isfile(mp3File) then
                    chosenFile = mp3File
                else
                    local reqFn = getReq()
                    local bytes = nil
                    if reqFn then
                        local ok, res = pcall(reqFn, { Url = url, Method = "GET" })
                        if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" and #res.Body > 256 then
                            bytes = res.Body
                        end
                    end
                    if not bytes then
                        local okG, raw = pcall(function() return game:HttpGet(url) end)
                        if okG and type(raw) == "string" and #raw > 256 then bytes = raw end
                    end
                    if not bytes then return end
                    local isWav = (bytes:sub(1, 4) == "RIFF")
                    chosenFile = isWav and wavFile or mp3File
                    writefile(chosenFile, bytes)
                end

                local asset = assetFn(chosenFile)
                if not asset then return end
                if activeVoiceSound and activeVoiceSound.Parent then
                    pcall(function() activeVoiceSound:Stop() activeVoiceSound:Destroy() end)
                end
                local s = Instance.new("Sound")
                s.Name = "TempoHub_BGM" -- preserva som mesmo se Mute Game estiver ligado!
                s.SoundId = asset
                s.Volume = 0.88
                s.Parent = Util.Services.SoundService or workspace
                s:Play()
                activeVoiceSound = s
                s.Ended:Connect(function()
                    if s and s.Parent then s:Destroy() end
                end)
            end)
        end)
        return true
    end

    return CloudMod
end
