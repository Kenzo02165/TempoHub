-- VELYCH // Core/AutoAccompany.lua
-- Escuta notas de piano tocadas por QUALQUER jogador no Workspace (mesmo sem TempoHub)
-- e toca automaticamente a harmonia (oitava abaixo / quinta) em sincronia ao vivo!
return function(Util)
    local Accompany = {}
    Accompany.__index = Accompany

    local NOTE_MAP = {
        C = 0, ["C#"] = 1, Db = 1, D = 2, ["D#"] = 3, Eb = 3, E = 4,
        F = 5, ["F#"] = 6, Gb = 6, G = 7, ["G#"] = 8, Ab = 8, A = 9, ["A#"] = 10, Bb = 10, B = 11
    }

    function Accompany.new(pianoMod, engine)
        local self = setmetatable({}, Accompany)
        self.PianoMod = pianoMod
        self.Engine = engine
        self.enabled = false
        self.interval = -12 -- -12 = oitava abaixo (baixo), 7 = quinta harmonica
        self.conn = nil
        self.lastHit = 0
        return self
    end

    local function guessMidiFromSound(snd)
        local name = tostring(snd.Name or "")
        local letter, acc, oct = name:match("([A-Ga-g])([#b]?)(%d)")
        if letter and oct then
            local base = NOTE_MAP[letter:upper() .. (acc or "")]
            if base then return (tonumber(oct) + 1) * 12 + base end
        end
        -- Fallback: estima pela PlaybackSpeed relativa ao Do central (C4 = 60)
        local spd = tonumber(snd.PlaybackSpeed) or 1
        if spd > 0.25 and spd < 4.0 and spd ~= 1 then
            local semi = math.floor(12 * math.log(spd) / math.log(2) + 0.5)
            return math.clamp(60 + semi, 36, 96)
        end
        return nil
    end

    function Accompany:setEnabled(v, notify)
        self.enabled = (v == true)
        if self.conn then
            pcall(function() self.conn:Disconnect() end)
            self.conn = nil
        end
        if not self.enabled then
            if notify then notify("Dueto Ao Vivo", "Acompanhamento automatico desligado.", "ok") end
            return
        end
        if notify then notify("Dueto Ao Vivo", "Ouvindo pianos do servidor! Sente no piano para acompanhar.", "ok") end
        self.conn = workspace.DescendantAdded:Connect(function(inst)
            if not self.enabled or not inst:IsA("Sound") then return end
            if self.Engine and self.Engine.isPlaying then return end
            local now = os.clock()
            if now - self.lastHit < 0.08 then return end
            local midi = guessMidiFromSound(inst)
            if midi and self.PianoMod and self.Engine then
                self.lastHit = now
                local harmMidi = math.clamp(midi + self.interval, 36, 96)
                local info = self.PianoMod.NoteMapper.midiToKeyInfo(harmMidi)
                if info then
                    self.Engine:_pressKeyInfo(info, 0.35)
                end
            end
        end)
    end

    return Accompany
end
