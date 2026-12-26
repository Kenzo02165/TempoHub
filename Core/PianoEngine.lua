return function(Util)
    local NoteMapper = {}
    local VP_LAYOUT = "1!2@34$5%6^78*9(0qQwWeErtTyYuiIoOpPasSdDfgGhHjJklLzZxcCvVbBnm"

    local CHAR_TO_KEYCODE = {
        ["1"] = { Enum.KeyCode.One, false },   ["!"] = { Enum.KeyCode.One, true },
        ["2"] = { Enum.KeyCode.Two, false },   ["@"] = { Enum.KeyCode.Two, true },
        ["3"] = { Enum.KeyCode.Three, false },
        ["4"] = { Enum.KeyCode.Four, false },  ["$"] = { Enum.KeyCode.Four, true },
        ["5"] = { Enum.KeyCode.Five, false },  ["%"] = { Enum.KeyCode.Five, true },
        ["6"] = { Enum.KeyCode.Six, false },   ["^"] = { Enum.KeyCode.Six, true },
        ["7"] = { Enum.KeyCode.Seven, false },
        ["8"] = { Enum.KeyCode.Eight, false }, ["*"] = { Enum.KeyCode.Eight, true },
        ["9"] = { Enum.KeyCode.Nine, false },  ["("] = { Enum.KeyCode.Nine, true },
        ["0"] = { Enum.KeyCode.Zero, false },
        ["q"] = { Enum.KeyCode.Q, false }, ["Q"] = { Enum.KeyCode.Q, true },
        ["w"] = { Enum.KeyCode.W, false }, ["W"] = { Enum.KeyCode.W, true },
        ["e"] = { Enum.KeyCode.E, false }, ["E"] = { Enum.KeyCode.E, true },
        ["r"] = { Enum.KeyCode.R, false },
        ["t"] = { Enum.KeyCode.T, false }, ["T"] = { Enum.KeyCode.T, true },
        ["y"] = { Enum.KeyCode.Y, false }, ["Y"] = { Enum.KeyCode.Y, true },
        ["u"] = { Enum.KeyCode.U, false },
        ["i"] = { Enum.KeyCode.I, false }, ["I"] = { Enum.KeyCode.I, true },
        ["o"] = { Enum.KeyCode.O, false }, ["O"] = { Enum.KeyCode.O, true },
        ["p"] = { Enum.KeyCode.P, false }, ["P"] = { Enum.KeyCode.P, true },
        ["a"] = { Enum.KeyCode.A, false },
        ["s"] = { Enum.KeyCode.S, false }, ["S"] = { Enum.KeyCode.S, true },
        ["d"] = { Enum.KeyCode.D, false }, ["D"] = { Enum.KeyCode.D, true },
        ["f"] = { Enum.KeyCode.F, false },
        ["g"] = { Enum.KeyCode.G, false }, ["G"] = { Enum.KeyCode.G, true },
        ["h"] = { Enum.KeyCode.H, false }, ["H"] = { Enum.KeyCode.H, true },
        ["j"] = { Enum.KeyCode.J, false }, ["J"] = { Enum.KeyCode.J, true },
        ["k"] = { Enum.KeyCode.K, false },
        ["l"] = { Enum.KeyCode.L, false }, ["L"] = { Enum.KeyCode.L, true },
        ["z"] = { Enum.KeyCode.Z, false }, ["Z"] = { Enum.KeyCode.Z, true },
        ["x"] = { Enum.KeyCode.X, false },
        ["c"] = { Enum.KeyCode.C, false }, ["C"] = { Enum.KeyCode.C, true },
        ["v"] = { Enum.KeyCode.V, false }, ["V"] = { Enum.KeyCode.V, true },
        ["b"] = { Enum.KeyCode.B, false }, ["B"] = { Enum.KeyCode.B, true },
        ["n"] = { Enum.KeyCode.N, false },
        ["m"] = { Enum.KeyCode.M, false },
    }

    local NOTE_OFFSETS = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }
    local MIDI_NAMES = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }

    function NoteMapper.noteNameToMidi(noteStr)
        local letter, accidental, octave = noteStr:match("^([A-Ga-g])([#b]?)(-?%d+)$")
        if not letter then return nil end
        local base = NOTE_OFFSETS[letter:upper()]
        if not base then return nil end
        local oct = tonumber(octave)
        local acc = (accidental == "#" and 1) or (accidental == "b" and -1) or 0
        return (oct + 1) * 12 + base + acc
    end

    function NoteMapper.midiToKeyInfo(midi)
        if not midi then return nil end
        local clamped = midi
        while clamped < 36 do clamped = clamped + 12 end
        while clamped > 96 do clamped = clamped - 12 end
        local idx = (clamped - 36) + 1
        local ch = VP_LAYOUT:sub(idx, idx)
        local info = CHAR_TO_KEYCODE[ch]
        if not info then return nil end
        local pc = (clamped % 12) + 1
        local oct = math.floor(clamped / 12) - 1
        return {
            midi = clamped,
            char = ch,
            keyCode = info[1],
            shift = info[2],
            label = MIDI_NAMES[pc] .. tostring(oct),
            isBlack = info[2]
        }
    end

    function NoteMapper.vpCharToKeyInfo(ch)
        local info = CHAR_TO_KEYCODE[ch]
        if not info then return nil end
        local pos = VP_LAYOUT:find(ch, 1, true)
        local midi = pos and (35 + pos) or 60
        local pc = (midi % 12) + 1
        local oct = math.floor(midi / 12) - 1
        return {
            midi = midi,
            char = ch,
            keyCode = info[1],
            shift = info[2],
            label = MIDI_NAMES[pc] .. tostring(oct),
            isBlack = info[2]
        }
    end

    local SheetParser = {}

    function SheetParser.parseMusicalNotation(notationStr, bpm)
        local events = {}
        local spb = 60 / (bpm or 100)
        local currentTime = 0

        for rawToken in notationStr:gmatch("%S+") do
            if rawToken ~= "|" then
                local rolled = false
                local token = rawToken
                if token:sub(-1) == "~" then
                    rolled = true
                    token = token:sub(1, -2)
                end
                local notesPart, durStr = token:match("^(.+):([%d%.]+)$")
                local beats = tonumber(durStr) or 1
                if not notesPart then
                    notesPart = token
                    beats = 1
                end
                local stepSec = beats * spb
                local notes = {}
                if notesPart ~= "_" and notesPart ~= "R" then
                    for noteSpec in notesPart:gmatch("[^%+]+") do
                        local nName, holdStr = noteSpec:match("^([^@]+)@([%d%.]+)$")
                        local holdBeats = tonumber(holdStr)
                        if not nName then
                            nName = noteSpec
                            holdBeats = beats
                        end
                        local midi = NoteMapper.noteNameToMidi(nName)
                        if midi then
                            table.insert(notes, { midi = midi, hold = holdBeats * spb })
                        end
                    end
                end
                table.insert(events, { time = currentTime, duration = stepSec, notes = notes, rolled = rolled })
                currentTime = currentTime + stepSec
            end
        end
        return events, currentTime
    end

    function SheetParser.parseVPSheet(sheetStr, bpm)
        local events = {}
        local spb = 60 / (bpm or 110)
        local step = spb * 0.5
        local currentTime = 0

        -- Limpa cabecalhos de secao tipo [Verse 1], [Chorus], [Intro] e normaliza espacos
        local cleanedLines = {}
        for line in tostring(sheetStr or ""):gmatch("[^\r\n]+") do
            local l = line:gsub("%[[Ii]ntro[^%]]*%]", ""):gsub("%[[Vv]erse[^%]]*%]", "")
                :gsub("%[[Cc]horus[^%]]*%]", ""):gsub("%[[Bb]ridge[^%]]*%]", "")
                :gsub("%[[Oo]utro[^%]]*%]", ""):gsub("^%s+", ""):gsub("%s+$", "")
            if l ~= "" and not l:lower():match("^verse") and not l:lower():match("^chorus") and not l:lower():match("^artist") then
                table.insert(cleanedLines, l)
            end
        end
        local src = table.concat(cleanedLines, "\n"):gsub("  +", " ")
        local i, len = 1, #src

        while i <= len do
            local ch = src:sub(i, i)
            if ch == "[" then
                local closeIdx = src:find("]", i + 1, true)
                if closeIdx then
                    local inside = src:sub(i + 1, closeIdx - 1)
                    local notes = {}
                    for k = 1, #inside do
                        local info = NoteMapper.vpCharToKeyInfo(inside:sub(k, k))
                        if info then
                            table.insert(notes, { midi = info.midi, hold = step * 1.15 })
                        end
                    end
                    if #notes > 0 then
                        table.insert(events, { time = currentTime, duration = step, notes = notes, rolled = (#notes >= 3) })
                        currentTime = currentTime + step
                    end
                    i = closeIdx + 1
                else
                    i = i + 1
                end
            elseif ch == "-" or ch == "." or ch == " " then
                if ch == "-" then currentTime = currentTime + step
                elseif ch == " " then currentTime = currentTime + (step * 0.45)
                else currentTime = currentTime + (step * 0.5) end
                i = i + 1
            elseif ch == "|" or ch == "\n" then
                currentTime = currentTime + (step * 1.2)
                i = i + 1
            else
                local info = NoteMapper.vpCharToKeyInfo(ch)
                if info then
                    table.insert(events, { time = currentTime, duration = step, notes = { { midi = info.midi, hold = step * 1.05 } }, rolled = false })
                    currentTime = currentTime + step
                end
                i = i + 1
            end
        end
        return events, currentTime
    end

    function SheetParser.parseMidi2Lua(src, defaultBpm)
        local events = {}
        local currentTime = 0
        local bpm = tonumber(defaultBpm) or 120
        local pendingNotes = {}

        local function flushPending(stepDur)
            if #pendingNotes > 0 then
                table.insert(events, {
                    time = currentTime,
                    duration = stepDur or 0.15,
                    notes = pendingNotes,
                    rolled = (#pendingNotes >= 3)
                })
                pendingNotes = {}
            end
        end

        for line in tostring(src or ""):gmatch("[^\r\n]+") do
            local newBpm = line:match("bpm%s*=%s*(%d+%.?%d*)")
            if newBpm then bpm = tonumber(newBpm) or bpm end

            local kChar, holdArg, bpmArg = line:match('keypress%s*%(%s*["\'](.-)["\']%s*,%s*([^,%)]+)%s*,?%s*([^%)]*)%)')
            if kChar then
                local b = tonumber(bpmArg) or bpm
                local secPerBeat = 60 / math.max(20, b)
                local hold = (tonumber(holdArg) or 0.35) * secPerBeat
                for i = 1, #kChar do
                    local ch = kChar:sub(i, i)
                    local info = NoteMapper.vpCharToKeyInfo(ch)
                    if info then
                        table.insert(pendingNotes, { midi = info.midi, hold = math.clamp(hold, 0.06, 3.5) })
                    end
                end
            else
                local restBeats, rBpm = line:match("rest%s*%(%s*([%d%.]+)%s*,?%s*([^%)]*)%)")
                if restBeats then
                    local b = tonumber(rBpm) or bpm
                    local dt = (tonumber(restBeats) or 0.25) * (60 / math.max(20, b))
                    flushPending(dt)
                    currentTime = currentTime + dt
                end
            end
        end
        flushPending(0.2)
        return events, currentTime
    end

    function SheetParser.compileSong(songData)
        local sheet = tostring(songData.sheet or "")
        if songData.format == "midi2lua" or sheet:find("keypress%s*%(") then
            return SheetParser.parseMidi2Lua(sheet, songData.bpm or 120)
        end
        if songData.format == "vp" then
            return SheetParser.parseVPSheet(sheet, songData.bpm or 110)
        end
        return SheetParser.parseMusicalNotation(sheet, songData.bpm or 100)
    end

    local PianoEngine = {}
    PianoEngine.__index = PianoEngine

    function PianoEngine.new()
        local self = setmetatable({}, PianoEngine)
        self.isPlaying = false
        self.isPaused = false
        self.speed = 1.0
        self.transpose = 0
        self.chordRollMs = 14
        self.humanizeMs = 10
        self.sustainScale = 0.94
        self.autoSustain = true
        self.handMode = "all" -- "all" | "left" (midi < 60) | "right" (midi >= 60)
        self.loopMode = "none"
        self.currentSong = nil
        self.events = {}
        self.totalDuration = 0
        self.currentIndex = 1
        self.elapsedTime = 0
        self.activeHeldKeys = {}
        self.playSessionId = 0
        self.onProgress = nil
        self.onNoteHit = nil
        self.onNoteRelease = nil
        self.onSongFinished = nil
        self.onStateChanged = nil
        return self
    end

    function PianoEngine:_sendKey(isDown, keyCode)
        if not Util.Services.VIM then return end
        pcall(function()
            Util.Services.VIM:SendKeyEvent(isDown, keyCode, false, game)
        end)
    end

    function PianoEngine:releaseAllKeys()
        self:_sendKey(false, Enum.KeyCode.LeftShift)
        self:_sendKey(false, Enum.KeyCode.Space)
        for kc, _ in pairs(self.activeHeldKeys) do
            self:_sendKey(false, kc)
            self.activeHeldKeys[kc] = nil
        end
    end

    function PianoEngine:setAutoSustain(v)
        self.autoSustain = (v == true)
        if not self.autoSustain then
            self:_sendKey(false, Enum.KeyCode.Space)
        end
    end

    function PianoEngine:_pressKeyInfo(keyInfo, holdSeconds)
        if not keyInfo then return end
        if self.handMode == "left" and keyInfo.midi >= 60 then return end
        if self.handMode == "right" and keyInfo.midi < 60 then return end
        local kc = keyInfo.keyCode
        if self.activeHeldKeys[kc] then self:_sendKey(false, kc) end

        if keyInfo.shift then
            self:_sendKey(true, Enum.KeyCode.LeftShift)
            self:_sendKey(true, kc)
            self:_sendKey(false, Enum.KeyCode.LeftShift)
        else
            self:_sendKey(false, Enum.KeyCode.LeftShift)
            self:_sendKey(true, kc)
        end

        local token = {}
        self.activeHeldKeys[kc] = token
        if self.onNoteHit then task.spawn(self.onNoteHit, keyInfo) end

        local releaseAfter = math.clamp(holdSeconds * self.sustainScale, 0.04, 4.0)
        local session = self.playSessionId
        task.delay(releaseAfter, function()
            if self.activeHeldKeys[kc] == token and self.playSessionId == session then
                self.activeHeldKeys[kc] = nil
                self:_sendKey(false, kc)
                if self.onNoteRelease then pcall(self.onNoteRelease, keyInfo) end
            end
        end)
    end

    function PianoEngine:_playEvent(event)
        if not event or not event.notes or #event.notes == 0 then return end
        local resolved = {}
        for _, n in ipairs(event.notes) do
            local info = NoteMapper.midiToKeyInfo(n.midi + self.transpose)
            if info then
                table.insert(resolved, { info = info, hold = (n.hold or event.duration) / self.speed })
            end
        end
        table.sort(resolved, function(a, b) return a.info.midi < b.info.midi end)

        local rollDelay = self.chordRollMs / 1000
        if event.rolled then rollDelay = math.max(rollDelay, 0.022) end

        if #resolved > 1 and rollDelay > 0.001 then
            for i, item in ipairs(resolved) do
                if i == 1 then
                    self:_pressKeyInfo(item.info, item.hold)
                else
                    local session = self.playSessionId
                    task.delay((i - 1) * rollDelay, function()
                        if self.isPlaying and not self.isPaused and self.playSessionId == session then
                            self:_pressKeyInfo(item.info, item.hold)
                        end
                    end)
                end
            end
        else
            local unshifted, shifted = {}, {}
            for _, item in ipairs(resolved) do
                if item.info.shift then table.insert(shifted, item)
                else table.insert(unshifted, item) end
            end
            for _, item in ipairs(unshifted) do self:_pressKeyInfo(item.info, item.hold) end
            for _, item in ipairs(shifted) do self:_pressKeyInfo(item.info, item.hold) end
        end
    end

    function PianoEngine:loadSong(songData)
        self:stop()
        self.currentSong = songData
        local events, totalDur = SheetParser.compileSong(songData)
        self.events = events
        self.totalDuration = math.max(totalDur, 0.1)
        self.currentIndex = 1
        self.elapsedTime = 0
        if self.onStateChanged then self.onStateChanged() end
    end

    function PianoEngine:play(songData)
        if songData then self:loadSong(songData)
        elseif not self.currentSong then return end

        if self.isPaused then
            self.isPaused = false
            self.isPlaying = true
            if self.onStateChanged then self.onStateChanged() end
            return
        end

        self.playSessionId = self.playSessionId + 1
        local mySession = self.playSessionId
        self.isPlaying = true
        self.isPaused = false
        if self.currentIndex > #self.events then
            self.currentIndex = 1
            self.elapsedTime = 0
        end
        if self.onStateChanged then self.onStateChanged() end

        task.spawn(function()
            local lastClock = os.clock()
            while self.isPlaying and self.playSessionId == mySession do
                if self.isPaused then
                    lastClock = os.clock()
                    task.wait(0.05)
                else
                    if self.currentIndex > #self.events then
                        local tailWait = math.max(0, (self.totalDuration - self.elapsedTime) / self.speed)
                        if tailWait > 0.02 then
                            task.wait(math.min(tailWait, 0.25))
                            self.elapsedTime = self.totalDuration
                        end
                        if self.playSessionId ~= mySession then break end
                        self:releaseAllKeys()
                        self.isPlaying = false
                        self.isPaused = false
                        if self.onProgress then pcall(self.onProgress, self.totalDuration, self.totalDuration) end
                        if self.onStateChanged then pcall(self.onStateChanged) end
                        if self.onSongFinished then task.spawn(self.onSongFinished) end
                        break
                    end

                    local now = os.clock()
                    local dt = (now - lastClock) * self.speed
                    lastClock = now
                    self.elapsedTime = self.elapsedTime + dt

                    while self.currentIndex <= #self.events and self.events[self.currentIndex].time <= self.elapsedTime do
                        if self.playSessionId ~= mySession or not self.isPlaying or self.isPaused then break end
                        self:_playEvent(self.events[self.currentIndex])
                        self.currentIndex = self.currentIndex + 1
                    end

                    if self.onProgress then
                        pcall(self.onProgress, math.min(self.elapsedTime, self.totalDuration), self.totalDuration)
                    end

                    if self.currentIndex <= #self.events then
                        local waitReal = (self.events[self.currentIndex].time - self.elapsedTime) / self.speed
                        if self.humanizeMs > 0 and waitReal > 0.04 then
                            waitReal = math.max(0.005, waitReal + (((math.random() * 2) - 1) * (self.humanizeMs / 1000)))
                        end
                        if waitReal > 0.03 then task.wait(math.min(waitReal * 0.85, 0.06))
                        else Util.Services.RunService.Heartbeat:Wait() end
                    else
                        Util.Services.RunService.Heartbeat:Wait()
                    end
                end
            end
        end)
    end

    function PianoEngine:pause()
        if not self.isPlaying then return end
        self.isPaused = not self.isPaused
        if self.isPaused then self:releaseAllKeys() end
        if self.onStateChanged then self.onStateChanged() end
    end

    function PianoEngine:stop()
        self.playSessionId = self.playSessionId + 1
        self.isPlaying = false
        self.isPaused = false
        self.currentIndex = 1
        self.elapsedTime = 0
        self:releaseAllKeys()
        if self.onProgress then pcall(self.onProgress, 0, self.totalDuration) end
        if self.onStateChanged then self.onStateChanged() end
    end

    function PianoEngine:seekPercent(pct)
        if #self.events == 0 then return end
        pct = math.clamp(pct, 0, 1)
        local target = pct * self.totalDuration
        self:releaseAllKeys()
        self.elapsedTime = target
        local idx = 1
        while idx <= #self.events and self.events[idx].time < target do
            idx = idx + 1
        end
        self.currentIndex = idx
        if self.onProgress then pcall(self.onProgress, self.elapsedTime, self.totalDuration) end
    end

    return {
        NoteMapper = NoteMapper,
        SheetParser = SheetParser,
        PianoEngine = PianoEngine
    }
end
