--[[
    =========================================================================
    TempoHub - Concert Piano Auto-Player (Roblox)
    Single-File Edition (Organized by Classes)
    -------------------------------------------------------------------------
    Classes internas:
      1. NoteMapper    -> Mapeamento MIDI / Notas musicais <-> Teclado 61 teclas
      2. SheetParser   -> Parser de notação musical avançada + Virtual Piano Sheets
      3. PianoEngine   -> Motor de execução com compensação de drift, roll, rubato e sustain
      4. SongLibrary   -> Biblioteca separada por classes (Desenhos, Melancólicas, Anime/Jogos, Clássicas)
      5. PlaylistMgr   -> Listas personalizadas, Fila (Queue), Favoritos e Persistência
      6. TempoHubUI    -> Interface completa, moderna, responsiva e com piano ao vivo
    =========================================================================
]]

-- Limpeza caso o usuário execute o script mais de uma vez
do
    local env = (getgenv and getgenv()) or _G
    if env.TempoHubCleanup then
        pcall(env.TempoHubCleanup)
    end
end

local Services = {}
do
    local function getService(name)
        local svc = game:GetService(name)
        if cloneref then
            local ok, cloned = pcall(cloneref, svc)
            if ok and cloned then return cloned end
        end
        return svc
    end

    Services.Players = getService("Players")
    Services.UserInputService = getService("UserInputService")
    Services.TweenService = getService("TweenService")
    Services.HttpService = getService("HttpService")
    Services.CoreGui = getService("CoreGui")
    Services.RunService = getService("RunService")
    Services.VIM = getService("VirtualInputManager")
end

-- =========================================================================
-- CLASSE 1: NoteMapper
-- Mapeia notas musicais (ex: "C4", "F#5", "Bb3") e sheets Virtual Piano
-- para Enum.KeyCode + estado de Shift (61 teclas: C2 até C7).
-- =========================================================================
local NoteMapper = {}
NoteMapper.__index = NoteMapper

do
    -- Sequência padrão de 61 teclas do Virtual Piano (C2 = MIDI 36 até C7 = MIDI 96)
    -- Letras minúsculas / números = teclas brancas (sem Shift)
    -- Letras maiúsculas / símbolos = teclas pretas (com Shift)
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

    local NOTE_OFFSETS = {
        C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11
    }

    local MIDI_NAMES = { "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B" }

    function NoteMapper.noteNameToMidi(noteStr)
        local letter, accidental, octave = noteStr:match("^([A-Ga-g])([#b]?)(-?%d+)$")
        if not letter then return nil end
        local base = NOTE_OFFSETS[letter:upper()]
        if not base then return nil end
        local oct = tonumber(octave)
        local acc = 0
        if accidental == "#" then acc = 1
        elseif accidental == "b" then acc = -1 end
        return (oct + 1) * 12 + base + acc
    end

    function NoteMapper.midiToKeyInfo(midi)
        if not midi then return nil end
        -- Dobra oitava automaticamente se estiver fora do alcance de 61 teclas (C2=36 .. C7=96)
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
end

-- =========================================================================
-- CLASSE 2: SheetParser
-- Converte tanto a notação musical TempoHub (precisão total) quanto
-- partituras clássicas de Virtual Piano (ex: "[tuo] a s - [ypd]")
-- =========================================================================
local SheetParser = {}

