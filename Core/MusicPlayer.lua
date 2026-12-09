return function(Util)
    local MusicPlayer = {}
    MusicPlayer.__index = MusicPlayer

    local MUSIC_FILE = "TempoHub_MusicList.json"

    local DEFAULT_TRACKS = {
        { title = "Chill Lo-Fi Study", source = "rbxassetid://1848354536", kind = "Roblox" },
        { title = "Relaxed Scene", source = "rbxassetid://1845554017", kind = "Roblox" },
        { title = "Night Synthwave", source = "rbxassetid://1846458016", kind = "Roblox" },
        { title = "Winter / Natal Vibe", source = "rbxassetid://1837849285", kind = "Roblox" },
        { title = "Soft Piano Ambient", source = "rbxassetid://1845341094", kind = "Roblox" }
    }

    function MusicPlayer.new()
        local self = setmetatable({}, MusicPlayer)
        self.tracks = {}
        for _, t in ipairs(DEFAULT_TRACKS) do
            table.insert(self.tracks, t)
        end
        self.currentIndex = 0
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
                    for _, t in ipairs(saved) do
                        table.insert(self.tracks, t)
                    end
                end
            end
        end)
    end

    function MusicPlayer:saveCustom()
        if not writefile then return end
        local custom = {}
        for i = #DEFAULT_TRACKS + 1, #self.tracks do
            table.insert(custom, self.tracks[i])
        end
        pcall(function()
            writefile(MUSIC_FILE, Util.Services.HttpService:JSONEncode(custom))
        end)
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
                local fname = "TempoHub_Audio_" .. Util.hash(src):sub(1, 10) .. ".mp3"
                local ok, asset = pcall(function()
                    if not (isfile and isfile(fname)) then
                        local raw = game:HttpGet(src)
                        if type(raw) == "string" and #raw > 256 then
                            writefile(fname, raw)
                        else
                            return nil
                        end
                    end
                    return getcustomasset(fname)
                end)
                if ok and asset then return asset, "MP3 URL" end
            end
            return nil, "Executor sem suporte a getcustomasset para MP3"
        end
        return nil, "Informe um ID do Roblox ou link direto .mp3/.ogg"
    end

    function MusicPlayer:fetchSpotifyInfo(url)
        if not url:find("spotify.com", 1, true) then
            return nil, "Link nao e do Spotify."
        end
        local ok, raw = pcall(function()
            return game:HttpGet("https://open.spotify.com/oembed?url=" .. Util.Services.HttpService:UrlEncode(url))
        end)
        if ok and type(raw) == "string" then
            local okJ, data = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
            if okJ and type(data) == "table" and data.title then
                return data, nil
            end
        end
        return nil, "Nao foi possivel ler os metadados do Spotify."
    end

    function MusicPlayer:addTrack(title, rawSource)
        if rawSource:find("spotify.com", 1, true) then
            local meta = self:fetchSpotifyInfo(rawSource)
            local name = (meta and meta.title) or "Playlist Spotify"
            return false, "Spotify usa DRM (o Roblox bloqueia stream direto). Detectado: '" .. name .. "'. Use um Audio ID do Roblox ou link direto .mp3/.ogg!"
        end

        local resolved, kindOrErr = self:_resolveSource(rawSource)
        if not resolved then
            return false, kindOrErr
        end

        local item = {
            title = (title ~= "" and title) or ("Faixa #" .. tostring(#self.tracks + 1)),
            source = rawSource,
            kind = kindOrErr
        }
        table.insert(self.tracks, item)
        self:saveCustom()
        return true, item, #self.tracks
    end

    function MusicPlayer:playIndex(idx)
        local track = self.tracks[idx]
        if not track then return false end
        local resolved, err = self:_resolveSource(track.source)
        if not resolved then return false, err end

        local s = self:_ensureSound()
        s:Stop()
        s.SoundId = resolved
        s.Volume = self.volume
        s.Looped = self.loop
        s:Play()
        self.currentIndex = idx
        if self.onChanged then pcall(self.onChanged, track, true) end
        return true, track
    end

    function MusicPlayer:togglePause()
        if not self.sound then
            if #self.tracks > 0 then self:playIndex(1) end
            return
        end
        if self.sound.IsPlaying then
            self.sound:Pause()
            if self.onChanged then pcall(self.onChanged, self.tracks[self.currentIndex], false) end
        else
            self.sound:Resume()
            if self.onChanged then pcall(self.onChanged, self.tracks[self.currentIndex], true) end
        end
    end

    function MusicPlayer:stop()
        if self.sound then
            self.sound:Stop()
        end
        if self.onChanged then pcall(self.onChanged, self.tracks[self.currentIndex], false) end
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

    function MusicPlayer:destroy()
        if self.sound then
            pcall(function() self.sound:Stop() self.sound:Destroy() end)
            self.sound = nil
        end
    end

    return MusicPlayer
end
