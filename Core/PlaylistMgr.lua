return function(Util, SongLibrary)
    local PlaylistMgr = {}
    PlaylistMgr.__index = PlaylistMgr

    local SAVE_FILE = "TempoHub_Playlists.json"

    function PlaylistMgr.new()
        local self = setmetatable({}, PlaylistMgr)
        self.playlists = {
            { name = "Favoritas", songs = {} },
            { name = "Especial de Natal", songs = { "Natal::Jingle Bells (Jazz Piano)", "Natal::Carol of the Bells", "Natal::Last Christmas" } },
            { name = "Desenhos Chill", songs = { "Desenhos::Gravity Falls - Main Theme", "Desenhos::Steven Universe - Love Like You", "Desenhos::Adventure Time - Come Along With Me" } },
            { name = "Madrugada Melancolica", songs = { "Melancólicas::River Flows in You", "Melancólicas::Nuvole Bianche", "Melancólicas::Married Life (Up)", "Melancólicas::Minecraft - Sweden" } }
        }
        self.customSongs = {}
        self.history = {}
        self.queue = {}
        self.activePlaylistIndex = nil
        self.activePlaylistCursor = 0
        self:load()
        return self
    end

    function PlaylistMgr:save()
        if not writefile then return end
        pcall(function()
            writefile(SAVE_FILE, Util.Services.HttpService:JSONEncode({
                playlists = self.playlists,
                customSongs = self.customSongs,
                history = self.history
            }))
        end)
    end

    function PlaylistMgr:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(SAVE_FILE) then
                local data = Util.Services.HttpService:JSONDecode(readfile(SAVE_FILE))
                if type(data) == "table" then
                    if type(data.playlists) == "table" and #data.playlists > 0 then
                        self.playlists = data.playlists
                    end
                    if type(data.history) == "table" then
                        self.history = data.history
                    end
                    if type(data.customSongs) == "table" then
                        self.customSongs = data.customSongs
                        for _, cs in ipairs(self.customSongs) do
                            table.insert(SongLibrary.Songs, cs)
                        end
                    end
                end
            end
        end)
    end

    function PlaylistMgr:recordHistory(songId)
        if not songId then return end
        for i = #self.history, 1, -1 do
            if self.history[i] == songId then table.remove(self.history, i) end
        end
        table.insert(self.history, 1, songId)
        while #self.history > 15 do table.remove(self.history) end
        self:save()
    end

    function PlaylistMgr:toggleFavorite(songId)
        return self:toggleSongInPlaylist(1, songId)
    end

    function PlaylistMgr:isFavorite(songId)
        return self:isSongInPlaylist(1, songId)
    end

    function PlaylistMgr:findSongById(id)
        for _, s in ipairs(SongLibrary.Songs) do
            if s.id == id then return s end
        end
        return nil
    end

    function PlaylistMgr:createPlaylist(name)
        name = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then return false end
        for _, pl in ipairs(self.playlists) do
            if pl.name:lower() == name:lower() then return false end
        end
        table.insert(self.playlists, { name = name, songs = {} })
        self:save()
        return true
    end

    function PlaylistMgr:deletePlaylist(idx)
        if idx == 1 then return false end
        table.remove(self.playlists, idx)
        if self.activePlaylistIndex == idx then self.activePlaylistIndex = nil end
        self:save()
        return true
    end

    function PlaylistMgr:toggleSongInPlaylist(playlistIdx, songId)
        local pl = self.playlists[playlistIdx]
        if not pl then return false end
        for i, id in ipairs(pl.songs) do
            if id == songId then
                table.remove(pl.songs, i)
                self:save()
                return false
            end
        end
        table.insert(pl.songs, songId)
        self:save()
        return true
    end

    function PlaylistMgr:isSongInPlaylist(playlistIdx, songId)
        local pl = self.playlists[playlistIdx]
        if not pl then return false end
        for _, id in ipairs(pl.songs) do
            if id == songId then return true end
        end
        return false
    end

    function PlaylistMgr:addCustomSong(title, artist, bpm, sheet, format)
        local song = {
            id = "Custom::" .. title .. "_" .. tostring(os.time()),
            title = title,
            artist = (artist ~= "" and artist) or "Custom",
            class = "Custom",
            bpm = tonumber(bpm) or 110,
            difficulty = format == "vp" and "VP Sheet" or "TempoHub",
            format = format,
            sheet = sheet
        }
        table.insert(SongLibrary.Songs, song)
        table.insert(self.customSongs, song)
        self:save()
        return song
    end

    function PlaylistMgr:enqueue(song)
        table.insert(self.queue, song)
    end

    function PlaylistMgr:popQueue()
        if #self.queue == 0 then return nil end
        return table.remove(self.queue, 1)
    end

    return PlaylistMgr
end