do
    -- Formato TempoHub: tokens separados por espaço ou '|'
    -- Exemplo: "C3@2+E4+G4:0.5"  (toca C3 segurando 2 tempos, E4 e G4 por 0.5, avança 0.5)
    -- Sufixo "~" no token ativa chord roll extra (arpeggio expressivo)
    -- "_" ou "R" representa pausa (rest)
    function SheetParser.parseMusicalNotation(notationStr, bpm)
        local events = {}
        local secondsPerBeat = 60 / (bpm or 100)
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

                local stepSeconds = beats * secondsPerBeat
                local notes = {}

                if notesPart ~= "_" and notesPart ~= "R" then
                    for noteSpec in notesPart:gmatch("[^%+]+") do
                        local nName, holdBeatsStr = noteSpec:match("^([^@]+)@([%d%.]+)$")
                        local holdBeats = tonumber(holdBeatsStr)
                        if not nName then
                            nName = noteSpec
                            holdBeats = beats
                        end
                        local midi = NoteMapper.noteNameToMidi(nName)
                        if midi then
                            table.insert(notes, {
                                midi = midi,
                                hold = holdBeats * secondsPerBeat
                            })
                        end
                    end
                end

                table.insert(events, {
                    time = currentTime,
                    duration = stepSeconds,
                    notes = notes,
                    rolled = rolled
                })

                currentTime = currentTime + stepSeconds
            end
        end

        return events, currentTime
    end

    -- Parser de Partitura Virtual Piano (para aba Importar)
    -- Suporta: [abc] acordes, - ou . pausas, | pausa longa, letras soltas
    function SheetParser.parseVPSheet(sheetStr, bpm)
        local events = {}
        local secondsPerBeat = 60 / (bpm or 110)
        local step = secondsPerBeat * 0.5 -- padrão: colcheia por símbolo
        local currentTime = 0
        local i = 1
        local len = #sheetStr

        while i <= len do
            local ch = sheetStr:sub(i, i)
            if ch == "[" then
                local closeIdx = sheetStr:find("]", i + 1, true)
                if closeIdx then
                    local inside = sheetStr:sub(i + 1, closeIdx - 1)
                    local notes = {}
                    for k = 1, #inside do
                        local c = inside:sub(k, k)
                        local info = NoteMapper.vpCharToKeyInfo(c)
                        if info then
                            table.insert(notes, {
                                midi = info.midi,
                                hold = step * 1.15
                            })
                        end
                    end
                    if #notes > 0 then
                        table.insert(events, {
                            time = currentTime,
                            duration = step,
                            notes = notes,
                            rolled = (#notes >= 3)
                        })
                        currentTime = currentTime + step
                    end
                    i = closeIdx + 1
                else
                    i = i + 1
                end
            elseif ch == "-" or ch == "." or ch == " " then
                -- Pausa curta
                if ch == "-" then
                    currentTime = currentTime + step
                elseif ch == " " then
                    currentTime = currentTime + (step * 0.45)
                else
                    currentTime = currentTime + (step * 0.5)
                end
                i = i + 1
            elseif ch == "|" or ch == "\n" then
                currentTime = currentTime + (step * 1.5)
                i = i + 1
            else
                local info = NoteMapper.vpCharToKeyInfo(ch)
                if info then
                    table.insert(events, {
                        time = currentTime,
                        duration = step,
                        notes = { { midi = info.midi, hold = step * 1.05 } },
                        rolled = false
                    })
                    currentTime = currentTime + step
                end
                i = i + 1
            end
        end

        return events, currentTime
    end

    function SheetParser.compileSong(songData)
        if songData.format == "vp" then
            return SheetParser.parseVPSheet(songData.sheet, songData.bpm or 110)
        else
            return SheetParser.parseMusicalNotation(songData.sheet, songData.bpm or 100)
        end
    end
end

-- =========================================================================
-- CLASSE 3: PianoEngine
-- Motor de execução com precisão rítmica (os.clock), manipulação segura
-- de Shift+Tecla, chord rolling expressivo, sustain real e controle total.
-- =========================================================================
local PianoEngine = {}
PianoEngine.__index = PianoEngine

function PianoEngine.new()
    local self = setmetatable({}, PianoEngine)
    self.isPlaying = false
    self.isPaused = false
    self.speed = 1.0
    self.transpose = 0
    self.chordRollMs = 14       -- Arpeggio sutil nos acordes (ms)
    self.humanizeMs = 6         -- Rubato/humanização sutil (ms)
    self.sustainScale = 0.92    -- Duração do pressionamento da tecla
    self.loopMode = "none"      -- "none", "song", "list"

    self.currentSong = nil
    self.events = {}
    self.totalDuration = 0
    self.currentIndex = 1
    self.elapsedTime = 0

    self.activeHeldKeys = {}    -- [KeyCode] = releaseToken
    self.playSessionId = 0

    -- Callbacks para a UI
    self.onProgress = nil       -- function(elapsed, total, idx, totalEvents)
    self.onNoteHit = nil        -- function(keyInfo)
    self.onNoteRelease = nil    -- function(keyInfo)
    self.onSongFinished = nil   -- function()
    self.onStateChanged = nil   -- function()
    return self
end

function PianoEngine:_sendKey(isDown, keyCode)
    pcall(function()
        Services.VIM:SendKeyEvent(isDown, keyCode, false, game)
    end)
end

function PianoEngine:releaseAllKeys()
    self:_sendKey(false, Enum.KeyCode.LeftShift)
    for keyCode, _ in pairs(self.activeHeldKeys) do
        self:_sendKey(false, keyCode)
        self.activeHeldKeys[keyCode] = nil
    end
end

function PianoEngine:_pressKeyInfo(keyInfo, holdSeconds)
    if not keyInfo then return end
    local kc = keyInfo.keyCode

    -- Se a mesma tecla já estava pressionada, solta rapidamente antes de re-atacar (repetição limpa)
    if self.activeHeldKeys[kc] then
        self:_sendKey(false, kc)
    end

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

    if self.onNoteHit then
        task.spawn(self.onNoteHit, keyInfo)
    end

    local releaseAfter = math.clamp(holdSeconds * self.sustainScale, 0.04, 4.0)
    local session = self.playSessionId
    task.delay(releaseAfter, function()
        if self.activeHeldKeys[kc] == token and self.playSessionId == session then
            self.activeHeldKeys[kc] = nil
            self:_sendKey(false, kc)
            if self.onNoteRelease then
                pcall(self.onNoteRelease, keyInfo)
            end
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

    -- Ordena do grave para o agudo para que o chord roll soe como mão de pianista real
    table.sort(resolved, function(a, b)
        return a.info.midi < b.info.midi
    end)

    local rollDelay = (self.chordRollMs / 1000)
    if event.rolled then
        rollDelay = math.max(rollDelay, 0.022)
    end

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
        -- Sem roll: agrupa sem Shift primeiro e com Shift depois para evitar conflito de tecla
        local unshifted, shifted = {}, {}
        for _, item in ipairs(resolved) do
            if item.info.shift then
                table.insert(shifted, item)
            else
                table.insert(unshifted, item)
            end
        end
        if #unshifted > 0 then
            self:_sendKey(false, Enum.KeyCode.LeftShift)
            for _, item in ipairs(unshifted) do
                self:_pressKeyInfo(item.info, item.hold)
            end
        end
        if #shifted > 0 then
            for _, item in ipairs(shifted) do
                self:_pressKeyInfo(item.info, item.hold)
            end
        end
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
    if songData then
        self:loadSong(songData)
    elseif not self.currentSong then
        return
    end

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
                    -- Espera o restante da última nota
                    local tailWait = math.max(0, (self.totalDuration - self.elapsedTime) / self.speed)
                    if tailWait > 0.02 then
                        task.wait(math.min(tailWait, 0.25))
                        self.elapsedTime = self.totalDuration
                    end
                    if self.playSessionId ~= mySession then break end
                    self:releaseAllKeys()
                    self.isPlaying = false
                    self.isPaused = false
                    if self.onProgress then
                        pcall(self.onProgress, self.totalDuration, self.totalDuration, #self.events, #self.events)
                    end
                    if self.onStateChanged then pcall(self.onStateChanged) end
                    if self.onSongFinished then task.spawn(self.onSongFinished) end
                    break
                end

                local ev = self.events[self.currentIndex]
                local now = os.clock()
                local dt = (now - lastClock) * self.speed
                lastClock = now
                self.elapsedTime = self.elapsedTime + dt

                -- Dispara todos os eventos cujo tempo já chegou
                while self.currentIndex <= #self.events and self.events[self.currentIndex].time <= self.elapsedTime do
                    if self.playSessionId ~= mySession or not self.isPlaying or self.isPaused then break end
                    self:_playEvent(self.events[self.currentIndex])
                    self.currentIndex = self.currentIndex + 1
                end

                if self.onProgress then
                    pcall(self.onProgress, math.min(self.elapsedTime, self.totalDuration), self.totalDuration, self.currentIndex - 1, #self.events)
                end

                -- Espera adaptativa com micro-humanização opcional
                if self.currentIndex <= #self.events then
                    local nextTime = self.events[self.currentIndex].time
                    local waitReal = (nextTime - self.elapsedTime) / self.speed
                    if self.humanizeMs > 0 and waitReal > 0.04 then
                        local jitter = ((math.random() * 2) - 1) * (self.humanizeMs / 1000)
                        waitReal = math.max(0.005, waitReal + jitter)
                    end
                    if waitReal > 0.03 then
                        task.wait(math.min(waitReal * 0.85, 0.06))
                    else
                        Services.RunService.Heartbeat:Wait()
                    end
                else
                    Services.RunService.Heartbeat:Wait()
                end
            end
        end
    end)
end

function PianoEngine:pause()
    if not self.isPlaying then return end
    self.isPaused = not self.isPaused
    if self.isPaused then
        self:releaseAllKeys()
    end
    if self.onStateChanged then self.onStateChanged() end
end

function PianoEngine:stop()
    self.playSessionId = self.playSessionId + 1
    self.isPlaying = false
    self.isPaused = false
    self.currentIndex = 1
    self.elapsedTime = 0
    self:releaseAllKeys()
    if self.onProgress then
        pcall(self.onProgress, 0, self.totalDuration, 0, #self.events)
    end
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
    if self.onProgress then
        pcall(self.onProgress, self.elapsedTime, self.totalDuration, self.currentIndex - 1, #self.events)
    end
end

-- =========================================================================
-- CLASSE 4: SongLibrary
-- Repertório completo separado por Classes (Desenhos, Melancólicas,
-- Anime & Jogos, Clássicas & Virtuoso), com arranjos a duas mãos!
-- =========================================================================
local SongLibrary = {}
SongLibrary.Classes = {
    "Todas",
    "Desenhos & Animações",
    "Melancólicas",
    "Anime & Jogos",
    "Clássicas & Virtuoso",
    "Personalizadas"
}

SongLibrary.Songs = {}

-- Bloco 1: Desenhos & Animações (Gravity Falls, Steven Universe, Adventure Time, Avatar, Over the Garden Wall)
do
    local function add(song)
        song.id = song.id or (song.class .. "::" .. song.title)
        table.insert(SongLibrary.Songs, song)
    end

    add({
        title = "Gravity Falls - Main Theme",
        artist = "Brad Breeck",
        class = "Desenhos & Animações",
        bpm = 160,
        difficulty = "Avançado",
        description = "Arpejo icônico em Ré menor + tema principal completo a duas mãos",
        sheet = [[
            D3@1+D4:0.5 F4:0.5 A4:0.5 D5:0.5 F4:0.5 A4:0.5 D5:0.5 A4:0.5
            D3@1+D4:0.5 F4:0.5 A4:0.5 D5:0.5 F4:0.5 A4:0.5 D5:0.5 A4:0.5
            Bb2@1+Bb3:0.5 D4:0.5 F4:0.5 Bb4:0.5 D4:0.5 F4:0.5 Bb4:0.5 F4:0.5
            A2@1+A3:0.5 C#4:0.5 E4:0.5 A4:0.5 C#4:0.5 E4:0.5 A4:0.5 E4:0.5
            |
            D2@2+D3@2+D4:1.5 E4:0.5 F2@2+F3@2+F4:2
            A2@2+A3@2+A4:0.75 G4:0.75 A4:0.5 C3@2+C4@2+C4:2
            D2@2+D3@2+D4:1.5 E4:0.5 F2@2+F3@2+F4:2
            E2@2+E3@2+E4:1 G4:1 A4:1 G4:0.5 F4:0.5
            |
            D2@1+D3@1+F4:0.5 F4:0.5 A3@1+F4:0.5 A4:0.5 D2@1+A4:0.5 G4:0.5 A3@1+F4:1
            Bb2@1+Bb3@1+A4:0.5 A4:0.5 F3@1+A4:0.5 G4:0.5 Bb2@1+A4:0.5 G4:0.5 F3@1+F4:1
            D2@1+D3@1+F4:0.5 F4:0.5 A3@1+F4:0.5 A4:0.5 D2@1+A4:0.5 G4:0.5 A3@1+F4:1
            A2@1+A3@1+A4:0.5 A4:0.5 E3@1+A4:0.5 C#5:0.5 A2@1+C#5:0.5 C#5:0.5 E3@1+A4:1
            |
            D2@1+D3@1+F4:0.5 F4:0.5 A3@1+F4:0.5 A4:0.5 D2@1+A4:0.5 G4:0.5 A3@1+F4:1
            Bb2@1+Bb3@1+Bb4:0.5 Bb4:0.5 F3@1+Bb4:0.5 G4:0.5 C3@1+C5:0.5 A4:0.5 G3@1+D5:1
            D2@2+A2@2+D3@2+F4+A4+D5:2~ _:0.5 D5:0.5 C#5:0.5 D5:1.5
            D1+D2+D3+D4+F4+A4+D5:3~
        ]]
    })

    add({
        title = "Steven Universe - Love Like You",
        artist = "Rebecca Sugar",
        class = "Desenhos & Animações",
        bpm = 92,
        difficulty = "Intermediário",
        description = "Acordes jazz-pop suaves (Fmaj7, Em7, A7, Dm7) com melodia expressiva",
        sheet = [[
            F2@2+A3@2+C4@2+E4@2:0.5~ C4:0.5 D4:0.5 E4:0.5 F4:0.5 G4:0.5 E4:0.5 D4:0.5
            E2@2+G3@2+B3@2+D4@2:0.5~ _:0.5 D4:0.5 E4:0.5 A2@2+G3@2+C#4@2+F4:0.5 G4:0.5 F4:0.5 E4:0.5
            D2@2+F3@2+A3@2+C4@2:1~ D4:0.5 E4:0.5 F4:0.5 G4:0.5 A4:0.5 G4:0.5
            G2@2+F3@2+B3@2+D4@2:0.5~ F4:0.5 E4:1 C3@2+E3@2+G3@2+B3@2:1.5~ _:0.5
            |
            F2@2+A3@2+C4@2+E4@2:0.5~ C4:0.5 D4:0.5 E4:0.5 F4:0.5 G4:0.5 A4:0.5 G4:0.5
            E2@2+G3@2+Bb3@2+D4@2:0.5~ F4:0.5 E4:0.5 D4:0.5 A2@2+G3@2+C#4@2+E4:1.5~ _:0.5
            D2@2+F3@2+A3@2+C4@2:0.5~ D4:0.5 E4:0.5 F4:0.5 G4:0.5 A4:0.5 Bb4:0.5 A4:0.5
            G2@2+F3@2+Bb3@2+D4@2:1~ G4:1 C3@2+E3@2+Bb3@2+D4@2:1.5~ A4:0.5
            |
            Bb2@2+D3@2+F3@2+A3@2+F4:2~ Bb2@2+Db3@2+F3@2+G3@2+E4:1.5~ D4:0.5
            A2@2+C3@2+E3@2+G3@2+C4:1.5~ D4:0.5 D2@2+C3@2+F#3@2+A3@2+E4:1.5~ F4:0.5
            G2@2+F3@2+Bb3@2+D4@2+G4:1.5~ A4:0.5 C3@2+E3@2+Bb3@2+D4@2+G4:1.5~ E4:0.5
            F2@4+A3@4+C4@4+E4@4+F4:4~
        ]]
    })

    add({
        title = "Steven Universe - We Are the Crystal Gems",
        artist = "Rebecca Sugar",
        class = "Desenhos & Animações",
        bpm = 132,
        difficulty = "Intermediário",
        description = "Tema alegre e vibrante das Crystal Gems",
        sheet = [[
            Bb2@1.5+F3@1.5+Bb3:0.5 D4:0.5 F4:0.5 Bb2@1.5+G4:1 F4:0.5 D4:0.5
            D2@2+A3@2+C4@2+F4:1.5 D4:0.5 F4:2
            Eb2@1.5+Bb3@1.5+G4:0.5 F4:0.5 Eb4:0.5 Eb2@1.5+D4:1 C4:0.5 Bb3:0.5
            F2@2+C3@2+A3@2+C4:1.5 D4:0.5 C4:2
            |
            Bb2@1.5+F3@1.5+Bb3:0.5 D4:0.5 F4:0.5 Bb2@1.5+G4:1 A4:0.5 Bb4:0.5
            D2@2+A3@2+C5:1 Bb4:0.5 A4:0.5 G4:1 F4:0.5 D4:0.5
            Eb2@1.5+Bb3@1.5+G4:0.5 F4:0.5 D4:0.5 C3@1.5+G3@1.5+C4:1 Bb3:0.5 C4:0.5
            F2@2+C3@2+A3@2+D4:1.5 C4:0.5 Bb2+D3+F3+Bb3:2~
        ]]
    })

    add({
        title = "Steven Universe - It's Over, Isn't It",
        artist = "Rebecca Sugar",
        class = "Desenhos & Animações",
        bpm = 114,
        difficulty = "Avançado",
        description = "Valsa dramática com arpejos emocionantes",
        sheet = [[
            C3@1+G3:0.5 E4:0.5 G4:0.5 C5:0.5 C3@1+G3:0.5 E4:0.5 G4:0.5 B4:0.5
            A2@1+E3:0.5 C4:0.5 E4:0.5 A4:0.5 F2@1+C3:0.5 A3:0.5 C4:0.5 G4:0.5
            |
            C3@1.5+E4:0.5 F4:0.5 G4:0.5 G3@1.5+A4:1 G4:0.5 E4:0.5 C4:0.5
            F2@1.5+C3@1.5+A4:1 G4:0.5 F4:0.5 G2@1.5+D3@1.5+E4:1 D4:0.5 C4:0.5
            C3@1.5+G3@1.5+G4:1 C5:0.5 B4:0.5 A2@1.5+E3@1.5+A4:1 G4:0.5 E4:0.5
            F2@1.5+C3@1.5+F4:1 A4:0.5 G4:0.5 G2@1.5+D3@1.5+F4:1 E4:0.5 D4:0.5
            C3@1.5+G3@1.5+D4:0.5 E4:0.5 F4:0.5 G2@1.5+D3@1.5+G4:1 A4:0.5 G4:0.5
            C2+G2+C3+E3+G3+C4:3~
        ]]
    })

    add({
        title = "Adventure Time - Come Along With Me",
        artist = "Ashley Eriksson",
        class = "Desenhos & Animações",
        bpm = 104,
        difficulty = "Fácil / Intermediário",
        description = "Island Song — doce, nostálgica e relaxante",
        sheet = [[
            G2@2+D3@2+F#3@2+B4:0.5 D5:0.5 B4:0.5 A4:0.5 G4:2
            G2@2+D3@2+E3@2+G4:0.5 A4:0.5 B4:0.5 A4:0.5 G4:0.5 E4:1.5
            C3@2+E3@2+G3@2+B3@2+E4:0.5 G4:0.5 A4:0.5 B4:0.5 A4:1 G4:1
            D3@2+F#3@2+A3@2+C4@2+F#4:1.5 G4:0.5 A4:2
            |
            G2@2+D3@2+F#3@2+B4:0.5 D5:0.5 B4:0.5 A4:0.5 G4:1.5 A4:0.5
            E2@2+B2@2+G3@2+B4:0.5 A4:0.5 G4:0.5 E4:0.5 D4:2
            C3@2+E3@2+G3@2+B3@2+E4:0.5 G4:0.5 A4:0.5 G4:0.5 D3@2+F#3@2+A3@2+D4@2+F#4:1.5 E4:0.5
            G2+D3+G3+B3+D4+G4:3~
        ]]
    })

    add({
        title = "Avatar - Avatar's Love",
        artist = "Jeremy Zuckerman",
        class = "Desenhos & Animações",
        bpm = 84,
        difficulty = "Fácil",
        description = "Melodia etérea e pacífica estilo kalimba/piano",
        sheet = [[
            F3@1+C4:0.5 A4:0.5 G4:0.5 F4:0.5 E4:1 C4:1
            G3@1+D4:0.5 B4:0.5 A4:0.5 G4:0.5 F4:1 D4:1
            E3@1+B3:0.5 G4:0.5 F4:0.5 E4:0.5 D4:1 B3:1
            A2@2+E3@2+A3@2+C4:2~ _:0.5 E4:0.5 G4:0.5 A4:0.5
            |
            F3@2+C4@2+A4:1 G4:0.5 F4:0.5 G3@2+D4@2+E4:1 D4:1
            A2@2+E3@2+C4@2+E4:1.5 D4:0.5 C4:2
            F2@2+C3@2+A3@2+C4@2+A4:1.5 G4:0.5 G2@2+D3@2+B3@2+G4:1.5 E4:0.5
            A2+E3+A3+C4+E4:3~
        ]]
    })

    add({
        title = "Over the Garden Wall - Into the Unknown",
        artist = "The Blasting Company",
        class = "Desenhos & Animações",
        bpm = 96,
        difficulty = "Intermediário",
        description = "Valsa sombria e poética do desenho O Segredo Além do Jardim",
        sheet = [[
            A2@1.5+E3@1.5+A4:1 B4:0.5 C5:1.5
            E2@1.5+B2@1.5+G#4:1 A4:0.5 B4:1.5
            F2@1.5+C3@1.5+A4:1 G4:0.5 F4:1.5
            E2@1.5+B2@1.5+E4:2.5 _:0.5
            |
            D2@1.5+A2@1.5+F4:1 G4:0.5 A4:1.5
            A2@1.5+E3@1.5+E4:1 F4:0.5 E4:1.5
            D2@1.5+A2@1.5+D4:1 C4:0.5 B3:1.5
            A2+E3+A3+C4+E4:3~
        ]]
    })
end

-- Bloco 2: Melancólicas (Married Life, River Flows in You, Nuvole Bianche, Gymnopédie, Moonlight Sonata, Minecraft)
do
    local function add(song)
        song.id = song.id or (song.class .. "::" .. song.title)
        table.insert(SongLibrary.Songs, song)
    end

    add({
        title = "Up (Altas Aventuras) - Married Life",
        artist = "Michael Giacchino",
        class = "Melancólicas",
        bpm = 138,
        difficulty = "Intermediário",
        description = "Começa como uma valsa doce e cai na passagem nostálgica e melancólica",
        sheet = [[
            F2@1+F4:0.5 A3+C4@1+A4:0.5 F4:0.5 A3+C4@1+E4:1
            F2@1+F4:0.5 A3+C4@1+A4:0.5 F4:0.5 A3+C4@1+D4:1
            Bb2@1+D4:0.5 F3+Bb3@1+F4:0.5 D4:0.5 F3+Bb3@1+C4:1
            C2@1+C4:0.5 G3+Bb3@1+E4:0.5 G4:0.5 G3+Bb3@1+Bb4:0.5 A4:0.5
            |
            F2@1+F4:0.5 A3+C4@1+A4:0.5 F4:0.5 A3+C4@1+E4:1
            D2@1+F4:0.5 A3+D4@1+A4:0.5 F4:0.5 A3+D4@1+D4:1
            G2@1.5+Bb3@1.5+D4@1.5+G4:1.5 C3@1.5+E3@1.5+Bb3@1.5+E4:1.5
            F2+C3+F3+A3+F4:3~
            |
            D2@2+A2@2+F4:1.5 E4:0.5 D4:1
            Bb1@2+F2@2+D4:1.5 C4:0.5 Bb3:1
            G2@2+D3@2+Bb3:1.5 C4:0.5 A2@2+E3@2+C#4:1
            D2+A2+D3+F3+A3+D4:3~
        ]]
    })

    add({
        title = "River Flows in You",
        artist = "Yiruma",
        class = "Melancólicas",
        bpm = 74,
        difficulty = "Avançado",
        description = "Clássico melancólico moderno com arpejos fluidos em Lá maior",
        sheet = [[
            F#2@1.5+A4:0.5 C#3@1+G#4:0.5 F#3@1+A4:0.5 G#4:0.5 A4:0.5 E4:0.5 A4:0.5 D2@1.5+D4:1
            A2@1+E3:0.5 A3:0.5 C#4:0.5 E4:0.5 E2@1.5+B2@1.5+E3:1
            F#2@1.5+A4:0.5 C#3@1+G#4:0.5 F#3@1+A4:0.5 G#4:0.5 A4:0.5 E4:0.5 A4:0.5 D2@1.5+D4:1
            A2@1+E3:0.5 A3:0.5 C#4:0.5 E4:0.5 E2@1.5+B2@1.5+G#3:1
            |
            F#2@1+C#3@1+A4:0.5 B4:0.5 C#5:0.5 A4:0.25 B4:0.25 C#5:0.5 D2@1+A2@1+D5:0.5 E5:0.5 C#5:0.5 B4:0.5
            A2@1+E3@1+A4:0.5 G#4:0.5 F#4:0.5 E4:0.5 E2@1+B2@1+G#4:0.5 A4:0.5 B4:0.5 G#4:0.5
            F#2@1+C#3@1+A4:0.5 B4:0.5 C#5:0.5 A4:0.25 B4:0.25 C#5:0.5 D2@1+A2@1+D5:0.5 E5:0.5 F#5:0.5 E5:0.5
            A2@1+E3@1+C#5:0.5 B4:0.5 A4:0.5 G#4:0.5 E2@1+B2@1+G#4:1 F#4:0.5 E4:0.5
            F#2+C#3+F#3+A3+C#4+F#4:3~
        ]]
    })

    add({
        title = "Nuvole Bianche",
        artist = "Ludovico Einaudi",
        class = "Melancólicas",
        bpm = 68,
        difficulty = "Avançado",
        description = "Arpejos hipnóticos e profundos em Fá menor",
        sheet = [[
            F2@1+C3@1+F3:0.5 Ab3:0.5 C4:0.5 F4:0.5 Db2@1+Ab2@1+Db3:0.5 F3:0.5 Ab3:0.5 Db4:0.5
            Ab2@1+Eb3@1+Ab3:0.5 C4:0.5 Eb4:0.5 Ab4:0.5 Eb2@1+Bb2@1+Eb3:0.5 G3:0.5 Bb3:0.5 Eb4:0.5
            |
            F2@2+C3@2+F3@2+C5:1 Bb4:0.5 Ab4:0.5 Db2@2+Ab2@2+Db3@2+Ab4:1 G4:0.5 F4:0.5
            Ab2@2+Eb3@2+Ab3@2+Eb4:1 F4:0.5 G4:0.5 Eb2@2+Bb2@2+Eb3@2+G4:1.5 F4:0.5
            F2@2+C3@2+Ab3@2+C5:0.5 Db5:0.5 C5:0.5 Bb4:0.5 Db2@2+Ab2@2+F3@2+Ab4:0.5 Bb4:0.5 Ab4:0.5 G4:0.5
            Ab2@2+Eb3@2+C4@2+Ab4:0.5 G4:0.5 F4:0.5 Eb4:0.5 Eb2@2+Bb2@2+G3@2+G4:2
            F2+C3+F3+Ab3+C4+F4:3~
        ]]
    })

    add({
        title = "Gymnopédie No. 1",
        artist = "Erik Satie",
        class = "Melancólicas",
        bpm = 72,
        difficulty = "Fácil / Intermediário",
        description = "Valsa lenta, contemplativa e melancólica clássica",
        sheet = [[
            G2:1 B3+D4+F#4:1 _:1
            D2:1 A3+C#4+F#4:1 _:1
            G2:1 B3+D4+F#4:1 _:1
            D2:1 A3+C#4+F#4:1 _:1
            |
            G2:1 B3+D4+F#4:1 F#5:1
            D2:1 A3+C#4+F#4+A5:1 G5:1
            G2:1 B3+D4+F#4+F#5:1 C#5:1
            D2:1 A3+C#4+F#4+B4:1 C#5:1
            G2:1 B3+D4+F#4+D5:1 A4:1
            D2:1 A3+C#4+F#4:2
            |
            F#2:1 A3+C#4+F#4+F#4:3
            B2:1 D4+F#4+B4:2
            E2:1 G3+B3+D4+E4:2
            D2+A2+D3+F#3+A3+D4:3~
        ]]
    })

    add({
        title = "Moonlight Sonata (1º Mov.)",
        artist = "Ludwig van Beethoven",
        class = "Melancólicas",
        bpm = 54,
        difficulty = "Intermediário",
        description = "Tercinas sombrias e solenes em Dó# menor",
        sheet = [[
            C#2@2+C#3@2+G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
            G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
            B1@2+B2@2+G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
            G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
            |
            A1@2+A2@2+A3:0.333 C#4:0.333 E4:0.333 A3:0.333 C#4:0.333 E4:0.333
            F#1@2+F#2@2+A3:0.333 D4:0.333 F#4:0.333 A3:0.333 D4:0.333 F#4:0.333
            G#1@2+G#2@2+G#3:0.333 C4:0.333 F#4:0.333 G#3:0.333 C#4:0.333 E4:0.333
            |
            C#2@2+C#3@2+G#3:0.333 C#4:0.333 E4:0.333 G#3:0.333 C#4:0.333 E4:0.333
            G#3+G#4:0.333 C#4:0.333 E4:0.333 G#3+G#4:0.333 C#4:0.333 E4:0.333
            D#2@2+D#3@2+A3+A4:0.333 C#4:0.333 F#4:0.333 A3:0.333 C#4:0.333 F#4:0.333
            G#3+G#4:0.333 C#4:0.333 E4:0.333 G#3+F#4:0.333 B3:0.333 D#4:0.333
            C#2+C#3+G#3+C#4+E4:3~
        ]]
    })

    add({
        title = "Minecraft - Sweden",
        artist = "C418",
        class = "Melancólicas",
        bpm = 62,
        difficulty = "Fácil",
        description = "Nostalgia pura em acordes suaves e espaçosos",
        sheet = [[
            A2@3+E3@3+B3@3+C#4@3:2~ E4:1 A4:1
            F#2@3+C#3@3+A3@3+E4@3:2~ C#4:1 B3:1
            D2@3+A2@3+F#3@3+A3@3:2~ E4:1 F#4:1
            E2@3+B2@3+G#3@3+B3@3:2~ E4:1 D4:1
            |
            A2@3+E3@3+C#4@3+A4:2~ G#4:1 F#4:1
            F#2@3+C#3@3+A3@3+E4:2~ C#4:1 A3:1
            D2@3+A2@3+F#3@3+B3:2~ C#4:1 A3:1
            A2+E3+A3+C#4+E4:4~
        ]]
    })

    add({
        title = "Minecraft - Wet Hands",
        artist = "C418",
        class = "Melancólicas",
        bpm = 74,
        difficulty = "Fácil / Intermediário",
        description = "Arpejo doce e nostálgico em Lá maior",
        sheet = [[
            A2@2+A3:0.5 C#4:0.5 E4:0.5 G#4:0.5 E4:0.5 C#4:0.5 A3:1
            D2@2+F#3:0.5 A3:0.5 D4:0.5 E4:0.5 D4:0.5 A3:0.5 F#3:1
            A2@2+A3:0.5 C#4:0.5 E4:0.5 G#4:0.5 A4:0.5 G#4:0.5 E4:1
            D2@2+F#3:0.5 A3:0.5 D4:0.5 F#4:0.5 E4:0.5 D4:0.5 C#4:1
            |
            F#2@2+A3:0.5 C#4:0.5 F#4:0.5 G#4:0.5 A4:1 G#4:0.5 E4:0.5
            D2@2+F#3:0.5 A3:0.5 D4:0.5 E4:0.5 F#4:1 E4:0.5 D4:0.5
            A2+E3+A3+C#4+E4:3~
        ]]
    })
end

-- Bloco 3: Anime & Jogos (Naruto, Spirited Away, Howl's Moving Castle, Undertale, Zelda)
do
    local function add(song)
        song.id = song.id or (song.class .. "::" .. song.title)
        table.insert(SongLibrary.Songs, song)
    end

    add({
        title = "Naruto - Sadness and Sorrow",
        artist = "Toshio Masuda",
        class = "Anime & Jogos",
        bpm = 76,
        difficulty = "Intermediário",
        description = "Tema melancólico icônico com dedilhado suave",
        sheet = [[
            D2@2+A2@2+F4:0.5 E4:0.5 D4:0.5 A3:0.5 D4:1 E4:0.5 F4:0.5
            Bb1@2+F2@2+G4:0.5 F4:0.5 E4:0.5 C4:0.5 D4:2
            C2@2+G2@2+E4:0.5 F4:0.5 G4:0.5 A4:0.5 G4:1 E4:0.5 C4:0.5
            A1@2+E2@2+D4:0.5 E4:0.5 F4:0.5 E4:0.5 D4:2
            |
            D2@2+A2@2+A4:1 D5:0.5 E5:0.5 F5:1 E5:0.5 D5:0.5
            Bb1@2+F2@2+C5:0.5 D5:0.5 C5:0.5 Bb4:0.5 A4:2
            G2@2+D3@2+G4:0.5 A4:0.5 Bb4:0.5 G4:0.5 A2@2+E3@2+A4:1 G4:0.5 E4:0.5
            D2+A2+D3+F3+A3+D4:3~
        ]]
    })

    add({
        title = "Howl's Moving Castle - Merry-Go-Round of Life",
        artist = "Joe Hisaishi",
        class = "Anime & Jogos",
        bpm = 132,
        difficulty = "Avançado",
        description = "Valsa encantadora e melancólica do Studio Ghibli",
        sheet = [[
            D4:0.5 G4:0.5 Bb4:0.5 D5:1 C5:0.5 Bb4:0.5 A4:0.5 G4:0.5 F#4:0.5 A4:1.5
            |
            G2:1 Bb3+D4:1 Bb3+D4:1
            G2:1 Bb3+D4+D4:0.5 G4:0.5 Bb3+D4+Bb4:0.5 D5:0.5
            C2:1 G3+C4+D5:1 G3+C4+C5:0.5 Bb4:0.5
            D2:1 A3+C4+A4:1 A3+C4+Bb4:0.5 G4:0.5
            G2:1 Bb3+D4+F4:1 Bb3+D4+Eb4:0.5 D4:0.5
            |
            Eb2:1 G3+Bb3+Eb4:1 G3+Bb3+G4:0.5 Bb4:0.5
            C2:1 G3+C4+D5:1 G3+C4+C5:0.5 Bb4:0.5
            D2:1 F#3+A3+C4+A4:2
            G2+D3+G3+Bb3+D4+G4:3~
        ]]
    })

    add({
        title = "Spirited Away - One Summer's Day",
        artist = "Joe Hisaishi",
        class = "Anime & Jogos",
        bpm = 80,
        difficulty = "Intermediário",
        description = "Tema contemplativo de A Viagem de Chihiro",
        sheet = [[
            E4+A4:0.5 E4+A4:0.5 E4+A4:0.5 E4+A4:0.5 D4+G4:0.5 E4+A4:0.5 D4+G4:1
            |
            F2@2+C3@2+A3@2+E4:0.5 F4:0.5 G4:1 C5:1 G4:1
            E2@2+B2@2+G3@2+E4:0.5 F4:0.5 G4:1 B4:1 G4:1
            D2@2+A2@2+F3@2+D4:0.5 E4:0.5 F4:1 A4:1 G4:0.5 F4:0.5
            C2@2+G2@2+E3@2+E4:2~ _:0.5 D4:0.5 E4:0.5 G4:0.5
            C2+G2+C3+E3+G3+C4:3~
        ]]
    })

    add({
        title = "Undertale - His Theme / Memory",
        artist = "Toby Fox",
        class = "Anime & Jogos",
        bpm = 90,
        difficulty = "Fácil / Intermediário",
        description = "Tema emocionante e inesquecível de Undertale",
        sheet = [[
            Bb2@2+F3@2+Bb4:0.5 F5:0.5 Eb5:1 Bb4:0.5 D5:0.5 D5:0.5 Eb5:0.5
            C3@2+G3@2+Bb4:0.5 F5:0.5 Eb5:1 Bb4:0.5 D5:0.5 D5:0.5 Eb5:0.5
            Eb2@2+Bb2@2+Bb4:0.5 F5:0.5 Eb5:1 Bb4:0.5 G5:0.5 F5:0.5 Eb5:0.5
            F2@2+C3@2+D5:1 Bb4:0.5 C5:0.5 D5:1 F5:1
            Bb2+F3+Bb3+D4+Bb4:3~
        ]]
    })

    add({
        title = "Zelda - Song of Storms",
        artist = "Koji Kondo",
        class = "Anime & Jogos",
        bpm = 152,
        difficulty = "Intermediário",
        description = "Valsa misteriosa da chuva em Ré menor",
        sheet = [[
            D2:1 F3+A3+D4:0.5 F4:0.5 D5:1.5
            D2:1 F3+A3+D4:0.5 F4:0.5 D5:1.5
            E2:1 G3+Bb3+E5:1 F5:0.5 E5:0.5
            F2:0.5 F5:0.5 E5:0.5 C5:0.5 A4:1.5
            |
            A2:1 C#4+E4+A4:1 D4:1
            F2:0.5 A3+D4:0.5 F4:0.5 G4:0.5 A4:2
            A2:1 C#4+E4+A4:1 D4:1
            F2:0.5 A3+D4:0.5 F4:0.5 G4:0.5 E4:2
            D2+A2+D3+F3+A3+D4:3~
        ]]
    })
end

-- Bloco 4: Clássicas & Virtuoso (Für Elise, Turkish March, Canon in D, Interstellar)
do
    local function add(song)
        song.id = song.id or (song.class .. "::" .. song.title)
        table.insert(SongLibrary.Songs, song)
    end

    add({
        title = "Für Elise",
        artist = "Ludwig van Beethoven",
        class = "Clássicas & Virtuoso",
        bpm = 128,
        difficulty = "Intermediário",
        description = "Peça clássica completa com arpejos de mão esquerda",
        sheet = [[
            E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
            A2@1.5+A4:0.5 E3:0.5 A3:0.5 C4:0.5 E4:0.5 A4:0.5
            E2@1.5+B4:0.5 E3:0.5 G#3:0.5 E4:0.5 G#4:0.5 B4:0.5
            A2@1.5+C5:0.5 E3:0.5 A3:0.5 E4:0.5 E5:0.5 D#5:0.5
            |
            E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
            A2@1.5+A4:0.5 E3:0.5 A3:0.5 C4:0.5 E4:0.5 A4:0.5
            E2@1.5+B4:0.5 E3:0.5 G#3:0.5 E4:0.5 C5:0.5 B4:0.5
            A2+E3+A3+A4:2~
        ]]
    })

    add({
        title = "Interstellar - Cornfield Chase",
        artist = "Hans Zimmer",
        class = "Clássicas & Virtuoso",
        bpm = 96,
        difficulty = "Avançado",
        description = "Ostinato crescente épico com baixos profundos",
        sheet = [[
            A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5
            B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5
            |
            F2@2+F3@2+A4:0.5 E5:0.5 A4:0.5 E5:0.5 G2@2+G3@2+B4:0.5 E5:0.5 B4:0.5 E5:0.5
            A2@2+A3@2+C5:0.5 E5:0.5 C5:0.5 E5:0.5 E2@2+E3@2+D5:0.5 E5:0.5 C5:0.5 B4:0.5
            |
            F1@2+F2@2+F3@2+A4+A5:0.5 E5:0.5 A4:0.5 E5:0.5 G1@2+G2@2+G3@2+B4+B5:0.5 E5:0.5 B4:0.5 E5:0.5
            A1@2+A2@2+A3@2+C5+C6:0.5 E5:0.5 C5:0.5 E5:0.5 E1@2+E2@2+E3@2+D5+D6:0.5 E5:0.5 B4+B5:1
            A1+A2+A3+E3+A3+C4+E4+A4:4~
        ]]
    })

    add({
        title = "Turkish March (Rondo Alla Turca)",
        artist = "W. A. Mozart",
        class = "Clássicas & Virtuoso",
        bpm = 136,
        difficulty = "Virtuoso",
        description = "Tema rápido e preciso para impressionar no piano",
        sheet = [[
            B4:0.5 A4:0.5 G#4:0.5 A4:0.5 A2@1+C5:1 _:1
            D5:0.5 C5:0.5 B4:0.5 C5:0.5 A2@1+E5:1 _:1
            F5:0.5 E5:0.5 D#5:0.5 E5:0.5 B5:0.5 A5:0.5 G#5:0.5 A5:0.5 B5:0.5 A5:0.5 G#5:0.5 A5:0.5
            A2+E3+A3+C6:1 A2+C5:0.5 B4:0.5 A4:0.5 G4:0.5
            E2+B2+E3+G#3+B3+E4:2~
        ]]
    })

    add({
        title = "Canon in D",
        artist = "Johann Pachelbel",
        class = "Clássicas & Virtuoso",
        bpm = 84,
        difficulty = "Intermediário",
        description = "Progressão clássica elegante com variação em colcheias",
        sheet = [[
            D2@2+A2@2+F#4:2 A1@2+E2@2+E4:2
            B1@2+F#2@2+D4:2 F#1@2+C#2@2+C#4:2
            G1@2+D2@2+B3:2 D1@2+A1@2+A3:2
            G1@2+D2@2+B3:2 A1@2+E2@2+C#4:2
            |
            D2@2+F#4:0.5 A4:0.5 D5:0.5 C#5:0.5 A1@2+B4:0.5 A4:0.5 G4:0.5 A4:0.5
            B1@2+D4:0.5 F#4:0.5 B4:0.5 A4:0.5 F#1@2+G4:0.5 F#4:0.5 E4:0.5 F#4:0.5
            G1@2+D4:0.5 G4:0.5 B4:0.5 A4:0.5 D1@2+G4:0.5 F#4:0.5 E4:0.5 D4:0.5
            G1@2+B4:0.5 D5:0.5 G5:0.5 F#5:0.5 A1@2+E5:0.5 D5:0.5 C#5:0.5 E5:0.5
            D2+A2+D3+F#3+A3+D4+F#4:3~
        ]]
    })
end

-- =========================================================================
-- CLASSE 5: PlaylistMgr
-- Gerencia Listas Personalizadas, Favoritos, Fila (Queue) e Persistência
-- =========================================================================
local PlaylistMgr = {}
PlaylistMgr.__index = PlaylistMgr

local SAVE_FILE = "TempoHub_Data.json"

function PlaylistMgr.new()
    local self = setmetatable({}, PlaylistMgr)
    self.playlists = {
        { name = "Favoritas", songs = {} },
        { name = "Desenhos Chill", songs = { "Desenhos & Animações::Gravity Falls - Main Theme", "Desenhos & Animações::Steven Universe - Love Like You", "Desenhos & Animações::Adventure Time - Come Along With Me" } },
        { name = "Madrugada Melancólica", songs = { "Melancólicas::River Flows in You", "Melancólicas::Nuvole Bianche", "Melancólicas::Up (Altas Aventuras) - Married Life", "Melancólicas::Minecraft - Sweden" } }
    }
    self.customSongs = {}
    self.queue = {}
    self.activePlaylistIndex = nil
    self.activePlaylistCursor = 0
    self:load()
    return self
end

function PlaylistMgr:save()
    if not writefile then return end
    pcall(function()
        local data = {
            playlists = self.playlists,
            customSongs = self.customSongs
        }
        writefile(SAVE_FILE, Services.HttpService:JSONEncode(data))
    end)
end

function PlaylistMgr:load()
    if not (isfile and readfile) then return end
    pcall(function()
        if isfile(SAVE_FILE) then
            local raw = readfile(SAVE_FILE)
            local data = Services.HttpService:JSONDecode(raw)
            if type(data) == "table" then
                if type(data.playlists) == "table" and #data.playlists > 0 then
                    self.playlists = data.playlists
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
    if idx == 1 then return false end -- Mantém "Favoritas"
    table.remove(self.playlists, idx)
    if self.activePlaylistIndex == idx then
        self.activePlaylistIndex = nil
    end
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
        id = "Personalizadas::" .. title .. "_" .. tostring(os.time()),
        title = title,
        artist = (artist ~= "" and artist) or "Custom",
        class = "Personalizadas",
        bpm = tonumber(bpm) or 110,
        difficulty = format == "vp" and "VP Sheet" or "TempoHub",
        description = "Partitura importada pelo usuário",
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

-- =========================================================================
-- CLASSE 6: TempoHubUI
-- Interface gráfica completa com filtros de Classe, Listas, Fila,
-- Player com Piano Visualizador Ao Vivo e Aba Importar.
-- =========================================================================
local TempoHubUI = {}

function TempoHubUI.init()
    local engine = PianoEngine.new()
    local playlists = PlaylistMgr.new()

    -- Paleta Studio Dark Piano
    local THEME = {
        Bg = Color3.fromRGB(16, 17, 24),
        Sidebar = Color3.fromRGB(22, 24, 34),
        Card = Color3.fromRGB(27, 30, 42),
        CardHover = Color3.fromRGB(35, 39, 55),
        Accent = Color3.fromRGB(124, 92, 255),
        AccentSoft = Color3.fromRGB(92, 68, 200),
        Gold = Color3.fromRGB(245, 194, 92),
        Text = Color3.fromRGB(240, 242, 250),
        SubText = Color3.fromRGB(150, 158, 180),
        Border = Color3.fromRGB(45, 49, 68),
        Success = Color3.fromRGB(72, 205, 138),
        Danger = Color3.fromRGB(235, 85, 100),
    }

    local guiParent
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then guiParent = h end
    end
    if not guiParent then
        local ok = pcall(function() local _ = Services.CoreGui.Name end)
        if ok then
            guiParent = Services.CoreGui
        else
            guiParent = Services.Players.LocalPlayer:WaitForChild("PlayerGui")
        end
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TempoHub_Piano"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = guiParent

    local function corner(obj, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r or 8)
        c.Parent = obj
        return c
    end

    local function stroke(obj, col, th)
        local s = Instance.new("UIStroke")
        s.Color = col or THEME.Border
        s.Thickness = th or 1
        s.Parent = obj
        return s
    end

    local function pad(obj, p)
        local u = Instance.new("UIPadding")
        u.PaddingTop = UDim.new(0, p)
        u.PaddingBottom = UDim.new(0, p)
        u.PaddingLeft = UDim.new(0, p)
        u.PaddingRight = UDim.new(0, p)
        u.Parent = obj
        return u
    end

    -- Janela Principal
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 740, 0, 500)
    main.Position = UDim2.new(0.5, -370, 0.5, -250)
    main.BackgroundColor3 = THEME.Bg
    main.BorderSizePixel = 0
    main.Active = true
    main.Parent = screenGui
    corner(main, 12)
    stroke(main, THEME.Border, 1.5)

    -- Barra Superior (Arrastável)
    local topbar = Instance.new("Frame")
    topbar.Size = UDim2.new(1, 0, 0, 44)
    topbar.BackgroundColor3 = THEME.Sidebar
    topbar.BorderSizePixel = 0
    topbar.Parent = main
    corner(topbar, 12)

    local topFix = Instance.new("Frame")
    topFix.Size = UDim2.new(1, 0, 0, 12)
    topFix.Position = UDim2.new(0, 0, 1, -12)
    topFix.BackgroundColor3 = THEME.Sidebar
    topFix.BorderSizePixel = 0
    topFix.Parent = topbar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(0, 320, 1, 0)
    titleLbl.Position = UDim2.new(0, 14, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "🎹 TempoHub  •  Concert Piano"
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 15
    titleLbl.TextColor3 = THEME.Text
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = topbar

    local hintLbl = Instance.new("TextLabel")
    hintLbl.Size = UDim2.new(0, 220, 1, 0)
    hintLbl.Position = UDim2.new(1, -305, 0, 0)
    hintLbl.BackgroundTransparency = 1
    hintLbl.Text = "[RightShift] Ocultar UI"
    hintLbl.Font = Enum.Font.Gotham
    hintLbl.TextSize = 11
    hintLbl.TextColor3 = THEME.SubText
    hintLbl.TextXAlignment = Enum.TextXAlignment.Right
    hintLbl.Parent = topbar

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(1, -68, 0.5, -14)
    minBtn.BackgroundColor3 = THEME.Card
    minBtn.Text = "—"
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 14
    minBtn.TextColor3 = THEME.Text
    minBtn.Parent = topbar
    corner(minBtn, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
    closeBtn.BackgroundColor3 = THEME.Danger
    closeBtn.Text = "×"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Parent = topbar
    corner(closeBtn, 6)

    -- Dragging da janela
    do
        local dragging, dragStart, startPos
        topbar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = inp.Position
                startPos = main.Position
            end
        end)
        Services.UserInputService.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local delta = inp.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
        Services.UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    -- Corpo (Sidebar + Conteúdo + MiniPlayer Inferior)
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -112)
    body.Position = UDim2.new(0, 0, 0, 44)
    body.BackgroundTransparency = 1
    body.Parent = main

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 155, 1, 0)
    sidebar.BackgroundColor3 = THEME.Sidebar
    sidebar.BorderSizePixel = 0
    sidebar.Parent = body
    pad(sidebar, 10)

    local sideLayout = Instance.new("UIListLayout")
    sideLayout.Padding = UDim.new(0, 6)
    sideLayout.Parent = sidebar

    local contentHolder = Instance.new("Frame")
    contentHolder.Size = UDim2.new(1, -155, 1, 0)
    contentHolder.Position = UDim2.new(0, 155, 0, 0)
    contentHolder.BackgroundTransparency = 1
    contentHolder.Parent = body

    -- MiniPlayer Fixo Inferior
    local playerBar = Instance.new("Frame")
    playerBar.Size = UDim2.new(1, 0, 0, 68)
    playerBar.Position = UDim2.new(0, 0, 1, -68)
    playerBar.BackgroundColor3 = THEME.Sidebar
    playerBar.BorderSizePixel = 0
    playerBar.Parent = main
    stroke(playerBar, THEME.Border, 1)

    local nowTitle = Instance.new("TextLabel")
    nowTitle.Size = UDim2.new(0, 260, 0, 20)
    nowTitle.Position = UDim2.new(0, 14, 0, 8)
    nowTitle.BackgroundTransparency = 1
    nowTitle.Text = "Nenhuma música selecionada"
    nowTitle.Font = Enum.Font.GothamBold
    nowTitle.TextSize = 13
    nowTitle.TextColor3 = THEME.Text
    nowTitle.TextXAlignment = Enum.TextXAlignment.Left
    nowTitle.TextTruncate = Enum.TextTruncate.AtEnd
    nowTitle.Parent = playerBar

    local nowSub = Instance.new("TextLabel")
    nowSub.Size = UDim2.new(0, 260, 0, 16)
    nowSub.Position = UDim2.new(0, 14, 0, 28)
    nowSub.BackgroundTransparency = 1
    nowSub.Text = "Escolha uma classe e clique em Tocar"
    nowSub.Font = Enum.Font.Gotham
    nowSub.TextSize = 11
    nowSub.TextColor3 = THEME.SubText
    nowSub.TextXAlignment = Enum.TextXAlignment.Left
    nowSub.Parent = playerBar

    -- Botões de controle do Player
    local function makeCtrlBtn(txt, xOffset, w, bg)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, w or 34, 0, 30)
        b.Position = UDim2.new(0.5, xOffset, 0, 8)
        b.BackgroundColor3 = bg or THEME.Card
        b.Text = txt
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.TextColor3 = THEME.Text
        b.Parent = playerBar
        corner(b, 7)
        return b
    end

    local prevBtn = makeCtrlBtn("⏮", -82, 34)
    local playPauseBtn = makeCtrlBtn("▶", -42, 42, THEME.Accent)
    local stopBtn = makeCtrlBtn("⏹", 6, 34)
    local nextBtn = makeCtrlBtn("⏭", 46, 34)
    local loopBtn = makeCtrlBtn("🔁 Off", 92, 62)

    -- Barra de Progresso Clicável
    local progBg = Instance.new("TextButton")
    progBg.Size = UDim2.new(1, -28, 0, 8)
    progBg.Position = UDim2.new(0, 14, 1, -16)
    progBg.BackgroundColor3 = THEME.Card
    progBg.Text = ""
    progBg.AutoButtonColor = false
    progBg.Parent = playerBar
    corner(progBg, 4)

    local progFill = Instance.new("Frame")
    progFill.Size = UDim2.new(0, 0, 1, 0)
    progFill.BackgroundColor3 = THEME.Accent
    progFill.BorderSizePixel = 0
    progFill.Parent = progBg
    corner(progFill, 4)

    local timeLbl = Instance.new("TextLabel")
    timeLbl.Size = UDim2.new(0, 110, 0, 18)
    timeLbl.Position = UDim2.new(1, -124, 0, 16)
    timeLbl.BackgroundTransparency = 1
    timeLbl.Text = "0:00 / 0:00"
    timeLbl.Font = Enum.Font.GothamMedium
    timeLbl.TextSize = 11
    timeLbl.TextColor3 = THEME.SubText
    timeLbl.TextXAlignment = Enum.TextXAlignment.Right
    timeLbl.Parent = playerBar

    -- Sistema de Abas
    local pages = {}
    local tabButtons = {}
    local currentTab = "Biblioteca"

    local function createPage(name)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 1, 0)
        f.BackgroundTransparency = 1
        f.Visible = false
        f.Parent = contentHolder
        pad(f, 12)
        pages[name] = f
        return f
    end

    local function switchTab(name)
        currentTab = name
        for k, page in pairs(pages) do
            page.Visible = (k == name)
        end
        for k, btn in pairs(tabButtons) do
            btn.BackgroundColor3 = (k == name) and THEME.Accent or THEME.Card
            btn.TextColor3 = (k == name) and Color3.new(1, 1, 1) or THEME.SubText
        end
    end

    local function addTabButton(name, icon)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 36)
        b.BackgroundColor3 = THEME.Card
        b.Text = icon .. "  " .. name
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 12
        b.TextColor3 = THEME.SubText
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.Parent = sidebar
        corner(b, 8)
        pad(b, 10)
        b.MouseButton1Click:Connect(function() switchTab(name) end)
        tabButtons[name] = b
    end

    local pageLibrary = createPage("Biblioteca")
    local pageLists = createPage("Listas")
    local pageMastery = createPage("Maestria")
    local pageImport = createPage("Importar")

    addTabButton("Biblioteca", "🎵")
    addTabButton("Listas", "📂")
    addTabButton("Maestria", "✨")
    addTabButton("Importar", "📝")

    -- =====================================================================
    -- ABA 1: BIBLIOTECA (Filtro por Classe + Busca + Músicas)
    -- =====================================================================
    local selectedClass = "Todas"
    local searchQuery = ""

    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, 0, 0, 32)
    searchBox.BackgroundColor3 = THEME.Card
    searchBox.PlaceholderText = "🔍 Buscar música, artista ou desenho..."
    searchBox.Text = ""
    searchBox.Font = Enum.Font.Gotham
    searchBox.TextSize = 12
    searchBox.TextColor3 = THEME.Text
    searchBox.PlaceholderColor3 = THEME.SubText
    searchBox.ClearTextOnFocus = false
    searchBox.Parent = pageLibrary
    corner(searchBox, 8)
    stroke(searchBox, THEME.Border, 1)
    pad(searchBox, 8)

    local classScroll = Instance.new("ScrollingFrame")
    classScroll.Size = UDim2.new(1, 0, 0, 34)
    classScroll.Position = UDim2.new(0, 0, 0, 40)
    classScroll.BackgroundTransparency = 1
    classScroll.ScrollBarThickness = 2
    classScroll.ScrollingDirection = Enum.ScrollingDirection.X
    classScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
    classScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    classScroll.Parent = pageLibrary

    local classLayout = Instance.new("UIListLayout")
    classLayout.FillDirection = Enum.FillDirection.Horizontal
    classLayout.Padding = UDim.new(0, 6)
    classLayout.Parent = classScroll

    local songScroll = Instance.new("ScrollingFrame")
    songScroll.Size = UDim2.new(1, 0, 1, -82)
    songScroll.Position = UDim2.new(0, 0, 0, 82)
    songScroll.BackgroundTransparency = 1
    songScroll.ScrollBarThickness = 4
    songScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    songScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    songScroll.Parent = pageLibrary

    local songLayout = Instance.new("UIListLayout")
    songLayout.Padding = UDim.new(0, 8)
    songLayout.Parent = songScroll

    local refreshSongs -- forward declare
    local refreshPlaylists -- forward declare

    -- Modal simples para escolher em qual Lista adicionar a música
    local listPicker = Instance.new("Frame")
    listPicker.Size = UDim2.new(0, 260, 0, 280)
    listPicker.Position = UDim2.new(0.5, -130, 0.5, -140)
    listPicker.BackgroundColor3 = THEME.Sidebar
    listPicker.Visible = false
    listPicker.ZIndex = 20
    listPicker.Parent = main
    corner(listPicker, 10)
    stroke(listPicker, THEME.Accent, 1.5)
    pad(listPicker, 10)

    local pickerTitle = Instance.new("TextLabel")
    pickerTitle.Size = UDim2.new(1, -28, 0, 24)
    pickerTitle.BackgroundTransparency = 1
    pickerTitle.Text = "Adicionar à Lista"
    pickerTitle.Font = Enum.Font.GothamBold
    pickerTitle.TextSize = 13
    pickerTitle.TextColor3 = THEME.Text
    pickerTitle.TextXAlignment = Enum.TextXAlignment.Left
    pickerTitle.ZIndex = 21
    pickerTitle.Parent = listPicker

    local pickerClose = Instance.new("TextButton")
    pickerClose.Size = UDim2.new(0, 24, 0, 24)
    pickerClose.Position = UDim2.new(1, -24, 0, 0)
    pickerClose.BackgroundColor3 = THEME.Danger
    pickerClose.Text = "×"
    pickerClose.TextColor3 = Color3.new(1, 1, 1)
    pickerClose.Font = Enum.Font.GothamBold
    pickerClose.TextSize = 14
    pickerClose.ZIndex = 21
    pickerClose.Parent = listPicker
    corner(pickerClose, 6)
    pickerClose.MouseButton1Click:Connect(function() listPicker.Visible = false end)

    local pickerScroll = Instance.new("ScrollingFrame")
    pickerScroll.Size = UDim2.new(1, 0, 1, -32)
    pickerScroll.Position = UDim2.new(0, 0, 0, 32)
    pickerScroll.BackgroundTransparency = 1
    pickerScroll.ScrollBarThickness = 3
    pickerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    pickerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    pickerScroll.ZIndex = 21
    pickerScroll.Parent = listPicker
    local pLay = Instance.new("UIListLayout")
    pLay.Padding = UDim.new(0, 6)
    pLay.Parent = pickerScroll

    local function openPlaylistPicker(song)
        for _, ch in ipairs(pickerScroll:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        pickerTitle.Text = "Listas: " .. song.title
        for idx, pl in ipairs(playlists.playlists) do
            local added = playlists:isSongInPlaylist(idx, song.id)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, 0, 0, 32)
            b.BackgroundColor3 = added and THEME.AccentSoft or THEME.Card
            b.Text = (added and "✓ " or "+ ") .. pl.name .. " (" .. #pl.songs .. ")"
            b.Font = Enum.Font.GothamSemibold
            b.TextSize = 12
            b.TextColor3 = THEME.Text
            b.ZIndex = 22
            b.Parent = pickerScroll
            corner(b, 6)
            b.MouseButton1Click:Connect(function()
                local nowAdded = playlists:toggleSongInPlaylist(idx, song.id)
                b.BackgroundColor3 = nowAdded and THEME.AccentSoft or THEME.Card
                b.Text = (nowAdded and "✓ " or "+ ") .. pl.name .. " (" .. #pl.songs .. ")"
                if refreshPlaylists then refreshPlaylists() end
            end)
        end
        listPicker.Visible = true
    end

    local function playSongDirect(song, fromPlaylist)
        if not fromPlaylist then
            playlists.activePlaylistIndex = nil
        end
        engine:play(song)
        nowTitle.Text = song.title
        nowSub.Text = song.artist .. " • " .. song.class .. " • " .. tostring(song.bpm) .. " BPM"
    end

    local classPills = {}
    for _, cls in ipairs(SongLibrary.Classes) do
        local pill = Instance.new("TextButton")
        pill.Size = UDim2.new(0, 0, 0, 28)
        pill.AutomaticSize = Enum.AutomaticSize.X
        pill.BackgroundColor3 = (cls == selectedClass) and THEME.Accent or THEME.Card
        pill.Text = cls
        pill.Font = Enum.Font.GothamSemibold
        pill.TextSize = 11
        pill.TextColor3 = (cls == selectedClass) and Color3.new(1, 1, 1) or THEME.SubText
        pill.Parent = classScroll
        corner(pill, 14)
        pad(pill, 10)
        classPills[cls] = pill
        pill.MouseButton1Click:Connect(function()
            selectedClass = cls
            for c, p in pairs(classPills) do
                p.BackgroundColor3 = (c == selectedClass) and THEME.Accent or THEME.Card
                p.TextColor3 = (c == selectedClass) and Color3.new(1, 1, 1) or THEME.SubText
            end
            refreshSongs()
        end)
    end

    refreshSongs = function()
        for _, ch in ipairs(songScroll:GetChildren()) do
            if ch:IsA("Frame") then ch:Destroy() end
        end
        local q = searchQuery:lower()
        for _, song in ipairs(SongLibrary.Songs) do
            local matchClass = (selectedClass == "Todas") or (song.class == selectedClass)
            local matchSearch = (q == "")
                or song.title:lower():find(q, 1, true)
                or song.artist:lower():find(q, 1, true)
                or song.class:lower():find(q, 1, true)

            if matchClass and matchSearch then
                local card = Instance.new("Frame")
                card.Size = UDim2.new(1, -6, 0, 62)
                card.BackgroundColor3 = THEME.Card
                card.Parent = songScroll
                corner(card, 8)
                stroke(card, THEME.Border, 1)

                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, -185, 0, 20)
                t.Position = UDim2.new(0, 12, 0, 8)
                t.BackgroundTransparency = 1
                t.Text = song.title
                t.Font = Enum.Font.GothamBold
                t.TextSize = 13
                t.TextColor3 = THEME.Text
                t.TextXAlignment = Enum.TextXAlignment.Left
                t.TextTruncate = Enum.TextTruncate.AtEnd
                t.Parent = card

                local sub = Instance.new("TextLabel")
                sub.Size = UDim2.new(1, -185, 0, 16)
                sub.Position = UDim2.new(0, 12, 0, 27)
                sub.BackgroundTransparency = 1
                sub.Text = song.artist .. " • " .. song.class .. " • " .. (song.difficulty or "Piano")
                sub.Font = Enum.Font.Gotham
                sub.TextSize = 11
                sub.TextColor3 = THEME.SubText
                sub.TextXAlignment = Enum.TextXAlignment.Left
                sub.TextTruncate = Enum.TextTruncate.AtEnd
                sub.Parent = card

                local desc = Instance.new("TextLabel")
                desc.Size = UDim2.new(1, -185, 0, 14)
                desc.Position = UDim2.new(0, 12, 0, 43)
                desc.BackgroundTransparency = 1
                desc.Text = song.description or ""
                desc.Font = Enum.Font.Gotham
                desc.TextSize = 10
                desc.TextColor3 = THEME.Gold
                desc.TextXAlignment = Enum.TextXAlignment.Left
                desc.TextTruncate = Enum.TextTruncate.AtEnd
                desc.Parent = card

                -- Botão Favorito
                local isFav = playlists:isSongInPlaylist(1, song.id)
                local favBtn = Instance.new("TextButton")
                favBtn.Size = UDim2.new(0, 28, 0, 28)
                favBtn.Position = UDim2.new(1, -168, 0.5, -14)
                favBtn.BackgroundColor3 = THEME.Sidebar
                favBtn.Text = isFav and "♥" or "♡"
                favBtn.Font = Enum.Font.GothamBold
                favBtn.TextSize = 14
                favBtn.TextColor3 = isFav and THEME.Danger or THEME.SubText
                favBtn.Parent = card
                corner(favBtn, 6)
                favBtn.MouseButton1Click:Connect(function()
                    local nowFav = playlists:toggleSongInPlaylist(1, song.id)
                    favBtn.Text = nowFav and "♥" or "♡"
                    favBtn.TextColor3 = nowFav and THEME.Danger or THEME.SubText
                    if refreshPlaylists then refreshPlaylists() end
                end)

                -- Botão +Lista
                local listBtn = Instance.new("TextButton")
                listBtn.Size = UDim2.new(0, 46, 0, 28)
                listBtn.Position = UDim2.new(1, -135, 0.5, -14)
                listBtn.BackgroundColor3 = THEME.Sidebar
                listBtn.Text = "+Lista"
                listBtn.Font = Enum.Font.GothamSemibold
                listBtn.TextSize = 11
                listBtn.TextColor3 = THEME.Text
                listBtn.Parent = card
                corner(listBtn, 6)
                listBtn.MouseButton1Click:Connect(function()
                    openPlaylistPicker(song)
                end)

                -- Botão +Fila
                local qBtn = Instance.new("TextButton")
                qBtn.Size = UDim2.new(0, 40, 0, 28)
                qBtn.Position = UDim2.new(1, -84, 0.5, -14)
                qBtn.BackgroundColor3 = THEME.Sidebar
                qBtn.Text = "+Fila"
                qBtn.Font = Enum.Font.GothamSemibold
                qBtn.TextSize = 11
                qBtn.TextColor3 = THEME.Text
                qBtn.Parent = card
                corner(qBtn, 6)
                qBtn.MouseButton1Click:Connect(function()
                    playlists:enqueue(song)
                    qBtn.Text = "✓"
                    qBtn.BackgroundColor3 = THEME.Success
                    task.delay(0.8, function()
                        if qBtn.Parent then
                            qBtn.Text = "+Fila"
                            qBtn.BackgroundColor3 = THEME.Sidebar
                        end
                    end)
                end)

                -- Botão Tocar
                local playB = Instance.new("TextButton")
                playB.Size = UDim2.new(0, 32, 0, 28)
                playB.Position = UDim2.new(1, -39, 0.5, -14)
                playB.BackgroundColor3 = THEME.Accent
                playB.Text = "▶"
                playB.Font = Enum.Font.GothamBold
                playB.TextSize = 12
                playB.TextColor3 = Color3.new(1, 1, 1)
                playB.Parent = card
                corner(playB, 6)
                playB.MouseButton1Click:Connect(function()
                    playSongDirect(song)
                end)
            end
        end
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        searchQuery = searchBox.Text
        refreshSongs()
    end)

    -- =====================================================================
    -- ABA 2: LISTAS (Playlists Personalizadas + Fila)
    -- =====================================================================
    local newListBox = Instance.new("TextBox")
    newListBox.Size = UDim2.new(1, -110, 0, 32)
    newListBox.BackgroundColor3 = THEME.Card
    newListBox.PlaceholderText = "Nome da nova lista (ex: Sad Piano)..."
    newListBox.Text = ""
    newListBox.Font = Enum.Font.Gotham
    newListBox.TextSize = 12
    newListBox.TextColor3 = THEME.Text
    newListBox.PlaceholderColor3 = THEME.SubText
    newListBox.Parent = pageLists
    corner(newListBox, 8)
    stroke(newListBox, THEME.Border, 1)
    pad(newListBox, 8)

    local createListBtn = Instance.new("TextButton")
    createListBtn.Size = UDim2.new(0, 102, 0, 32)
    createListBtn.Position = UDim2.new(1, -102, 0, 0)
    createListBtn.BackgroundColor3 = THEME.Accent
    createListBtn.Text = "+ Criar Lista"
    createListBtn.Font = Enum.Font.GothamBold
    createListBtn.TextSize = 12
    createListBtn.TextColor3 = Color3.new(1, 1, 1)
    createListBtn.Parent = pageLists
    corner(createListBtn, 8)

    local listsScroll = Instance.new("ScrollingFrame")
    listsScroll.Size = UDim2.new(1, 0, 1, -42)
    listsScroll.Position = UDim2.new(0, 0, 0, 42)
    listsScroll.BackgroundTransparency = 1
    listsScroll.ScrollBarThickness = 4
    listsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    listsScroll.Parent = pageLists
    local listsLayout = Instance.new("UIListLayout")
    listsLayout.Padding = UDim.new(0, 8)
    listsLayout.Parent = listsScroll

    refreshPlaylists = function()
        for _, ch in ipairs(listsScroll:GetChildren()) do
            if ch:IsA("Frame") then ch:Destroy() end
        end

        for idx, pl in ipairs(playlists.playlists) do
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 74)
            card.BackgroundColor3 = THEME.Card
            card.Parent = listsScroll
            corner(card, 8)
            stroke(card, THEME.Border, 1)

            local nameL = Instance.new("TextLabel")
            nameL.Size = UDim2.new(1, -160, 0, 22)
            nameL.Position = UDim2.new(0, 12, 0, 8)
            nameL.BackgroundTransparency = 1
            nameL.Text = "📂 " .. pl.name .. "  (" .. #pl.songs .. " músicas)"
            nameL.Font = Enum.Font.GothamBold
            nameL.TextSize = 13
            nameL.TextColor3 = THEME.Text
            nameL.TextXAlignment = Enum.TextXAlignment.Left
            nameL.Parent = card

            local previewNames = {}
            for i = 1, math.min(3, #pl.songs) do
                local s = playlists:findSongById(pl.songs[i])
                if s then table.insert(previewNames, s.title) end
            end

            local subL = Instance.new("TextLabel")
            subL.Size = UDim2.new(1, -160, 0, 32)
            subL.Position = UDim2.new(0, 12, 0, 32)
            subL.BackgroundTransparency = 1
            subL.Text = (#previewNames > 0) and table.concat(previewNames, " • ") or "Lista vazia — adicione músicas na aba Biblioteca"
            subL.Font = Enum.Font.Gotham
            subL.TextSize = 11
            subL.TextColor3 = THEME.SubText
            subL.TextXAlignment = Enum.TextXAlignment.Left
            subL.TextWrapped = true
            subL.Parent = card

            local playAll = Instance.new("TextButton")
            playAll.Size = UDim2.new(0, 96, 0, 30)
            playAll.Position = UDim2.new(1, -108, 0.5, -15)
            playAll.BackgroundColor3 = THEME.Accent
            playAll.Text = "▶ Tocar Lista"
            playAll.Font = Enum.Font.GothamBold
            playAll.TextSize = 11
            playAll.TextColor3 = Color3.new(1, 1, 1)
            playAll.Parent = card
            corner(playAll, 6)
            playAll.MouseButton1Click:Connect(function()
                if #pl.songs == 0 then return end
                playlists.activePlaylistIndex = idx
                playlists.activePlaylistCursor = 1
                local firstSong = playlists:findSongById(pl.songs[1])
                if firstSong then
                    playSongDirect(firstSong, true)
                end
            end)

            if idx > 1 then
                local delBtn = Instance.new("TextButton")
                delBtn.Size = UDim2.new(0, 28, 0, 30)
                delBtn.Position = UDim2.new(1, -142, 0.5, -15)
                delBtn.BackgroundColor3 = THEME.Danger
                delBtn.Text = "🗑"
                delBtn.Font = Enum.Font.GothamBold
                delBtn.TextSize = 12
                delBtn.TextColor3 = Color3.new(1, 1, 1)
                delBtn.Parent = card
                corner(delBtn, 6)
                delBtn.MouseButton1Click:Connect(function()
                    playlists:deletePlaylist(idx)
                    refreshPlaylists()
                end)
            end
        end
    end

    createListBtn.MouseButton1Click:Connect(function()
        if playlists:createPlaylist(newListBox.Text) then
            newListBox.Text = ""
            refreshPlaylists()
        end
    end)

    -- =====================================================================
    -- ABA 3: MAESTRIA (Ajustes de Pianista + Visualizador de Teclado Ao Vivo)
    -- =====================================================================
    local masteryScroll = Instance.new("ScrollingFrame")
    masteryScroll.Size = UDim2.new(1, 0, 1, -96)
    masteryScroll.BackgroundTransparency = 1
    masteryScroll.ScrollBarThickness = 4
    masteryScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    masteryScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    masteryScroll.Parent = pageMastery
    local mLay = Instance.new("UIListLayout")
    mLay.Padding = UDim.new(0, 8)
    mLay.Parent = masteryScroll

    local function makeStepper(title, desc, getVal, stepFn, formatFn)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 52)
        row.BackgroundColor3 = THEME.Card
        row.Parent = masteryScroll
        corner(row, 8)
        stroke(row, THEME.Border, 1)

        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, -170, 0, 20)
        t.Position = UDim2.new(0, 12, 0, 6)
        t.BackgroundTransparency = 1
        t.Text = title
        t.Font = Enum.Font.GothamBold
        t.TextSize = 12
        t.TextColor3 = THEME.Text
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.Parent = row

        local d = Instance.new("TextLabel")
        d.Size = UDim2.new(1, -170, 0, 16)
        d.Position = UDim2.new(0, 12, 0, 28)
        d.BackgroundTransparency = 1
        d.Text = desc
        d.Font = Enum.Font.Gotham
        d.TextSize = 10
        d.TextColor3 = THEME.SubText
        d.TextXAlignment = Enum.TextXAlignment.Left
        d.Parent = row

        local minus = Instance.new("TextButton")
        minus.Size = UDim2.new(0, 28, 0, 28)
        minus.Position = UDim2.new(1, -138, 0.5, -14)
        minus.BackgroundColor3 = THEME.Sidebar
        minus.Text = "-"
        minus.Font = Enum.Font.GothamBold
        minus.TextSize = 15
        minus.TextColor3 = THEME.Text
        minus.Parent = row
        corner(minus, 6)

        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.new(0, 64, 0, 28)
        valLbl.Position = UDim2.new(1, -106, 0.5, -14)
        valLbl.BackgroundTransparency = 1
        valLbl.Text = formatFn(getVal())
        valLbl.Font = Enum.Font.GothamBold
        valLbl.TextSize = 12
        valLbl.TextColor3 = THEME.Gold
        valLbl.Parent = row

        local plus = Instance.new("TextButton")
        plus.Size = UDim2.new(0, 28, 0, 28)
        plus.Position = UDim2.new(1, -38, 0.5, -14)
        plus.BackgroundColor3 = THEME.Sidebar
        plus.Text = "+"
        plus.Font = Enum.Font.GothamBold
        plus.TextSize = 15
        plus.TextColor3 = THEME.Text
        plus.Parent = row
        corner(plus, 6)

        minus.MouseButton1Click:Connect(function()
            stepFn(-1)
            valLbl.Text = formatFn(getVal())
        end)
        plus.MouseButton1Click:Connect(function()
            stepFn(1)
            valLbl.Text = formatFn(getVal())
        end)
    end

    makeStepper(
        "Velocidade (Tempo)",
        "Ajuste o BPM sem perder o ritmo",
        function() return engine.speed end,
        function(dir) engine.speed = math.clamp(math.floor((engine.speed + dir * 0.1) * 10 + 0.5) / 10, 0.3, 2.5) end,
        function(v) return string.format("%.1fx", v) end
    )

    makeStepper(
        "Transposição (Tom)",
        "Sobe ou desce a música em semitons (-12 a +12)",
        function() return engine.transpose end,
        function(dir) engine.transpose = math.clamp(engine.transpose + dir, -12, 12) end,
        function(v) return (v >= 0 and "+" or "") .. tostring(v) end
    )

    makeStepper(
        "Chord Roll (Arpeggiando)",
        "Rola os acordes suavemente como um pianista real (ms)",
        function() return engine.chordRollMs end,
        function(dir) engine.chordRollMs = math.clamp(engine.chordRollMs + dir * 2, 0, 45) end,
        function(v) return tostring(v) .. " ms" end
    )

    makeStepper(
        "Humanização (Rubato)",
        "Micro-variação natural de expressão (0 = metrônomo exato)",
        function() return engine.humanizeMs end,
        function(dir) engine.humanizeMs = math.clamp(engine.humanizeMs + dir * 2, 0, 24) end,
        function(v) return tostring(v) .. " ms" end
    )

    makeStepper(
        "Sustain / Legato",
        "Controla quanto tempo cada tecla fica segurada",
        function() return engine.sustainScale end,
        function(dir) engine.sustainScale = math.clamp(math.floor((engine.sustainScale + dir * 0.1) * 10 + 0.5) / 10, 0.3, 1.3) end,
        function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end
    )

    -- Mini Piano Visualizador Ao Vivo (36 teclas brancas C2-C7)
    local pianoFrame = Instance.new("Frame")
    pianoFrame.Size = UDim2.new(1, 0, 0, 86)
    pianoFrame.Position = UDim2.new(0, 0, 1, -86)
    pianoFrame.BackgroundColor3 = THEME.Sidebar
    pianoFrame.Parent = pageMastery
    corner(pianoFrame, 8)
    stroke(pianoFrame, THEME.Border, 1)
    pad(pianoFrame, 6)

    local keyVisuals = {}
    do
        local whiteKeysHolder = Instance.new("Frame")
        whiteKeysHolder.Size = UDim2.new(1, 0, 1, 0)
        whiteKeysHolder.BackgroundTransparency = 1
        whiteKeysHolder.Parent = pianoFrame

        local whiteIdx = 0
        local whiteWidth = 1 / 36
        for midi = 36, 96 do
            local info = NoteMapper.midiToKeyInfo(midi)
            if info and not info.isBlack then
                local wk = Instance.new("Frame")
                wk.Size = UDim2.new(whiteWidth, -1, 1, 0)
                wk.Position = UDim2.new(whiteIdx * whiteWidth, 0, 0, 0)
                wk.BackgroundColor3 = Color3.fromRGB(235, 238, 245)
                wk.BorderSizePixel = 0
                wk.ZIndex = 1
                wk.Parent = whiteKeysHolder
                corner(wk, 3)
                keyVisuals[midi] = { frame = wk, default = wk.BackgroundColor3 }
                whiteIdx = whiteIdx + 1
            elseif info and info.isBlack then
                local bk = Instance.new("Frame")
                bk.Size = UDim2.new(whiteWidth * 0.65, 0, 0.6, 0)
                bk.Position = UDim2.new((whiteIdx * whiteWidth) - (whiteWidth * 0.325), 0, 0, 0)
                bk.BackgroundColor3 = Color3.fromRGB(24, 26, 36)
                bk.BorderSizePixel = 0
                bk.ZIndex = 2
                bk.Parent = whiteKeysHolder
                corner(bk, 2)
                keyVisuals[midi] = { frame = bk, default = bk.BackgroundColor3 }
            end
        end
    end

    engine.onNoteHit = function(keyInfo)
        local kv = keyVisuals[keyInfo.midi]
        if kv then
            kv.frame.BackgroundColor3 = THEME.Accent
        end
    end

    engine.onNoteRelease = function(keyInfo)
        local kv = keyVisuals[keyInfo.midi]
        if kv then
            kv.frame.BackgroundColor3 = kv.default
        end
    end

    -- =====================================================================
    -- ABA 4: IMPORTAR PARTITURA PERSONALIZADA (VP Sheet ou TempoHub)
    -- =====================================================================
    local impTitle = Instance.new("TextBox")
    impTitle.Size = UDim2.new(0.65, -4, 0, 32)
    impTitle.BackgroundColor3 = THEME.Card
    impTitle.PlaceholderText = "Nome da música..."
    impTitle.Text = ""
    impTitle.Font = Enum.Font.Gotham
    impTitle.TextSize = 12
    impTitle.TextColor3 = THEME.Text
    impTitle.PlaceholderColor3 = THEME.SubText
    impTitle.Parent = pageImport
    corner(impTitle, 8)
    stroke(impTitle, THEME.Border, 1)
    pad(impTitle, 8)

    local impBpm = Instance.new("TextBox")
    impBpm.Size = UDim2.new(0.35, -4, 0, 32)
    impBpm.Position = UDim2.new(0.65, 4, 0, 0)
    impBpm.BackgroundColor3 = THEME.Card
    impBpm.PlaceholderText = "BPM (ex: 110)"
    impBpm.Text = "110"
    impBpm.Font = Enum.Font.Gotham
    impBpm.TextSize = 12
    impBpm.TextColor3 = THEME.Text
    impBpm.PlaceholderColor3 = THEME.SubText
    impBpm.Parent = pageImport
    corner(impBpm, 8)
    stroke(impBpm, THEME.Border, 1)
    pad(impBpm, 8)

    local impSheet = Instance.new("TextBox")
    impSheet.Size = UDim2.new(1, 0, 1, -86)
    impSheet.Position = UDim2.new(0, 0, 0, 40)
    impSheet.BackgroundColor3 = THEME.Card
    impSheet.PlaceholderText = "Cole aqui qualquer sheet do Virtual Piano (ex: [tuo] a s [ypd] - f g) ou notação TempoHub (C4+E4+G4:1 A4:0.5)..."
    impSheet.Text = ""
    impSheet.Font = Enum.Font.Code
    impSheet.TextSize = 12
    impSheet.TextColor3 = THEME.Text
    impSheet.PlaceholderColor3 = THEME.SubText
    impSheet.MultiLine = true
    impSheet.TextWrapped = true
    impSheet.TextXAlignment = Enum.TextXAlignment.Left
    impSheet.TextYAlignment = Enum.TextYAlignment.Top
    impSheet.ClearTextOnFocus = false
    impSheet.Parent = pageImport
    corner(impSheet, 8)
    stroke(impSheet, THEME.Border, 1)
    pad(impSheet, 8)

    local impFormat = "vp"
    local fmtToggle = Instance.new("TextButton")
    fmtToggle.Size = UDim2.new(0, 160, 0, 34)
    fmtToggle.Position = UDim2.new(0, 0, 1, -36)
    fmtToggle.BackgroundColor3 = THEME.Card
    fmtToggle.Text = "Formato: VP Sheet"
    fmtToggle.Font = Enum.Font.GothamSemibold
    fmtToggle.TextSize = 11
    fmtToggle.TextColor3 = THEME.Gold
    fmtToggle.Parent = pageImport
    corner(fmtToggle, 8)
    fmtToggle.MouseButton1Click:Connect(function()
        impFormat = (impFormat == "vp") and "musical" or "vp"
        fmtToggle.Text = (impFormat == "vp") and "Formato: VP Sheet" or "Formato: TempoHub"
    end)

    local impSavePlay = Instance.new("TextButton")
    impSavePlay.Size = UDim2.new(1, -170, 0, 34)
    impSavePlay.Position = UDim2.new(0, 170, 1, -36)
    impSavePlay.BackgroundColor3 = THEME.Accent
    impSavePlay.Text = "💾 Salvar na Biblioteca e Tocar"
    impSavePlay.Font = Enum.Font.GothamBold
    impSavePlay.TextSize = 12
    impSavePlay.TextColor3 = Color3.new(1, 1, 1)
    impSavePlay.Parent = pageImport
    corner(impSavePlay, 8)
    impSavePlay.MouseButton1Click:Connect(function()
        if impSheet.Text:gsub("%s+", "") == "" then return end
        local title = (impTitle.Text ~= "" and impTitle.Text) or ("Importada #" .. tostring(#playlists.customSongs + 1))
        local song = playlists:addCustomSong(title, "Importada", impBpm.Text, impSheet.Text, impFormat)
        refreshSongs()
        playSongDirect(song)
        impTitle.Text = ""
        impSheet.Text = ""
        switchTab("Biblioteca")
    end)

    -- =====================================================================
    -- CONEXÃO DE EVENTOS DO PLAYER
    -- =====================================================================
    local function fmtTime(sec)
        sec = math.max(0, math.floor(sec + 0.5))
        return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
    end

    engine.onProgress = function(elapsed, total)
        local ratio = (total > 0) and math.clamp(elapsed / total, 0, 1) or 0
        progFill.Size = UDim2.new(ratio, 0, 1, 0)
        timeLbl.Text = fmtTime(elapsed) .. " / " .. fmtTime(total)
    end

    engine.onStateChanged = function()
        if engine.isPlaying and not engine.isPaused then
            playPauseBtn.Text = "⏸"
        else
            playPauseBtn.Text = "▶"
        end
    end

    local function playNextTrack()
        local queued = playlists:popQueue()
        if queued then
            playSongDirect(queued, playlists.activePlaylistIndex ~= nil)
            return
        end
        if playlists.activePlaylistIndex then
            local pl = playlists.playlists[playlists.activePlaylistIndex]
            if pl and #pl.songs > 0 then
                playlists.activePlaylistCursor = playlists.activePlaylistCursor + 1
                if playlists.activePlaylistCursor > #pl.songs then
                    if engine.loopMode == "list" then
                        playlists.activePlaylistCursor = 1
                    else
                        playlists.activePlaylistIndex = nil
                        return
                    end
                end
                local nextSong = playlists:findSongById(pl.songs[playlists.activePlaylistCursor])
                if nextSong then
                    playSongDirect(nextSong, true)
                end
            end
        elseif engine.loopMode == "song" and engine.currentSong then
            engine:play(engine.currentSong)
        end
    end

    engine.onSongFinished = function()
        if engine.loopMode == "song" and engine.currentSong then
            engine:play(engine.currentSong)
        else
            playNextTrack()
        end
    end

    playPauseBtn.MouseButton1Click:Connect(function()
        if engine.isPlaying then
            engine:pause()
        elseif engine.currentSong then
            engine:play()
        elseif #SongLibrary.Songs > 0 then
            playSongDirect(SongLibrary.Songs[1])
        end
    end)

    stopBtn.MouseButton1Click:Connect(function() engine:stop() end)
    nextBtn.MouseButton1Click:Connect(function() playNextTrack() end)
    prevBtn.MouseButton1Click:Connect(function() engine:seekPercent(0) end)

    loopBtn.MouseButton1Click:Connect(function()
        if engine.loopMode == "none" then
            engine.loopMode = "song"
            loopBtn.Text = "🔂 Música"
            loopBtn.BackgroundColor3 = THEME.AccentSoft
        elseif engine.loopMode == "song" then
            engine.loopMode = "list"
            loopBtn.Text = "🔁 Lista"
            loopBtn.BackgroundColor3 = THEME.Accent
        else
            engine.loopMode = "none"
            loopBtn.Text = "🔁 Off"
            loopBtn.BackgroundColor3 = THEME.Card
        end
    end)

    progBg.MouseButton1Down:Connect(function(x)
        local absPos = progBg.AbsolutePosition.X
        local absSize = progBg.AbsoluteSize.X
        if absSize > 0 then
            engine:seekPercent((x - absPos) / absSize)
        end
    end)

    -- Minimizar / Ocultar
    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        playerBar.Visible = not minimized
        main.Size = minimized and UDim2.new(0, 340, 0, 44) or UDim2.new(0, 740, 0, 500)
    end)

    local keyConn
    local function cleanup()
        if keyConn then
            keyConn:Disconnect()
            keyConn = nil
        end
        engine:stop()
        if screenGui and screenGui.Parent then
            screenGui:Destroy()
        end
    end

    closeBtn.MouseButton1Click:Connect(cleanup)

    keyConn = Services.UserInputService.InputBegan:Connect(function(inp, gp)
        if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
            main.Visible = not main.Visible
        end
    end)

    local env = (getgenv and getgenv()) or _G
    env.TempoHubCleanup = cleanup

    refreshSongs()
    refreshPlaylists()
    switchTab("Biblioteca")
end

TempoHubUI.init()
