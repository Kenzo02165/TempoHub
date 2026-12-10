-- TempoHub v3.5 // Perfil com XP, Nivel, Conquistas e Central de Notificacoes
return function(Util)
    local StatsMgr = {}
    StatsMgr.__index = StatsMgr

    local FILE = "TempoHub_Stats.json"

    local ACHIEVEMENTS = {
        { id = "first_login", name = "Bem-vindo ao TempoHub", desc = "Fez o primeiro login autenticado", check = function(s) return s.logins >= 1 end },
        { id = "xmas_spirit", name = "Espirito de Natal", desc = "Abriu o TempoHub em Dezembro", check = function(s) return s.xmasLogin == true end },
        { id = "piano_10", name = "Pianista", desc = "Tocou 10 musicas no Auto-Piano", check = function(s) return s.songsPlayed >= 10 end },
        { id = "piano_100", name = "Maestro Absoluto", desc = "Tocou 100 musicas no Auto-Piano", check = function(s) return s.songsPlayed >= 100 end },
        { id = "social_5", name = "Voz da Comunidade", desc = "Enviou 5 mensagens no Chat Privado", check = function(s) return s.chatMsgs >= 5 end },
        { id = "veteran", name = "Veterano Velych", desc = "Alcancou o Nivel 5 no TempoHub", check = function(s) return s.xp >= 500 end }
    }

    function StatsMgr.new()
        local self = setmetatable({}, StatsMgr)
        self.data = {
            xp = 0,
            logins = 0,
            songsPlayed = 0,
            chatMsgs = 0,
            xmasLogin = false,
            unlocked = {}
        }
        self.notifications = {}
        self:load()
        return self
    end

    function StatsMgr:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(FILE) then
                local dec = Util.Services.HttpService:JSONDecode(readfile(FILE))
                if type(dec) == "table" then
                    for k, v in pairs(dec) do self.data[k] = v end
                end
            end
        end)
    end

    function StatsMgr:save()
        if not writefile then return end
        pcall(function()
            writefile(FILE, Util.Services.HttpService:JSONEncode(self.data))
        end)
    end

    function StatsMgr:getLevel()
        local lvl = math.floor(self.data.xp / 100) + 1
        local cur = self.data.xp % 100
        return lvl, cur, 100
    end

    function StatsMgr:addXp(amount, onUnlock)
        self.data.xp = (self.data.xp or 0) + (amount or 0)
        self:checkAchievements(onUnlock)
        self:save()
    end

    function StatsMgr:recordLogin(onUnlock)
        self.data.logins = (self.data.logins or 0) + 1
        if tonumber(os.date("%m")) == 12 then
            self.data.xmasLogin = true
        end
        self:addXp(15, onUnlock)
    end

    function StatsMgr:recordSong(onUnlock)
        self.data.songsPlayed = (self.data.songsPlayed or 0) + 1
        self:addXp(10, onUnlock)
    end

    function StatsMgr:recordChat(onUnlock)
        self.data.chatMsgs = (self.data.chatMsgs or 0) + 1
        self:addXp(5, onUnlock)
    end

    function StatsMgr:checkAchievements(onUnlock)
        self.data.unlocked = self.data.unlocked or {}
        for _, a in ipairs(ACHIEVEMENTS) do
            if not self.data.unlocked[a.id] and a.check(self.data) then
                self.data.unlocked[a.id] = true
                if onUnlock then pcall(onUnlock, a) end
            end
        end
    end

    function StatsMgr:getAchievementsList()
        local out = {}
        for _, a in ipairs(ACHIEVEMENTS) do
            table.insert(out, {
                id = a.id,
                name = a.name,
                desc = a.desc,
                done = (self.data.unlocked and self.data.unlocked[a.id] == true)
            })
        end
        return out
    end

    function StatsMgr:pushNotification(title, msg, kind)
        table.insert(self.notifications, 1, {
            time = os.date("%H:%M"),
            title = tostring(title or "TempoHub"),
            msg = tostring(msg or ""),
            kind = tostring(kind or "ok")
        })
        while #self.notifications > 25 do
            table.remove(self.notifications)
        end
    end

    function StatsMgr:buildShareCard(account, detected)
        local lvl = self:getLevel()
        local unlockedCount = 0
        for _, a in ipairs(ACHIEVEMENTS) do
            if self.data.unlocked and self.data.unlocked[a.id] then unlockedCount = unlockedCount + 1 end
        end
        return string.format(
            "TempoHub v3.5 // %s [%s] | Nivel %d (%d XP) | %d musicas tocadas | %d/%d conquistas | Jogando: %s",
            tostring(account and account.username or "Usuario"),
            tostring(account and account.tier or "Standard"),
            lvl,
            self.data.xp or 0,
            self.data.songsPlayed or 0,
            unlockedCount,
            #ACHIEVEMENTS,
            tostring(detected and detected.gameName or "Roblox")
        )
    end

    return StatsMgr
end
