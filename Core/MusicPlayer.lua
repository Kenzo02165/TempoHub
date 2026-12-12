return function(Util)
    local MusicPlayer = {}
    MusicPlayer.__index = MusicPlayer

    local MUSIC_FILE = "TempoHub_MusicList.json"

    local AUDIUS_HOSTS = {
        "https://discoveryprovider.audius.co",
        "https://discoveryprovider2.audius.co",
        "https://discoveryprovider3.audius.co"
    }

    -- Catalogo pronto de musicas do Roblox por categoria (sem precisar procurar ID!)
    local BUILTIN_TRACKS = {
        -- Lo-Fi & Chill
        { title = "Chill Lo-Fi Study", artist = "Roblox APM", category = "Lo-Fi & Chill", source = "rbxassetid://1848354536", kind = "Roblox" },
        { title = "Relaxed Scene", artist = "Roblox APM", category = "Lo-Fi & Chill", source = "rbxassetid://1845554017", kind = "Roblox" },
        { title = "Midnight Cafe", artist = "Roblox APM", category = "Lo-Fi & Chill", source = "rbxassetid://1841647093", kind = "Roblox" },
        { title = "Warm Sunset Groove", artist = "Roblox APM", category = "Lo-Fi & Chill", source = "rbxassetid://1837879082", kind = "Roblox" },
        { title = "Evening Breeze", artist = "Roblox APM", category = "Lo-Fi & Chill", source = "rbxassetid://9046862941", kind = "Roblox" },

        -- Natal & Inverno
        { title = "Winter Wonderland Vibe", artist = "Natal APM", category = "Natal", source = "rbxassetid://1837849285", kind = "Roblox" },
        { title = "Snowfall Bells", artist = "Natal APM", category = "Natal", source = "rbxassetid://1838667168", kind = "Roblox" },
        { title = "Cozy Fireplace", artist = "Natal APM", category = "Natal", source = "rbxassetid://1842241530", kind = "Roblox" },
        { title = "Holiday Spirit", artist = "Natal APM", category = "Natal", source = "rbxassetid://1837768380", kind = "Roblox" },

        -- Synth & Phonk
        { title = "Night Synthwave", artist = "Neon APM", category = "Synth & Phonk", source = "rbxassetid://1846458016", kind = "Roblox" },
        { title = "Cyber Drift", artist = "Neon APM", category = "Synth & Phonk", source = "rbxassetid://1843404009", kind = "Roblox" },
        { title = "Street Bassline", artist = "Beat APM", category = "Synth & Phonk", source = "rbxassetid://1842908121", kind = "Roblox" },
        { title = "Dark Pulse", artist = "Beat APM", category = "Synth & Phonk", source = "rbxassetid://9047105533", kind = "Roblox" },

        -- Piano & Relax
        { title = "Soft Piano Ambient", artist = "Piano APM", category = "Piano & Relax", source = "rbxassetid://1845341094", kind = "Roblox" },
        { title = "Rainy Window Keys", artist = "Piano APM", category = "Piano & Relax", source = "rbxassetid://1836842889", kind = "Roblox" },
        { title = "Moonlight Reverie", artist = "Piano APM", category = "Piano & Relax", source = "rbxassetid://1840684529", kind = "Roblox" },

        -- Acao & Jogos
        { title = "Boss Fight Energy", artist = "Game APM", category = "Acao & Jogos", source = "rbxassetid://1839246711", kind = "Roblox" },
        { title = "Victory Horizon", artist = "Game APM", category = "Acao & Jogos", source = "rbxassetid://1841422324", kind = "Roblox" }
    }

    MusicPlayer.Categories = { "Todas", "Lo-Fi & Chill", "Natal", "Synth & Phonk", "Piano & Relax", "Acao & Jogos", "Online / Custom" }

    function MusicPlayer.new()
        local self = setmetatable({}, MusicPlayer)
        self.tracks = {}
        for _, t in ipairs(BUILTIN_TRACKS) do
            local copyT = {}
            for k, v in pairs(t) do copyT[k] = v end
            copyT._builtin = true
            table.insert(self.tracks, copyT)
        end
        self.favorites = {}
        self.history = {}
        self.currentIndex = 0
        self.currentTrack = nil
        self.volume = 0.55
        self.loop = true
        self.sound = nil
        self.onChanged = nil
        self:load()
        return self
    end

    function MusicPlayer:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(MUSIC_FILE) then
                local saved = Util.Services.HttpService:JSONDecode(readfile(MUSIC_FILE))
                if type(saved) == "table" then
                    if type(saved.custom) == "table" then
                        for _, t in ipairs(saved.custom) do
                            if type(t) == "table" and t.title and t.source then
                                t._custom = true
                                table.insert(self.tracks, t)
                            end
                        end
                        if type(saved.favorites) == "table" then self.favorites = saved.favorites end
                        if type(saved.history) == "table" then self.history = saved.history end
                    else
                        for _, t in ipairs(saved) do
                            if type(t) == "table" and t.title and t.source then
                                t._custom = true
                                table.insert(self.tracks, t)
                            end
                        end
                    end
                end
            end
        end)
    end

    function MusicPlayer:saveCustom()
        if not writefile then return end
        local custom = {}
        for _, t in ipairs(self.tracks) do
            if t._custom and not t._builtin and not t._remote then
                table.insert(custom, {
                    title = t.title,
                    artist = t.artist,
                    category = t.category,
                    source = t.source,
                    kind = t.kind
                })
            end
        end
        pcall(function()
            writefile(MUSIC_FILE, Util.Services.HttpService:JSONEncode({
                custom = custom,
                favorites = self.favorites,
                history = self.history
            }))
        end)
    end

    function MusicPlayer:toggleFavorite(track)
        if not track then return false end
        local key = tostring(track.source)
        self.favorites[key] = not self.favorites[key]
        self:saveCustom()
        return self.favorites[key]
    end

    function MusicPlayer:isFavorite(track)
        return track and self.favorites[tostring(track.source)] == true
    end

    function MusicPlayer:_pushHistory(track)
        if not track then return end
        for i = #self.history, 1, -1 do
            if self.history[i].source == track.source then
                table.remove(self.history, i)
            end
        end
        table.insert(self.history, 1, {
            title = track.title,
            artist = track.artist or "",
            source = track.source,
            kind = track.kind or "Roblox",
            category = track.category or "Online / Custom"
        })
        while #self.history > 12 do table.remove(self.history) end
        self:saveCustom()
    end

    function MusicPlayer:_ensureSound()
        if self.sound and self.sound.Parent then return self.sound end
        local s = Instance.new("Sound")
        s.Name = "TempoHub_BGM"
        s.Volume = self.volume
        s.Looped = self.loop
        s.Parent = Util.Services.SoundService or workspace
        s.Ended:Connect(function()
            if not self.loop and #self.tracks > 0 then
                self:next()
            end
        end)
        self.sound = s
        return s
    end

    function MusicPlayer:_resolveSource(src)
        src = tostring(src or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if src:match("^%d+$") then
            return "rbxassetid://" .. src, "Roblox"
        elseif src:sub(1, 13) == "rbxassetid://" then
            return src, "Roblox"
        elseif src:sub(1, 8) == "https://" or src:sub(1, 7) == "http://" then
            if getcustomasset and writefile then
                local fname = "TempoHub_Audio_" .. Util.hash(src):sub(1, 12) .. ".mp3"
                local ok, asset = pcall(function()
                    if not (isfile and isfile(fname)) then
                        local raw = nil
                        local reqFn = Util.getHttpRequester and Util.getHttpRequester()
                        if reqFn then
                            local okR, res = pcall(reqFn, { Url = src, Method = "GET" })
                            if okR and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
                                raw = res.Body
                            end
                        else
                            local okG, body = pcall(function() return game:HttpGet(src) end)
                            if okG then raw = body end
                        end
                        local isAudio = type(raw) == "string" and #raw > 512 and (
                            raw:sub(1, 3) == "ID3" or raw:sub(1, 4) == "OggS" or raw:sub(1, 4) == "RIFF" or raw:sub(1, 4) == "fLaC"
                            or raw:byte(1) == 0xFF
                        )
                        if isAudio then
                            writefile(fname, raw)
                        else
                            return nil
                        end
                    end
                    return getcustomasset(fname)
                end)
                if ok and asset then return asset, "Online MP3" end
            end
            return nil, "Executor sem suporte a getcustomasset ou arquivo de audio invalido"
        end
        return nil, "Informe um ID do Roblox ou link direto .mp3/.ogg"
    end

    -- Busca musicas reais completas via Audius (API publica aberta, sem DRM)
    function MusicPlayer:searchAudius(query)
        query = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if query == "" then return {}, "Digite o nome da musica ou artista." end
        local qEnc = Util.Services.HttpService:UrlEncode(query)

        for _, host in ipairs(AUDIUS_HOSTS) do
            local url = host .. "/v1/tracks/search?query=" .. qEnc .. "&app_name=TempoHub"
            local ok, raw = pcall(function() return game:HttpGet(url) end)
            if ok and type(raw) == "string" and raw:sub(1, 1) == "{" then
                local okJ, parsed = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
                if okJ and type(parsed) == "table" and type(parsed.data) == "table" then
                    local results = {}
                    for i = 1, math.min(10, #parsed.data) do
                        local item = parsed.data[i]
                        if item and item.id and item.title then
                            local artist = (type(item.user) == "table" and item.user.name) or "Audius"
                            local dur = tonumber(item.duration) or 0
                            local durStr = string.format("%d:%02d", math.floor(dur / 60), dur % 60)
                            table.insert(results, {
                                title = tostring(item.title),
                                artist = tostring(artist) .. " • " .. durStr,
                                category = "Online / Custom",
                                source = host .. "/v1/tracks/" .. tostring(item.id) .. "/stream?app_name=TempoHub",
                                kind = "Audius MP3"
                            })
                        end
                    end
                    return results, nil
                end
            end
        end
        return {}, "Nao foi possivel conectar na busca online (Audius)."
    end

    function MusicPlayer:fetchPlatformInfo(url)
        local endpoint = nil
        local plat = nil
        if url:find("spotify.com", 1, true) then
            plat = "Spotify"
            endpoint = "https://open.spotify.com/oembed?url=" .. Util.Services.HttpService:UrlEncode(url)
        elseif url:find("soundcloud.com", 1, true) then
            plat = "SoundCloud"
            endpoint = "https://soundcloud.com/oembed?format=json&url=" .. Util.Services.HttpService:UrlEncode(url)
        end
        if not endpoint then return nil, nil end

        local ok, raw = pcall(function() return game:HttpGet(endpoint) end)
        if ok and type(raw) == "string" then
            local okJ, data = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" and data.title then
                return data.title, plat
            end
        end
        return nil, plat
    end

    function MusicPlayer:addTrack(title, rawSource)
        if rawSource:find("spotify.com", 1, true) or rawSource:find("soundcloud.com", 1, true) then
            local foundTitle, plat = self:fetchPlatformInfo(rawSource)
            local label = foundTitle or ("Link " .. (plat or "externo"))
            return false, plat .. " usa protecao de stream. Detectado: '" .. label .. "'. Use a Busca Online (Audius) logo abaixo com esse nome!", label
        end

        local resolved, kindOrErr = self:_resolveSource(rawSource)
        if not resolved then
            return false, kindOrErr
        end

        local item = {
            title = (title ~= "" and title) or ("Faixa #" .. tostring(#self.tracks + 1)),
            artist = "Custom",
            category = "Online / Custom",
            source = rawSource,
            kind = kindOrErr,
            _custom = true
        }
        table.insert(self.tracks, item)
        self:saveCustom()
        return true, item, #self.tracks
    end

    function MusicPlayer:playTrackObject(track)
        if not track then return false, "Faixa invalida" end
        local resolved, err = self:_resolveSource(track.source)
        if not resolved then return false, err end

        for idx, t in ipairs(self.tracks) do
            if t == track or t.source == track.source then
                self.currentIndex = idx
                break
            end
        end

        local s = self:_ensureSound()
        s:Stop()
        s.SoundId = resolved
        s.Volume = self.volume
        s.Looped = self.loop
        s:Play()
        self.currentTrack = track
        self:_pushHistory(track)
        if self.onChanged then pcall(self.onChanged, track, true) end
        return true, track
    end

    function MusicPlayer:playIndex(idx)
        local track = self.tracks[idx]
        if not track then return false end
        self.currentIndex = idx
        return self:playTrackObject(track)
    end

    function MusicPlayer:togglePause()
        if not self.sound then
            if #self.tracks > 0 then self:playIndex(1) end
            return
        end
        if self.sound.IsPlaying then
            self.sound:Pause()
            if self.onChanged then pcall(self.onChanged, self.currentTrack or self.tracks[self.currentIndex], false) end
        else
            self.sound:Resume()
            if self.onChanged then pcall(self.onChanged, self.currentTrack or self.tracks[self.currentIndex], true) end
        end
    end

    function MusicPlayer:stop()
        if self.sound then
            self.sound:Stop()
        end
        if self.onChanged then pcall(self.onChanged, self.currentTrack or self.tracks[self.currentIndex], false) end
    end

    function MusicPlayer:next()
        if #self.tracks == 0 then return end
        local n = (self.currentIndex % #self.tracks) + 1
        self:playIndex(n)
    end

    function MusicPlayer:prev()
        if #self.tracks == 0 then return end
        local p = self.currentIndex - 1
        if p < 1 then p = #self.tracks end
        self:playIndex(p)
    end

    function MusicPlayer:setVolume(v)
        self.volume = math.clamp(v, 0, 1)
        if self.sound then self.sound.Volume = self.volume end
    end

    function MusicPlayer:setLoop(v)
        self.loop = v and true or false
        if self.sound then self.sound.Looped = self.loop end
    end

    function MusicPlayer:isPlaying()
        return self.sound ~= nil and self.sound.IsPlaying == true
    end

    function MusicPlayer:destroy()
        if self.sound then
            pcall(function() self.sound:Stop() self.sound:Destroy() end)
            self.sound = nil
        end
    end

    return MusicPlayer
end
