--[[
    TempoHub // Suite Multi-Jogos & Piano de Concerto
    Arquitetura modular em arquivo único:
      - AuthSystem    : Registro (User + Pass + Key) -> Login (User + Pass)
      - GameDetector  : Detecção automática via PlaceId / GameId / Workspace
      - NoteMapper    : Mapeamento completo de 61 teclas (C2 - C7)
      - SheetParser   : Notação TempoHub + Virtual Piano Sheets
      - PianoEngine   : Execução drift-free, chord roll, rubato e sustain real
      - SongLibrary   : Repertório organizado por classes musicais
      - PlaylistMgr   : Listas personalizadas, favoritos, fila e persistência
      - GameModules   : Recursos universais + módulos específicos por jogo
      - FluentUI      : Interface Fluent/Mica animada e responsiva
]]

do
    local env = (getgenv and getgenv()) or _G
    if env.TempoHubCleanup then
        pcall(env.TempoHubCleanup)
    end
end

-- =========================================================================
-- SERVIÇOS
-- =========================================================================
local Services = {}
do
    local function svc(name)
        local ok, inst = pcall(function()
            local s = game:GetService(name)
            if cloneref then
                local cok, cs = pcall(cloneref, s)
                if cok and cs then return cs end
            end
            return s
        end)
        return ok and inst or nil
    end

    Services.Players = svc("Players")
    Services.UserInputService = svc("UserInputService")
    Services.TweenService = svc("TweenService")
    Services.HttpService = svc("HttpService")
    Services.CoreGui = svc("CoreGui")
    Services.RunService = svc("RunService")
    Services.VIM = svc("VirtualInputManager")
    Services.Lighting = svc("Lighting")
    Services.MarketplaceService = svc("MarketplaceService")
    Services.TeleportService = svc("TeleportService")
    Services.VirtualUser = svc("VirtualUser")
    Services.RbxAnalyticsService = svc("RbxAnalyticsService")
end

-- =========================================================================
-- UTILITÁRIOS DE ANIMAÇÃO & HASH
-- =========================================================================
local Util = {}
do
    function Util.tween(obj, duration, props, style, dir)
        if not obj or not Services.TweenService then return nil end
        local info = TweenInfo.new(
            duration or 0.18,
            style or Enum.EasingStyle.Quint,
            dir or Enum.EasingDirection.Out
        )
        local tw = Services.TweenService:Create(obj, info, props)
        tw:Play()
        return tw
    end

    function Util.hash(str)
        local h1, h2 = 5381, 2166136261
        local s = "TH_SALT_94::" .. tostring(str or "")
        for i = 1, #s do
            local b = string.byte(s, i)
            h1 = ((h1 * 33) + b) % 4294967291
            h2 = ((h2 * 16777619) + b + i) % 4294967279
        end
        return string.format("%08x%08x", h1, h2)
    end

    function Util.getHwid()
        local id = "LOCAL_CLIENT"
        if gethwid then
            local ok, res = pcall(gethwid)
            if ok and res and res ~= "" then return tostring(res) end
        end
        if Services.RbxAnalyticsService then
            local ok, res = pcall(function()
                return Services.RbxAnalyticsService:GetClientId()
            end)
            if ok and res and res ~= "" then return tostring(res) end
        end
        return id
    end

    function Util.corner(obj, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r or 6)
        c.Parent = obj
        return c
    end

    function Util.stroke(obj, color, thickness, transparency)
        local s = Instance.new("UIStroke")
        s.Color = color or Color3.fromRGB(52, 52, 60)
        s.Thickness = thickness or 1
        s.Transparency = transparency or 0
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = obj
        return s
    end

    function Util.pad(obj, top, right, bottom, left)
        local p = Instance.new("UIPadding")
        p.PaddingTop = UDim.new(0, top or 0)
        p.PaddingRight = UDim.new(0, right or top or 0)
        p.PaddingBottom = UDim.new(0, bottom or top or 0)
        p.PaddingLeft = UDim.new(0, left or right or top or 0)
        p.Parent = obj
        return p
    end
end

-- =========================================================================
-- CLASSE 1: AuthSystem (KeyAuth API v1.2)
-- Primeiro acesso: Username + Senha + Key -> registra no KeyAuth + salva usuário local
-- Próximos acessos: Apenas Username + Senha (login direto via KeyAuth)
-- =========================================================================
local AuthSystem = {}
AuthSystem.__index = AuthSystem

do
    local KEYAUTH_CFG = {
        name = "Pedromattos9876's Application",
        ownerid = "WcuWDkywtH",
        version = "1.0",
        endpoints = {
            "https://keyauth.win/api/1.2/",
            "https://keyauth.win/api/1.3/"
        }
    }

    local AUTH_FILE = "TempoHub_KeyAuth.json"

    local function buildQuery(params)
        local parts = {}
        for k, v in pairs(params) do
            table.insert(parts, Services.HttpService:UrlEncode(tostring(k)) .. "=" .. Services.HttpService:UrlEncode(tostring(v)))
        end
        return table.concat(parts, "&")
    end

    local function getHttpRequester()
        local env = (getgenv and getgenv()) or _G
        return request
            or http_request
            or (http and http.request)
            or (syn and syn.request)
            or env.request
            or env.http_request
    end

    local function tryDecodeJson(raw)
        if type(raw) ~= "string" or raw == "" then return nil end
        local trimmed = raw:gsub("^%s+", "")
        if trimmed:sub(1, 1) ~= "{" then return nil end
        local ok, decoded = pcall(function()
            return Services.HttpService:JSONDecode(trimmed)
        end)
        if ok and type(decoded) == "table" then
            return decoded
        end
        return nil
    end

    function AuthSystem.new()
        local self = setmetatable({}, AuthSystem)
        self.sessionid = nil
        self.initialized = false
        self.activeEndpoint = nil
        self.lastUser = ""
        self.hasLocalUser = false
        self.currentUser = nil
        self:load()
        return self
    end

    function AuthSystem:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(AUTH_FILE) then
                local decoded = Services.HttpService:JSONDecode(readfile(AUTH_FILE))
                if type(decoded) == "table" then
                    self.lastUser = decoded.lastUser or ""
                    self.hasLocalUser = (decoded.hasLocalUser == true) or (self.lastUser ~= "")
                end
            end
        end)
    end

    function AuthSystem:save()
        if not writefile then return end
        pcall(function()
            writefile(AUTH_FILE, Services.HttpService:JSONEncode({
                lastUser = self.lastUser,
                hasLocalUser = self.hasLocalUser
            }))
        end)
    end

    function AuthSystem:hasRegisteredAccount()
        return self.hasLocalUser
    end

    function AuthSystem:_request(params)
        local bodyStr = buildQuery(params)
        local reqFn = getHttpRequester()
        local lastDetail = "Sem resposta"

        local endpointsToTry = self.activeEndpoint and { self.activeEndpoint } or KEYAUTH_CFG.endpoints

        for _, ep in ipairs(endpointsToTry) do
            -- 1. GET via game:HttpGet (padrão mais compatível em executores Roblox)
            local okGet, getRes = pcall(function()
                return game:HttpGet(ep .. "?" .. bodyStr)
            end)
            if okGet and type(getRes) == "string" and getRes ~= "" then
                local decoded = tryDecodeJson(getRes)
                if decoded then
                    self.activeEndpoint = ep
                    return decoded, nil
                end
                lastDetail = getRes:sub(1, 60)
            end

            -- 2. GET e POST via request/http_request
            if reqFn then
                local okReqGet, resGet = pcall(reqFn, {
                    Url = ep .. "?" .. bodyStr,
                    Method = "GET"
                })
                if okReqGet and type(resGet) == "table" and type(resGet.Body) == "string" and resGet.Body ~= "" then
                    local decoded = tryDecodeJson(resGet.Body)
                    if decoded then
                        self.activeEndpoint = ep
                        return decoded, nil
                    end
                    lastDetail = "HTTP " .. tostring(resGet.StatusCode or "?") .. ": " .. resGet.Body:gsub("<[^>]+>", " "):sub(1, 45)
                end

                local okReqPost, resPost = pcall(reqFn, {
                    Url = ep,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/x-www-form-urlencoded"
                    },
                    Body = bodyStr
                })
                if okReqPost and type(resPost) == "table" and type(resPost.Body) == "string" and resPost.Body ~= "" then
                    local decoded = tryDecodeJson(resPost.Body)
                    if decoded then
                        self.activeEndpoint = ep
                        return decoded, nil
                    end
                    lastDetail = "HTTP " .. tostring(resPost.StatusCode or "?") .. ": " .. resPost.Body:gsub("<[^>]+>", " "):sub(1, 45)
                end
            end
        end

        if lastDetail:find("KeyAuth_Invalid", 1, true) then
            return nil, "App não encontrado no KeyAuth (verifique name/ownerid)."
        end
        return nil, "Resposta inválida do KeyAuth (" .. lastDetail .. ")"
    end

    function AuthSystem:initSession(force)
        if force then
            self.activeEndpoint = nil
        end
        if self.initialized and self.sessionid and not force then
            return true, self.sessionid
        end

        local data, err = self:_request({
            type = "init",
            ver = KEYAUTH_CFG.version,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })
        if not data then
            return false, err
        end
        if not data.success or type(data.sessionid) ~= "string" or data.sessionid == "" then
            return false, tostring(data.message or "Falha ao inicializar KeyAuth.")
        end

        self.sessionid = data.sessionid
        self.initialized = true

        -- Verifica se HWID ou IP está na Blacklist do KeyAuth
        local bl = self:_request({
            type = "checkblacklist",
            hwid = Util.getHwid(),
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })
        if bl and bl.success == true then
            self.sessionid = nil
            self.initialized = false
            return false, "Dispositivo bloqueado (Blacklist)."
        end

        return true, self.sessionid
    end

    function AuthSystem:checkSession()
        if not self.initialized or not self.sessionid then
            return false, "Sessão não iniciada."
        end
        local data, err = self:_request({
            type = "check",
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })
        if not data then
            return false, err
        end
        return (data.success == true), tostring(data.message or "Sessão expirada.")
    end

    function AuthSystem:_buildAccountObj(username, data)
        local info = (type(data.info) == "table") and data.info or {}
        local subs = (type(info.subscriptions) == "table") and info.subscriptions or {}
        local firstSub = subs[1] or {}
        return {
            username = info.username or username,
            subscription = firstSub.subscription or "Standard",
            expiry = firstSub.expiry or "",
            hwid = info.hwid or Util.getHwid()
        }
    end

    function AuthSystem:register(username, password, key)
        local user = (username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = password or ""
        local cleanKey = (key or ""):gsub("^%s+", ""):gsub("%s+$", "")

        if user == "" or pass == "" or cleanKey == "" then
            return false, "Preencha usuário, senha e key."
        end

        local okInit, initErr = self:initSession(false)
        if not okInit then
            return false, initErr
        end

        local data, err = self:_request({
            type = "register",
            username = user,
            pass = pass,
            key = cleanKey,
            hwid = Util.getHwid(),
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })

        -- Re-tenta se a sessão tiver expirado
        if data and not data.success and tostring(data.message):lower():find("session", 1, true) then
            local reOk = self:initSession(true)
            if reOk then
                data, err = self:_request({
                    type = "register",
                    username = user,
                    pass = pass,
                    key = cleanKey,
                    hwid = Util.getHwid(),
                    sessionid = self.sessionid,
                    name = KEYAUTH_CFG.name,
                    ownerid = KEYAUTH_CFG.ownerid
                })
            end
        end

        if not data then
            return false, err
        end
        if data.success ~= true or type(data.info) ~= "table" or type(data.info.username) ~= "string" then
            return false, tostring(data.message or "Não foi possível registrar no KeyAuth.")
        end

        local validSess, sessErr = self:checkSession()
        if not validSess then
            return false, sessErr
        end

        local acc = self:_buildAccountObj(user, data)
        self.lastUser = acc.username
        self.hasLocalUser = true
        self.currentUser = acc
        self:save()
        return true, acc
    end

    function AuthSystem:login(username, password)
        local user = (username or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local pass = password or ""
        if user == "" or pass == "" then
            return false, "Preencha usuário e senha."
        end

        local okInit, initErr = self:initSession(false)
        if not okInit then
            return false, initErr
        end

        local data, err = self:_request({
            type = "login",
            username = user,
            pass = pass,
            hwid = Util.getHwid(),
            sessionid = self.sessionid,
            name = KEYAUTH_CFG.name,
            ownerid = KEYAUTH_CFG.ownerid
        })

        if data and not data.success and tostring(data.message):lower():find("session", 1, true) then
            local reOk = self:initSession(true)
            if reOk then
                data, err = self:_request({
                    type = "login",
                    username = user,
                    pass = pass,
                    hwid = Util.getHwid(),
                    sessionid = self.sessionid,
                    name = KEYAUTH_CFG.name,
                    ownerid = KEYAUTH_CFG.ownerid
                })
            end
        end

        if not data then
            return false, err
        end
        if data.success ~= true or type(data.info) ~= "table" or type(data.info.username) ~= "string" then
            return false, tostring(data.message or "Usuário ou senha inválidos.")
        end

        local validSess, sessErr = self:checkSession()
        if not validSess then
            return false, sessErr
        end

        local acc = self:_buildAccountObj(user, data)
        self.lastUser = acc.username
        self.hasLocalUser = true
        self.currentUser = acc
        self:save()
        return true, acc
    end
end

-- =========================================================================
-- CLASSE 2: GameDetector
-- Identifica automaticamente o jogo atual e ativa o perfil específico
-- =========================================================================
local GameDetector = {}

do
    local GAME_PROFILES = {
        DOORS = {
            id = "DOORS",
            tabName = "Doors",
            badge = "DOORS • Sobrevivência",
            placeIds = { [6516141723] = true, [6839171747] = true },
            gameIds = { [2440500124] = true }
        },
        MM2 = {
            id = "MM2",
            tabName = "Murder Mystery 2",
            badge = "MM2 • Detecção de Papéis",
            placeIds = { [142823291] = true },
            gameIds = { [66654135] = true }
        },
        BLOX_FRUITS = {
            id = "BLOX_FRUITS",
            tabName = "Blox Fruits",
            badge = "Blox Fruits • Exploração",
            placeIds = { [2753915549] = true, [4442272183] = true, [7449423635] = true },
            gameIds = { [994732206] = true }
        },
        BROOKHAVEN = {
            id = "BROOKHAVEN",
            tabName = "Brookhaven",
            badge = "Brookhaven RP • Cidade",
            placeIds = { [4924922222] = true },
            gameIds = { [1685831367] = true }
        },
        PIANO_GAME = {
            id = "PIANO_GAME",
            tabName = "Piano Studio",
            badge = "Jogo de Piano Detectado",
            placeIds = { [5499832445] = true, [1586272220] = true, [4490140733] = true, [5508420829] = true },
            gameIds = {}
        }
    }

    function GameDetector.detect()
        local placeId = game.PlaceId
        local gameId = game.GameId
        local gameName = "Roblox Experience"

        if Services.MarketplaceService and placeId and placeId > 0 then
            local ok, info = pcall(function()
                return Services.MarketplaceService:GetProductInfo(placeId)
            end)
            if ok and info and info.Name then
                gameName = info.Name
            end
        end

        for _, prof in pairs(GAME_PROFILES) do
            if prof.placeIds[placeId] or prof.gameIds[gameId] then
                return {
                    profile = prof.id,
                    tabName = prof.tabName,
                    badge = prof.badge,
                    gameName = gameName,
                    placeId = placeId,
                    gameId = gameId
                }
            end
        end

        -- Heurística por nome ou presença de piano no jogo
        local lowerName = gameName:lower()
        local hasPianoHint = lowerName:find("piano", 1, true)
            or lowerName:find("talent", 1, true)
            or lowerName:find("midi", 1, true)

        if not hasPianoHint and Services.Players and Services.Players.LocalPlayer then
            pcall(function()
                local pg = Services.Players.LocalPlayer:FindFirstChild("PlayerGui")
                if pg then
                    for _, desc in ipairs(pg:GetDescendants()) do
                        if desc.Name:lower():find("piano", 1, true) then
                            hasPianoHint = true
                            break
                        end
                    end
                end
            end)
        end

        if hasPianoHint then
            return {
                profile = "PIANO_GAME",
                tabName = "Piano Studio",
                badge = "Piano Detectado",
                gameName = gameName,
                placeId = placeId,
                gameId = gameId
            }
        end

        return {
            profile = "UNIVERSAL",
            tabName = "Jogo Atual",
            badge = "Modo Universal",
            gameName = gameName,
            placeId = placeId,
            gameId = gameId
        }
    end
end

-- =========================================================================
-- CLASSE 3: NoteMapper (61 teclas C2..C7)
-- =========================================================================
local NoteMapper = {}
do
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
        local acc = 0
        if accidental == "#" then acc = 1
        elseif accidental == "b" then acc = -1 end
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
end

-- =========================================================================
-- CLASSE 4: SheetParser
-- =========================================================================
local SheetParser = {}
do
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

    function SheetParser.parseVPSheet(sheetStr, bpm)
        local events = {}
        local secondsPerBeat = 60 / (bpm or 110)
        local step = secondsPerBeat * 0.5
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
                        local info = NoteMapper.vpCharToKeyInfo(inside:sub(k, k))
                        if info then
                            table.insert(notes, { midi = info.midi, hold = step * 1.15 })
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
                if ch == "-" then currentTime = currentTime + step
                elseif ch == " " then currentTime = currentTime + (step * 0.45)
                else currentTime = currentTime + (step * 0.5) end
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
-- CLASSE 5: PianoEngine
-- =========================================================================
local PianoEngine = {}
PianoEngine.__index = PianoEngine

function PianoEngine.new()
    local self = setmetatable({}, PianoEngine)
    self.isPlaying = false
    self.isPaused = false
    self.speed = 1.0
    self.transpose = 0
    self.chordRollMs = 14
    self.humanizeMs = 6
    self.sustainScale = 0.92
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
    if not Services.VIM then return end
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

    table.sort(resolved, function(a, b) return a.info.midi < b.info.midi end)

    local rollDelay = self.chordRollMs / 1000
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
        local unshifted, shifted = {}, {}
        for _, item in ipairs(resolved) do
            if item.info.shift then table.insert(shifted, item)
            else table.insert(unshifted, item) end
        end
        for _, item in ipairs(unshifted) do
            self:_pressKeyInfo(item.info, item.hold)
        end
        for _, item in ipairs(shifted) do
            self:_pressKeyInfo(item.info, item.hold)
        end
    end
end

function PianoEngine:loadSong(songData)
    self:stop()
    self.currentSong = songData
    if songData.suggestedTranspose and songData.autoTranspose then
        self.transpose = songData.suggestedTranspose
    end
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
                    pcall(self.onProgress, math.min(self.elapsedTime, self.totalDuration), self.totalDuration, self.currentIndex - 1, #self.events)
                end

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
-- CLASSE 6: SongLibrary
-- =========================================================================
local SongLibrary = {}
SongLibrary.Classes = {
    "Desenhos",
    "Melancólicas",
    "Anime & Jogos",
    "Clássicas"
}
SongLibrary.Songs = {}

do
    local function add(song)
        song.id = song.id or (song.class .. "::" .. song.title)
        table.insert(SongLibrary.Songs, song)
    end

    -- DESENHOS
    add({
        title = "Gravity Falls - Main Theme",
        artist = "Brad Breeck",
        class = "Desenhos",
        bpm = 160,
        difficulty = "Avançado",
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
        class = "Desenhos",
        bpm = 92,
        difficulty = "Intermediário",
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
        class = "Desenhos",
        bpm = 132,
        difficulty = "Intermediário",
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
        class = "Desenhos",
        bpm = 114,
        difficulty = "Avançado",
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
        class = "Desenhos",
        bpm = 104,
        difficulty = "Fácil",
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
        class = "Desenhos",
        bpm = 84,
        difficulty = "Fácil",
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
        class = "Desenhos",
        bpm = 96,
        difficulty = "Intermediário",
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

    -- MELANCÓLICAS
    add({
        title = "Married Life (Up)",
        artist = "Michael Giacchino",
        class = "Melancólicas",
        bpm = 138,
        difficulty = "Intermediário",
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
        title = "Somewhere Only We Know",
        artist = "Keane",
        class = "Melancólicas",
        bpm = 86,
        difficulty = "Fácil",
        sheet = [[
            A2@1.5+E3@1.5+A3:0.5 C#4:0.5 E4:0.5 A4:0.5 E4:0.5 C#4:0.5 A3:0.5
            G#2@1.5+E3@1.5+B3:0.5 E4:0.5 G#4:0.5 E4:0.5 B3:0.5 E4:0.5
            F#2@1.5+C#3@1.5+A3:0.5 C#4:0.5 F#4:0.5 C#4:0.5 A3:0.5 C#4:0.5
            D2@2+A2@2+D4:1 E4:0.5 F#4:0.5 E4:1 D4:1
            |
            A2@2+E3@2+C#5:0.5 B4:0.5 A4:1 E2@2+B2@2+B4:0.5 A4:0.5 G#4:1
            F#2@2+C#3@2+A4:0.5 G#4:0.5 F#4:1 D2@2+A2@2+F#4:0.5 E4:0.5 D4:1
            A2+E3+A3+C#4+E4:3~
        ]]
    })

    add({
        title = "Yellow",
        artist = "Coldplay",
        class = "Melancólicas",
        bpm = 87,
        difficulty = "Intermediário",
        sheet = [[
            B2@2+F#3@2+B3@2+D#4:1 F#4:1 B4:1 A#4:1
            F#2@2+C#3@2+F#3@2+A#4:1 F#4:1 C#4:1 F#4:1
            E2@2+B2@2+E3@2+G#4:1 F#4:1 E4:1 D#4:1
            B2@2+F#3@2+B3@2+D#4:2~ _:1 F#4:1
            |
            B2@2+F#3@2+B4:0.5 A#4:0.5 G#4:1 F#4:1 F#2@2+C#3@2+F#4:1.5 D#4:0.5 C#4:1
            E2@2+B2@2+G#4:0.5 F#4:0.5 E4:1 D#4:1 B2+F#3+B3+D#4:3~
        ]]
    })

    add({
        title = "Gymnopédie No. 1",
        artist = "Erik Satie",
        class = "Melancólicas",
        bpm = 72,
        difficulty = "Fácil",
        sheet = [[
            G2:1 B3+D4+F#4:1 _:1
            D2:1 A3+C#4+F#4:1 _:1
            G2:1 B3+D4+F#4:1 F#5:1
            D2:1 A3+C#4+F#4+A5:1 G5:1
            G2:1 B3+D4+F#4+F#5:1 C#5:1
            D2:1 A3+C#4+F#4+B4:1 C#5:1
            G2:1 B3+D4+F#4+D5:1 A4:1
            D2:1 A3+C#4+F#4:2
            F#2:1 A3+C#4+F#4+F#4:3
            B2:1 D4+F#4+B4:2
            E2:1 G3+B3+D4+E4:2
            D2+A2+D3+F#3+A3+D4:3~
        ]]
    })

    add({
        title = "Moonlight Sonata (1º Mov.)",
        artist = "L. van Beethoven",
        class = "Melancólicas",
        bpm = 54,
        difficulty = "Intermediário",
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
        difficulty = "Fácil",
        sheet = [[
            A2@2+A3:0.5 C#4:0.5 E4:0.5 G#4:0.5 E4:0.5 C#4:0.5 A3:1
            D2@2+F#3:0.5 A3:0.5 D4:0.5 E4:0.5 D4:0.5 A3:0.5 F#3:1
            A2@2+A3:0.5 C#4:0.5 E4:0.5 G#4:0.5 A4:0.5 G#4:0.5 E4:1
            D2@2+F#3:0.5 A3:0.5 D4:0.5 F#4:0.5 E4:0.5 D4:0.5 C#4:1
            F#2@2+A3:0.5 C#4:0.5 F#4:0.5 G#4:0.5 A4:1 G#4:0.5 E4:0.5
            D2@2+F#3:0.5 A3:0.5 D4:0.5 E4:0.5 F#4:1 E4:0.5 D4:0.5
            A2+E3+A3+C#4+E4:3~
        ]]
    })

    -- ANIME & JOGOS
    add({
        title = "Hikaru Nara (Your Lie in April)",
        artist = "Goose house",
        class = "Anime & Jogos",
        bpm = 152,
        difficulty = "Avançado",
        sheet = [[
            A2@1.5+E3@1.5+A4:0.5 B4:0.5 C#5:0.5 E5:1 C#5:0.5 B4:0.5 A4:1
            E2@1.5+B2@1.5+G#4:0.5 A4:0.5 B4:0.5 E5:1 B4:0.5 A4:0.5 G#4:1
            F#2@1.5+C#3@1.5+A4:0.5 B4:0.5 C#5:0.5 E5:1 F#5:0.5 E5:0.5 C#5:1
            D2@2+A2@2+D5:1 C#5:0.5 B4:0.5 A4:1 E2@1+B2@1+G#4:1
            A2+E3+A3+C#4+E4+A4:2.5~
        ]]
    })

    add({
        title = "Naruto - Sadness and Sorrow",
        artist = "Toshio Masuda",
        class = "Anime & Jogos",
        bpm = 76,
        difficulty = "Intermediário",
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
        title = "Howl's Moving Castle - Merry-Go-Round",
        artist = "Joe Hisaishi",
        class = "Anime & Jogos",
        bpm = 132,
        difficulty = "Avançado",
        sheet = [[
            D4:0.5 G4:0.5 Bb4:0.5 D5:1 C5:0.5 Bb4:0.5 A4:0.5 G4:0.5 F#4:0.5 A4:1.5
            G2:1 Bb3+D4:1 Bb3+D4:1
            G2:1 Bb3+D4+D4:0.5 G4:0.5 Bb3+D4+Bb4:0.5 D5:0.5
            C2:1 G3+C4+D5:1 G3+C4+C5:0.5 Bb4:0.5
            D2:1 A3+C4+A4:1 A3+C4+Bb4:0.5 G4:0.5
            G2:1 Bb3+D4+F4:1 Bb3+D4+Eb4:0.5 D4:0.5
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
        sheet = [[
            E4+A4:0.5 E4+A4:0.5 E4+A4:0.5 E4+A4:0.5 D4+G4:0.5 E4+A4:0.5 D4+G4:1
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
        difficulty = "Fácil",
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
        sheet = [[
            D2:1 F3+A3+D4:0.5 F4:0.5 D5:1.5
            D2:1 F3+A3+D4:0.5 F4:0.5 D5:1.5
            E2:1 G3+Bb3+E5:1 F5:0.5 E5:0.5
            F2:0.5 F5:0.5 E5:0.5 C5:0.5 A4:1.5
            A2:1 C#4+E4+A4:1 D4:1
            F2:0.5 A3+D4:0.5 F4:0.5 G4:0.5 A4:2
            A2:1 C#4+E4+A4:1 D4:1
            F2:0.5 A3+D4:0.5 F4:0.5 G4:0.5 E4:2
            D2+A2+D3+F3+A3+D4:3~
        ]]
    })

    -- CLÁSSICAS
    add({
        title = "Für Elise",
        artist = "L. van Beethoven",
        class = "Clássicas",
        bpm = 128,
        difficulty = "Intermediário",
        sheet = [[
            E5:0.5 D#5:0.5 E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
            A2@1.5+A4:0.5 E3:0.5 A3:0.5 C4:0.5 E4:0.5 A4:0.5
            E2@1.5+B4:0.5 E3:0.5 G#3:0.5 E4:0.5 G#4:0.5 B4:0.5
            A2@1.5+C5:0.5 E3:0.5 A3:0.5 E4:0.5 E5:0.5 D#5:0.5
            E5:0.5 D#5:0.5 E5:0.5 B4:0.5 D5:0.5 C5:0.5
            A2@1.5+A4:0.5 E3:0.5 A3:0.5 C4:0.5 E4:0.5 A4:0.5
            E2@1.5+B4:0.5 E3:0.5 G#3:0.5 E4:0.5 C5:0.5 B4:0.5
            A2+E3+A3+A4:2~
        ]]
    })

    add({
        title = "Interstellar - Cornfield Chase",
        artist = "Hans Zimmer",
        class = "Clássicas",
        bpm = 96,
        difficulty = "Avançado",
        sheet = [[
            A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5 A4:0.5 E5:0.5
            B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5 B4:0.5 E5:0.5
            F2@2+F3@2+A4:0.5 E5:0.5 A4:0.5 E5:0.5 G2@2+G3@2+B4:0.5 E5:0.5 B4:0.5 E5:0.5
            A2@2+A3@2+C5:0.5 E5:0.5 C5:0.5 E5:0.5 E2@2+E3@2+D5:0.5 E5:0.5 C5:0.5 B4:0.5
            F1@2+F2@2+F3@2+A4+A5:0.5 E5:0.5 A4:0.5 E5:0.5 G1@2+G2@2+G3@2+B4+B5:0.5 E5:0.5 B4:0.5 E5:0.5
            A1@2+A2@2+A3@2+C5+C6:0.5 E5:0.5 C5:0.5 E5:0.5 E1@2+E2@2+E3@2+D5+D6:0.5 E5:0.5 B4+B5:1
            A1+A2+A3+E3+A3+C4+E4+A4:4~
        ]]
    })

    add({
        title = "Turkish March (Rondo Alla Turca)",
        artist = "W. A. Mozart",
        class = "Clássicas",
        bpm = 136,
        difficulty = "Virtuoso",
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
        class = "Clássicas",
        bpm = 84,
        difficulty = "Intermediário",
        sheet = [[
            D2@2+A2@2+F#4:2 A1@2+E2@2+E4:2
            B1@2+F#2@2+D4:2 F#1@2+C#2@2+C#4:2
            G1@2+D2@2+B3:2 D1@2+A1@2+A3:2
            G1@2+D2@2+B3:2 A1@2+E2@2+C#4:2
            D2@2+F#4:0.5 A4:0.5 D5:0.5 C#5:0.5 A1@2+B4:0.5 A4:0.5 G4:0.5 A4:0.5
            B1@2+D4:0.5 F#4:0.5 B4:0.5 A4:0.5 F#1@2+G4:0.5 F#4:0.5 E4:0.5 F#4:0.5
            G1@2+D4:0.5 G4:0.5 B4:0.5 A4:0.5 D1@2+G4:0.5 F#4:0.5 E4:0.5 D4:0.5
            G1@2+B4:0.5 D5:0.5 G5:0.5 F#5:0.5 A1@2+E5:0.5 D5:0.5 C#5:0.5 E5:0.5
            D2+A2+D3+F#3+A3+D4+F#4:3~
        ]]
    })
end

-- =========================================================================
-- CLASSE 7: PlaylistMgr
-- =========================================================================
local PlaylistMgr = {}
PlaylistMgr.__index = PlaylistMgr

do
    local SAVE_FILE = "TempoHub_Data.json"

    function PlaylistMgr.new()
        local self = setmetatable({}, PlaylistMgr)
        self.playlists = {
            { name = "Favoritas", songs = {} },
            { name = "Desenhos Chill", songs = { "Desenhos::Gravity Falls - Main Theme", "Desenhos::Steven Universe - Love Like You", "Desenhos::Adventure Time - Come Along With Me" } },
            { name = "Madrugada Melancólica", songs = { "Melancólicas::River Flows in You", "Melancólicas::Nuvole Bianche", "Melancólicas::Married Life (Up)", "Melancólicas::Minecraft - Sweden" } }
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
            writefile(SAVE_FILE, Services.HttpService:JSONEncode({
                playlists = self.playlists,
                customSongs = self.customSongs
            }))
        end)
    end

    function PlaylistMgr:load()
        if not (isfile and readfile) then return end
        pcall(function()
            if isfile(SAVE_FILE) then
                local data = Services.HttpService:JSONDecode(readfile(SAVE_FILE))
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
end

-- =========================================================================
-- CLASSE 8: GameModules
-- Módulos Universais + Funções Específicas por Jogo Detectado
-- =========================================================================
local GameModules = {}
GameModules.__index = GameModules

function GameModules.new(notifyFn)
    local self = setmetatable({}, GameModules)
    self.notify = notifyFn or function() end
    self.walkSpeed = 16
    self.lockSpeed = false
    self.jumpPower = 50
    self.lockJump = false
    self.infJump = false
    self.noclip = false
    self.fullbright = false
    self.antiAfk = true
    self.playerEsp = false

    self.connections = {}
    self.espObjects = {}
    self.lightingBackup = nil
    self:_initLoops()
    return self
end

function GameModules:_clearEsp(tag)
    for i = #self.espObjects, 1, -1 do
        local item = self.espObjects[i]
        if not tag or item.tag == tag then
            if item.inst and item.inst.Parent then
                item.inst:Destroy()
            end
            table.remove(self.espObjects, i)
        end
    end
end

function GameModules:_addHighlight(target, color, tag)
    if not target or not target.Parent then return end
    for _, ex in ipairs(target:GetChildren()) do
        if ex.Name == ("TH_HL_" .. tag) then
            ex.FillColor = color
            ex.OutlineColor = color
            return
        end
    end
    local hl = Instance.new("Highlight")
    hl.Name = "TH_HL_" .. tag
    hl.FillColor = color
    hl.OutlineColor = color
    hl.FillTransparency = 0.65
    hl.OutlineTransparency = 0.1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = target
    hl.Parent = target
    table.insert(self.espObjects, { inst = hl, tag = tag })
end

function GameModules:_initLoops()
    local lp = Services.Players and Services.Players.LocalPlayer
    if not lp then return end

    table.insert(self.connections, Services.RunService.Stepped:Connect(function()
        local char = lp.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if self.lockSpeed then hum.WalkSpeed = self.walkSpeed end
            if self.lockJump then
                hum.UseJumpPower = true
                hum.JumpPower = self.jumpPower
            end
        end
        if self.noclip then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
    end))

    table.insert(self.connections, Services.UserInputService.JumpRequest:Connect(function()
        if not self.infJump then return end
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end))

    table.insert(self.connections, lp.Idled:Connect(function()
        if self.antiAfk and Services.VirtualUser then
            pcall(function()
                Services.VirtualUser:CaptureController()
                Services.VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end))
end

function GameModules:setFullbright(enabled)
    self.fullbright = enabled
    if not Services.Lighting then return end
    if enabled then
        if not self.lightingBackup then
            self.lightingBackup = {
                Brightness = Services.Lighting.Brightness,
                ClockTime = Services.Lighting.ClockTime,
                FogEnd = Services.Lighting.FogEnd,
                GlobalShadows = Services.Lighting.GlobalShadows
            }
        end
        Services.Lighting.Brightness = 2.2
        Services.Lighting.ClockTime = 14
        Services.Lighting.FogEnd = 100000
        Services.Lighting.GlobalShadows = false
    elseif self.lightingBackup then
        Services.Lighting.Brightness = self.lightingBackup.Brightness
        Services.Lighting.ClockTime = self.lightingBackup.ClockTime
        Services.Lighting.FogEnd = self.lightingBackup.FogEnd
        Services.Lighting.GlobalShadows = self.lightingBackup.GlobalShadows
    end
end

function GameModules:setPlayerEsp(enabled)
    self.playerEsp = enabled
    self:_clearEsp("PLAYER")
    if not enabled or not Services.Players then return end
    local lp = Services.Players.LocalPlayer
    task.spawn(function()
        while self.playerEsp do
            for _, plr in ipairs(Services.Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    self:_addHighlight(plr.Character, Color3.fromRGB(96, 175, 255), "PLAYER")
                end
            end
            task.wait(1.2)
        end
    end)
end

-- Módulos específicos por jogo
function GameModules:setDoorsEntityAlert(enabled)
    self.doorsEntity = enabled
    if not enabled then return end
    local watched = { RushMoving = true, AmbushMoving = true, Eyes = true, SeekMoving = true, Halt = true }
    table.insert(self.connections, workspace.ChildAdded:Connect(function(ch)
        if self.doorsEntity and watched[ch.Name] then
            self.notify("DOORS // Alerta", ch.Name .. " apareceu! Procure um armário.", "warn")
        end
    end))
end

function GameModules:setDoorsObjEsp(enabled)
    self.doorsEsp = enabled
    self:_clearEsp("DOORS")
    if not enabled then return end
    task.spawn(function()
        while self.doorsEsp do
            local rooms = workspace:FindFirstChild("CurrentRooms")
            if rooms then
                for _, d in ipairs(rooms:GetDescendants()) do
                    if d:IsA("Model") and (d.Name == "KeyObtain" or d.Name == "LeverForGate") then
                        self:_addHighlight(d, Color3.fromRGB(245, 194, 92), "DOORS")
                    elseif d:IsA("Model") and d.Name == "Door" then
                        self:_addHighlight(d, Color3.fromRGB(80, 220, 140), "DOORS")
                    end
                end
            end
            task.wait(1.5)
        end
    end)
end

function GameModules:setMm2RoleEsp(enabled)
    self.mm2Esp = enabled
    self:_clearEsp("MM2")
    if not enabled then return end
    local lp = Services.Players.LocalPlayer
    task.spawn(function()
        while self.mm2Esp do
            for _, plr in ipairs(Services.Players:GetPlayers()) do
                if plr ~= lp and plr.Character then
                    local hasKnife = plr.Backpack:FindFirstChild("Knife") or plr.Character:FindFirstChild("Knife")
                    local hasGun = plr.Backpack:FindFirstChild("Gun") or plr.Character:FindFirstChild("Gun")
                    local col = Color3.fromRGB(220, 225, 235)
                    if hasKnife then col = Color3.fromRGB(235, 75, 90)
                    elseif hasGun then col = Color3.fromRGB(80, 165, 255) end
                    self:_addHighlight(plr.Character, col, "MM2")
                end
            end
            local gunDrop = workspace:FindFirstChild("GunDrop", true)
            if gunDrop then
                self:_addHighlight(gunDrop, Color3.fromRGB(245, 200, 75), "MM2")
            end
            task.wait(0.8)
        end
    end)
end

function GameModules:setBloxFruitsEsp(enabled)
    self.bfEsp = enabled
    self:_clearEsp("BF")
    if not enabled then return end
    task.spawn(function()
        while self.bfEsp do
            for _, obj in ipairs(workspace:GetChildren()) do
                if obj.Name:find("Fruit", 1, true) then
                    self:_addHighlight(obj, Color3.fromRGB(185, 105, 255), "BF")
                end
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Model") and (obj.Name == "Chest1" or obj.Name == "Chest2" or obj.Name == "Chest3") then
                    self:_addHighlight(obj, Color3.fromRGB(245, 194, 92), "BF")
                end
            end
            task.wait(2.0)
        end
    end)
end

function GameModules:teleportTo(cframePos)
    local lp = Services.Players and Services.Players.LocalPlayer
    local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = CFrame.new(cframePos)
        self.notify("Teleporte", "Posição atualizada com sucesso.", "ok")
    end
end

function GameModules:rejoin()
    if Services.TeleportService and Services.Players and Services.Players.LocalPlayer then
        pcall(function()
            Services.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Services.Players.LocalPlayer)
        end)
    end
end

function GameModules:destroy()
    self.lockSpeed = false
    self.lockJump = false
    self.infJump = false
    self.noclip = false
    self.playerEsp = false
    self.doorsEntity = false
    self.doorsEsp = false
    self.mm2Esp = false
    self.bfEsp = false
    self:setFullbright(false)
    self:_clearEsp()
    for _, c in ipairs(self.connections) do
        pcall(function() c:Disconnect() end)
    end
    self.connections = {}
end

-- =========================================================================
-- CLASSE 9: FluentUI
-- Design estilo Windows 11 Fluent / Mica com animações suaves, sem cara de IA
-- =========================================================================
local FluentUI = {}

function FluentUI.start()
    local guiParent
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then guiParent = h end
    end
    if not guiParent then
        local ok = pcall(function() local _ = Services.CoreGui.Name end)
        guiParent = ok and Services.CoreGui or Services.Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TempoHub_Fluent"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = guiParent

    local THEME = {
        Bg = Color3.fromRGB(22, 22, 26),
        Sidebar = Color3.fromRGB(18, 18, 22),
        Card = Color3.fromRGB(32, 32, 38),
        CardHover = Color3.fromRGB(41, 41, 49),
        Input = Color3.fromRGB(25, 25, 30),
        Border = Color3.fromRGB(52, 52, 62),
        Text = Color3.fromRGB(242, 244, 248),
        SubText = Color3.fromRGB(152, 156, 168),
        Accent = Color3.fromRGB(96, 175, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
    }

    -- Sistema de Notificações Toast Animadas
    local toastHolder = Instance.new("Frame")
    toastHolder.Size = UDim2.new(0, 290, 0, 260)
    toastHolder.Position = UDim2.new(1, -306, 1, -276)
    toastHolder.BackgroundTransparency = 1
    toastHolder.ZIndex = 60
    toastHolder.Parent = screenGui

    local toastLayout = Instance.new("UIListLayout")
    toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    toastLayout.Padding = UDim.new(0, 8)
    toastLayout.Parent = toastHolder

    local function notify(title, msg, kind)
        local col = THEME.Accent
        if kind == "ok" then col = THEME.Success
        elseif kind == "warn" then col = THEME.Warn
        elseif kind == "err" then col = THEME.Danger end

        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 56)
        card.BackgroundColor3 = THEME.Bg
        card.BackgroundTransparency = 0.06
        card.ClipsDescendants = true
        card.ZIndex = 61
        card.Parent = toastHolder
        Util.corner(card, 7)
        Util.stroke(card, THEME.Border, 1)

        local strip = Instance.new("Frame")
        strip.Size = UDim2.new(0, 3, 1, -14)
        strip.Position = UDim2.new(0, 8, 0, 7)
        strip.BackgroundColor3 = col
        strip.BorderSizePixel = 0
        strip.ZIndex = 62
        strip.Parent = card
        Util.corner(strip, 2)

        local tLbl = Instance.new("TextLabel")
        tLbl.Size = UDim2.new(1, -26, 0, 18)
        tLbl.Position = UDim2.new(0, 20, 0, 8)
        tLbl.BackgroundTransparency = 1
        tLbl.Text = title
        tLbl.Font = Enum.Font.GothamBold
        tLbl.TextSize = 12
        tLbl.TextColor3 = THEME.Text
        tLbl.TextXAlignment = Enum.TextXAlignment.Left
        tLbl.ZIndex = 62
        tLbl.Parent = card

        local mLbl = Instance.new("TextLabel")
        mLbl.Size = UDim2.new(1, -26, 0, 20)
        mLbl.Position = UDim2.new(0, 20, 0, 27)
        mLbl.BackgroundTransparency = 1
        mLbl.Text = msg
        mLbl.Font = Enum.Font.Gotham
        mLbl.TextSize = 11
        mLbl.TextColor3 = THEME.SubText
        mLbl.TextXAlignment = Enum.TextXAlignment.Left
        mLbl.TextTruncate = Enum.TextTruncate.AtEnd
        mLbl.ZIndex = 62
        mLbl.Parent = card

        card.Position = UDim2.new(0, 320, 0, 0)
        Util.tween(card, 0.25, { Position = UDim2.new(0, 0, 0, 0) })
        task.delay(3.4, function()
            if card and card.Parent then
                local tw = Util.tween(card, 0.22, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
                if tw then tw.Completed:Wait() end
                if card and card.Parent then card:Destroy() end
            end
        end)
    end

    -- =====================================================================
    -- JANELA DE AUTENTICAÇÃO (LOGIN + REGISTRO COM KEY)
    -- =====================================================================
    local auth = AuthSystem.new()
    local launchMainHub -- forward declare

    local function showAuthScreen()
        local authCard = Instance.new("Frame")
        authCard.Size = UDim2.new(0, 380, 0, 360)
        authCard.Position = UDim2.new(0.5, -190, 0.5, -180)
        authCard.BackgroundColor3 = THEME.Bg
        authCard.BackgroundTransparency = 0.05
        authCard.Active = true
        authCard.Parent = screenGui
        Util.corner(authCard, 10)
        Util.stroke(authCard, THEME.Border, 1.2)

        -- Drag na janela de Auth
        do
            local dragging, dragStart, startPos
            authCard.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    dragStart = inp.Position
                    startPos = authCard.Position
                end
            end)
            Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    local d = inp.Position - dragStart
                    authCard.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                end
            end)
            Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
        end

        local closeAuth = Instance.new("TextButton")
        closeAuth.Size = UDim2.new(0, 28, 0, 28)
        closeAuth.Position = UDim2.new(1, -36, 0, 10)
        closeAuth.BackgroundTransparency = 1
        closeAuth.Text = "×"
        closeAuth.Font = Enum.Font.GothamMedium
        closeAuth.TextSize = 18
        closeAuth.TextColor3 = THEME.SubText
        closeAuth.Parent = authCard
        closeAuth.MouseButton1Click:Connect(function()
            screenGui:Destroy()
        end)

        local brand = Instance.new("TextLabel")
        brand.Size = UDim2.new(1, -60, 0, 24)
        brand.Position = UDim2.new(0, 24, 0, 18)
        brand.BackgroundTransparency = 1
        brand.Text = "TempoHub"
        brand.Font = Enum.Font.GothamBold
        brand.TextSize = 19
        brand.TextColor3 = THEME.Text
        brand.TextXAlignment = Enum.TextXAlignment.Left
        brand.Parent = authCard

        local subBrand = Instance.new("TextLabel")
        subBrand.Size = UDim2.new(1, -48, 0, 16)
        subBrand.Position = UDim2.new(0, 24, 0, 42)
        subBrand.BackgroundTransparency = 1
        subBrand.Text = "Acesso autenticado  •  Multi-Jogos & Piano"
        subBrand.Font = Enum.Font.Gotham
        subBrand.TextSize = 11
        subBrand.TextColor3 = THEME.SubText
        subBrand.TextXAlignment = Enum.TextXAlignment.Left
        subBrand.Parent = authCard

        -- Segment Control (Entrar / Registrar)
        local segFrame = Instance.new("Frame")
        segFrame.Size = UDim2.new(1, -48, 0, 34)
        segFrame.Position = UDim2.new(0, 24, 0, 72)
        segFrame.BackgroundColor3 = THEME.Sidebar
        segFrame.Parent = authCard
        Util.corner(segFrame, 7)
        Util.stroke(segFrame, THEME.Border, 1)

        local segPill = Instance.new("Frame")
        segPill.Size = UDim2.new(0.5, -4, 1, -6)
        segPill.Position = UDim2.new(0, 3, 0, 3)
        segPill.BackgroundColor3 = THEME.Card
        segPill.ZIndex = 2
        segPill.Parent = segFrame
        Util.corner(segPill, 5)

        local tabLogin = Instance.new("TextButton")
        tabLogin.Size = UDim2.new(0.5, 0, 1, 0)
        tabLogin.BackgroundTransparency = 1
        tabLogin.Text = "Entrar"
        tabLogin.Font = Enum.Font.GothamSemibold
        tabLogin.TextSize = 12
        tabLogin.TextColor3 = THEME.Text
        tabLogin.ZIndex = 3
        tabLogin.Parent = segFrame

        local tabReg = Instance.new("TextButton")
        tabReg.Size = UDim2.new(0.5, 0, 1, 0)
        tabReg.Position = UDim2.new(0.5, 0, 0, 0)
        tabReg.BackgroundTransparency = 1
        tabReg.Text = "Registrar (1º Acesso)"
        tabReg.Font = Enum.Font.GothamSemibold
        tabReg.TextSize = 12
        tabReg.TextColor3 = THEME.SubText
        tabReg.ZIndex = 3
        tabReg.Parent = segFrame

        local function makeInput(placeholder, yPos, isPassword)
            local box = Instance.new("TextBox")
            box.Size = UDim2.new(1, -48, 0, 38)
            box.Position = UDim2.new(0, 24, 0, yPos)
            box.BackgroundColor3 = THEME.Input
            box.PlaceholderText = placeholder
            box.Text = ""
            box.Font = Enum.Font.Gotham
            box.TextSize = 12
            box.TextColor3 = THEME.Text
            box.PlaceholderColor3 = THEME.SubText
            box.ClearTextOnFocus = false
            box.Parent = authCard
            Util.corner(box, 6)
            local st = Util.stroke(box, THEME.Border, 1)
            Util.pad(box, 0, 12, 0, 12)
            box.Focused:Connect(function() Util.tween(st, 0.15, { Color = THEME.Accent }) end)
            box.FocusLost:Connect(function() Util.tween(st, 0.15, { Color = THEME.Border }) end)
            if isPassword then
                -- Suporte nativo em executores/Roblox moderno quando disponível
                pcall(function() box.TextTransparency = 0 end)
            end
            return box
        end

        local userIn = makeInput("Usuário", 122)
        if auth.lastUser ~= "" then userIn.Text = auth.lastUser end
        local passIn = makeInput("Senha", 168, true)
        local keyIn = makeInput("Key de Ativação (KeyAuth)", 214)

        local statusLbl = Instance.new("TextLabel")
        statusLbl.Size = UDim2.new(1, -48, 0, 18)
        statusLbl.Position = UDim2.new(0, 24, 0, 258)
        statusLbl.BackgroundTransparency = 1
        statusLbl.Text = ""
        statusLbl.Font = Enum.Font.GothamMedium
        statusLbl.TextSize = 11
        statusLbl.TextColor3 = THEME.Danger
        statusLbl.TextXAlignment = Enum.TextXAlignment.Left
        statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
        statusLbl.Parent = authCard

        local submitBtn = Instance.new("TextButton")
        submitBtn.Size = UDim2.new(1, -48, 0, 40)
        submitBtn.Position = UDim2.new(0, 24, 1, -58)
        submitBtn.BackgroundColor3 = THEME.Accent
        submitBtn.Text = "Entrar"
        submitBtn.Font = Enum.Font.GothamBold
        submitBtn.TextSize = 13
        submitBtn.TextColor3 = Color3.fromRGB(16, 18, 22)
        submitBtn.Parent = authCard
        Util.corner(submitBtn, 7)

        local mode = auth:hasRegisteredAccount() and "login" or "register"

        local function setAuthMode(newMode)
            mode = newMode
            statusLbl.Text = ""
            if mode == "login" then
                Util.tween(segPill, 0.2, { Position = UDim2.new(0, 3, 0, 3) })
                tabLogin.TextColor3 = THEME.Text
                tabReg.TextColor3 = THEME.SubText
                keyIn.Visible = false
                submitBtn.Text = "Entrar na Conta"
                Util.tween(authCard, 0.22, { Size = UDim2.new(0, 380, 0, 316), Position = UDim2.new(0.5, -190, 0.5, -158) })
                Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 24, 0, 214) })
            else
                Util.tween(segPill, 0.2, { Position = UDim2.new(0.5, 1, 0, 3) })
                tabLogin.TextColor3 = THEME.SubText
                tabReg.TextColor3 = THEME.Text
                keyIn.Visible = true
                submitBtn.Text = "Registrar e Ativar Key"
                Util.tween(authCard, 0.22, { Size = UDim2.new(0, 380, 0, 362), Position = UDim2.new(0.5, -190, 0.5, -181) })
                Util.tween(statusLbl, 0.2, { Position = UDim2.new(0, 24, 0, 258) })
            end
        end

        tabLogin.MouseButton1Click:Connect(function() setAuthMode("login") end)
        tabReg.MouseButton1Click:Connect(function() setAuthMode("register") end)
        setAuthMode(mode)

        -- Animação de entrada da tela de Auth
        authCard.BackgroundTransparency = 1
        Util.tween(authCard, 0.28, { BackgroundTransparency = 0.05 })

        local busy = false
        submitBtn.MouseButton1Click:Connect(function()
            if busy then return end
            busy = true
            statusLbl.TextColor3 = THEME.Accent
            statusLbl.Text = "Conectando ao KeyAuth..."
            submitBtn.Text = "Aguarde..."

            task.spawn(function()
                local ok, res
                if mode == "login" then
                    ok, res = auth:login(userIn.Text, passIn.Text)
                else
                    ok, res = auth:register(userIn.Text, passIn.Text, keyIn.Text)
                end

                if ok then
                    passIn.Text = ""
                    keyIn.Text = ""
                    statusLbl.TextColor3 = THEME.Success
                    statusLbl.Text = "Autenticado no KeyAuth. Carregando..."
                    Util.tween(authCard, 0.25, { BackgroundTransparency = 1, Size = UDim2.new(0, 340, 0, 280) })
                    task.delay(0.24, function()
                        if authCard and authCard.Parent then authCard:Destroy() end
                        launchMainHub(res)
                    end)
                else
                    busy = false
                    submitBtn.Text = (mode == "login") and "Entrar na Conta" or "Registrar e Ativar Key"
                    statusLbl.TextColor3 = THEME.Danger
                    statusLbl.Text = tostring(res)
                    local orig = authCard.Position
                    Util.tween(authCard, 0.05, { Position = orig + UDim2.new(0, -6, 0, 0) })
                    task.delay(0.05, function() Util.tween(authCard, 0.05, { Position = orig + UDim2.new(0, 6, 0, 0) }) end)
                    task.delay(0.10, function() Util.tween(authCard, 0.06, { Position = orig }) end)
                end
            end)
        end)
    end

    -- =====================================================================
    -- JANELA PRINCIPAL FLUENT (MULTI-JOGOS + PIANO STUDIO)
    -- =====================================================================
    launchMainHub = function(account)
        local detected = GameDetector.detect()
        local engine = PianoEngine.new()
        local playlists = PlaylistMgr.new()
        local gameMods = GameModules.new(notify)

        local NORMAL_SIZE = UDim2.new(0, 740, 0, 480)
        local EXPANDED_SIZE = UDim2.new(0, 880, 0, 560)
        local isExpanded = false
        local isMinimized = false

        local main = Instance.new("Frame")
        main.Size = UDim2.new(0, 700, 0, 440)
        main.Position = UDim2.new(0.5, -370, 0.5, -240)
        main.BackgroundColor3 = THEME.Bg
        main.BackgroundTransparency = 1
        main.ClipsDescendants = true
        main.Active = true
        main.Parent = screenGui
        Util.corner(main, 10)
        Util.stroke(main, THEME.Border, 1.2)

        Util.tween(main, 0.28, { Size = NORMAL_SIZE, BackgroundTransparency = 0.05 })

        -- Topbar estilo LunarZ / Windows 11
        local topbar = Instance.new("Frame")
        topbar.Size = UDim2.new(1, 0, 0, 40)
        topbar.BackgroundColor3 = THEME.Sidebar
        topbar.BackgroundTransparency = 0.1
        topbar.BorderSizePixel = 0
        topbar.Parent = main

        local topLine = Instance.new("Frame")
        topLine.Size = UDim2.new(1, 0, 0, 1)
        topLine.Position = UDim2.new(0, 0, 1, -1)
        topLine.BackgroundColor3 = THEME.Border
        topLine.BorderSizePixel = 0
        topLine.Parent = topbar

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -140, 1, 0)
        titleLbl.Position = UDim2.new(0, 16, 0, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.RichText = true
        titleLbl.Text = string.format("TempoHub  <font color='#8E93A2'>•  %s</font>", detected.badge)
        titleLbl.Font = Enum.Font.GothamMedium
        titleLbl.TextSize = 13
        titleLbl.TextColor3 = THEME.Text
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = topbar

        local function makeWinBtn(txt, rightOffset, isClose)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, 36, 0, 32)
            b.Position = UDim2.new(1, rightOffset, 0.5, -16)
            b.BackgroundColor3 = isClose and THEME.Danger or THEME.Card
            b.BackgroundTransparency = 1
            b.Text = txt
            b.Font = Enum.Font.Gotham
            b.TextSize = 14
            b.TextColor3 = THEME.SubText
            b.Parent = topbar
            Util.corner(b, 5)
            b.MouseEnter:Connect(function()
                Util.tween(b, 0.14, { BackgroundTransparency = isClose and 0.15 or 0.4, TextColor3 = THEME.Text })
            end)
            b.MouseLeave:Connect(function()
                Util.tween(b, 0.14, { BackgroundTransparency = 1, TextColor3 = THEME.SubText })
            end)
            return b
        end

        local btnMin = makeWinBtn("—", -114, false)
        local btnMax = makeWinBtn("□", -76, false)
        local btnClose = makeWinBtn("×", -38, true)

        -- Drag da janela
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
                    local d = inp.Position - dragStart
                    main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                end
            end)
            Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
        end

        -- Corpo Principal
        local body = Instance.new("Frame")
        body.Size = UDim2.new(1, 0, 1, -100)
        body.Position = UDim2.new(0, 0, 0, 40)
        body.BackgroundTransparency = 1
        body.Parent = main

        -- Sidebar Esquerda
        local sidebar = Instance.new("ScrollingFrame")
        sidebar.Size = UDim2.new(0, 178, 1, 0)
        sidebar.BackgroundColor3 = THEME.Sidebar
        sidebar.BackgroundTransparency = 0.25
        sidebar.BorderSizePixel = 0
        sidebar.ScrollBarThickness = 2
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
        sidebar.Parent = body
        Util.pad(sidebar, 10, 8, 10, 8)

        local sideDivider = Instance.new("Frame")
        sideDivider.Size = UDim2.new(0, 1, 1, 0)
        sideDivider.Position = UDim2.new(0, 178, 0, 0)
        sideDivider.BackgroundColor3 = THEME.Border
        sideDivider.BorderSizePixel = 0
        sideDivider.Parent = body

        local sideList = Instance.new("Frame")
        sideList.Size = UDim2.new(1, 0, 0, 0)
        sideList.AutomaticSize = Enum.AutomaticSize.Y
        sideList.BackgroundTransparency = 1
        sideList.Parent = sidebar

        local sideLayout = Instance.new("UIListLayout")
        sideLayout.Padding = UDim.new(0, 4)
        sideLayout.Parent = sideList

        -- Barra indicadora azul animada (igual a da print, porém deslizante!)
        local activePill = Instance.new("Frame")
        activePill.Size = UDim2.new(0, 3, 0, 18)
        activePill.Position = UDim2.new(0, 2, 0, 8)
        activePill.BackgroundColor3 = THEME.Accent
        activePill.BorderSizePixel = 0
        activePill.ZIndex = 10
        activePill.Parent = sidebar
        Util.corner(activePill, 2)

        -- Área de Conteúdo à Direita
        local contentArea = Instance.new("Frame")
        contentArea.Size = UDim2.new(1, -179, 1, 0)
        contentArea.Position = UDim2.new(0, 179, 0, 0)
        contentArea.BackgroundTransparency = 1
        contentArea.ClipsDescendants = true
        contentArea.Parent = body

        -- Barra de Reprodução Inferior (Docked Player)
        local dock = Instance.new("Frame")
        dock.Size = UDim2.new(1, 0, 0, 60)
        dock.Position = UDim2.new(0, 0, 1, -60)
        dock.BackgroundColor3 = THEME.Sidebar
        dock.BackgroundTransparency = 0.08
        dock.BorderSizePixel = 0
        dock.Parent = main

        local dockLine = Instance.new("Frame")
        dockLine.Size = UDim2.new(1, 0, 0, 1)
        dockLine.BackgroundColor3 = THEME.Border
        dockLine.BorderSizePixel = 0
        dockLine.Parent = dock

        -- Equalizador animado (4 barrinhas minimalistas)
        local eqFrame = Instance.new("Frame")
        eqFrame.Size = UDim2.new(0, 20, 0, 22)
        eqFrame.Position = UDim2.new(0, 14, 0, 13)
        eqFrame.BackgroundTransparency = 1
        eqFrame.Parent = dock

        local eqBars = {}
        for i = 1, 4 do
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, 3, 0, 6)
            bar.AnchorPoint = Vector2.new(0, 1)
            bar.Position = UDim2.new(0, (i - 1) * 5, 1, 0)
            bar.BackgroundColor3 = THEME.Accent
            bar.BorderSizePixel = 0
            bar.Parent = eqFrame
            Util.corner(bar, 2)
            table.insert(eqBars, bar)
        end

        local nowTitle = Instance.new("TextLabel")
        nowTitle.Size = UDim2.new(0, 240, 0, 18)
        nowTitle.Position = UDim2.new(0, 42, 0, 9)
        nowTitle.BackgroundTransparency = 1
        nowTitle.Text = "Nenhuma música tocando"
        nowTitle.Font = Enum.Font.GothamBold
        nowTitle.TextSize = 12
        nowTitle.TextColor3 = THEME.Text
        nowTitle.TextXAlignment = Enum.TextXAlignment.Left
        nowTitle.TextTruncate = Enum.TextTruncate.AtEnd
        nowTitle.Parent = dock

        local nowSub = Instance.new("TextLabel")
        nowSub.Size = UDim2.new(0, 240, 0, 15)
        nowSub.Position = UDim2.new(0, 42, 0, 26)
        nowSub.BackgroundTransparency = 1
        nowSub.Text = "Selecione uma música para iniciar"
        nowSub.Font = Enum.Font.Gotham
        nowSub.TextSize = 10
        nowSub.TextColor3 = THEME.SubText
        nowSub.TextXAlignment = Enum.TextXAlignment.Left
        nowSub.TextTruncate = Enum.TextTruncate.AtEnd
        nowSub.Parent = dock

        local function makeDockBtn(txt, xOff, w, accent)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, w or 30, 0, 28)
            b.Position = UDim2.new(0.5, xOff, 0, 10)
            b.BackgroundColor3 = accent and THEME.Accent or THEME.Card
            b.Text = txt
            b.Font = Enum.Font.GothamBold
            b.TextSize = 12
            b.TextColor3 = accent and Color3.fromRGB(16, 18, 22) or THEME.Text
            b.Parent = dock
            Util.corner(b, 6)
            b.MouseEnter:Connect(function()
                Util.tween(b, 0.12, { Size = UDim2.new(0, (w or 30) + 2, 0, 30) })
            end)
            b.MouseLeave:Connect(function()
                Util.tween(b, 0.12, { Size = UDim2.new(0, w or 30, 0, 28) })
            end)
            return b
        end

        local dPrev = makeDockBtn("|<", -68, 28, false)
        local dPlay = makeDockBtn("Play", -36, 48, true)
        local dStop = makeDockBtn("Stop", 16, 42, false)
        local dNext = makeDockBtn(">|", 62, 28, false)
        local dLoop = makeDockBtn("Loop: Off", 96, 68, false)

        local timeLbl = Instance.new("TextLabel")
        timeLbl.Size = UDim2.new(0, 96, 0, 16)
        timeLbl.Position = UDim2.new(1, -110, 0, 16)
        timeLbl.BackgroundTransparency = 1
        timeLbl.Text = "0:00 / 0:00"
        timeLbl.Font = Enum.Font.GothamMedium
        timeLbl.TextSize = 11
        timeLbl.TextColor3 = THEME.SubText
        timeLbl.TextXAlignment = Enum.TextXAlignment.Right
        timeLbl.Parent = dock

        local progBg = Instance.new("TextButton")
        progBg.Size = UDim2.new(1, -28, 0, 5)
        progBg.Position = UDim2.new(0, 14, 1, -10)
        progBg.BackgroundColor3 = THEME.Card
        progBg.Text = ""
        progBg.AutoButtonColor = false
        progBg.Parent = dock
        Util.corner(progBg, 3)

        local progFill = Instance.new("Frame")
        progFill.Size = UDim2.new(0, 0, 1, 0)
        progFill.BackgroundColor3 = THEME.Accent
        progFill.BorderSizePixel = 0
        progFill.Parent = progBg
        Util.corner(progFill, 3)

        -- Gerenciador de Páginas & Navegação Animada
        local pages = {}
        local navButtons = {}
        local currentTab = nil

        local function createPage(name, titleText)
            local p = Instance.new("ScrollingFrame")
            p.Size = UDim2.new(1, 0, 1, 0)
            p.BackgroundTransparency = 1
            p.BorderSizePixel = 0
            p.ScrollBarThickness = 3
            p.ScrollBarImageColor3 = THEME.Border
            p.AutomaticCanvasSize = Enum.AutomaticSize.Y
            p.CanvasSize = UDim2.new(0, 0, 0, 0)
            p.Visible = false
            p.Parent = contentArea
            Util.pad(p, 16, 18, 16, 18)

            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 8)
            lay.Parent = p

            local hdr = Instance.new("TextLabel")
            hdr.Size = UDim2.new(1, 0, 0, 32)
            hdr.BackgroundTransparency = 1
            hdr.Text = titleText or name
            hdr.Font = Enum.Font.GothamBold
            hdr.TextSize = 22
            hdr.TextColor3 = THEME.Text
            hdr.TextXAlignment = Enum.TextXAlignment.Left
            hdr.Parent = p

            pages[name] = p
            return p
        end

        local function switchTab(name)
            if currentTab == name then return end
            currentTab = name
            for k, page in pairs(pages) do
                if k == name then
                    page.Visible = true
                    page.Position = UDim2.new(0, 14, 0, 0)
                    Util.tween(page, 0.22, { Position = UDim2.new(0, 0, 0, 0) })
                else
                    page.Visible = false
                end
            end

            for k, btn in pairs(navButtons) do
                local active = (k == name)
                Util.tween(btn.frame, 0.16, {
                    BackgroundTransparency = active and 0.15 or 1
                })
                btn.label.TextColor3 = active and THEME.Text or THEME.SubText
                btn.icon.TextColor3 = active and THEME.Accent or THEME.SubText
                if active then
                    local relY = btn.frame.AbsolutePosition.Y - sideList.AbsolutePosition.Y + 8
                    Util.tween(activePill, 0.22, { Position = UDim2.new(0, 2, 0, math.max(8, relY)) })
                end
            end
        end

        local function addNav(name, iconChar, accentDot)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, 0, 0, 34)
            b.BackgroundColor3 = THEME.Card
            b.BackgroundTransparency = 1
            b.Text = ""
            b.AutoButtonColor = false
            b.Parent = sideList
            Util.corner(b, 6)

            local ic = Instance.new("TextLabel")
            ic.Size = UDim2.new(0, 22, 1, 0)
            ic.Position = UDim2.new(0, 10, 0, 0)
            ic.BackgroundTransparency = 1
            ic.Text = iconChar
            ic.Font = Enum.Font.GothamBold
            ic.TextSize = 13
            ic.TextColor3 = THEME.SubText
            ic.Parent = b

            local lb = Instance.new("TextLabel")
            lb.Size = UDim2.new(1, -42, 1, 0)
            lb.Position = UDim2.new(0, 34, 0, 0)
            lb.BackgroundTransparency = 1
            lb.Text = name
            lb.Font = Enum.Font.GothamMedium
            lb.TextSize = 12
            lb.TextColor3 = THEME.SubText
            lb.TextXAlignment = Enum.TextXAlignment.Left
            lb.TextTruncate = Enum.TextTruncate.AtEnd
            lb.Parent = b

            if accentDot then
                local dot = Instance.new("Frame")
                dot.Size = UDim2.new(0, 6, 0, 6)
                dot.Position = UDim2.new(1, -12, 0.5, -3)
                dot.BackgroundColor3 = THEME.Success
                dot.BorderSizePixel = 0
                dot.Parent = b
                Util.corner(dot, 3)
            end

            b.MouseEnter:Connect(function()
                if currentTab ~= name then
                    Util.tween(b, 0.12, { BackgroundTransparency = 0.55 })
                end
            end)
            b.MouseLeave:Connect(function()
                if currentTab ~= name then
                    Util.tween(b, 0.12, { BackgroundTransparency = 1 })
                end
            end)
            b.MouseButton1Click:Connect(function() switchTab(name) end)

            navButtons[name] = { frame = b, icon = ic, label = lb }
        end

        -- Helpers de Componentes Fluent (Toggle, Slider, Button, Card)
        local function addToggle(parent, title, subtitle, defaultVal, callback)
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, 0, 0, 52)
            row.BackgroundColor3 = THEME.Card
            row.Text = ""
            row.AutoButtonColor = false
            row.Parent = parent
            Util.corner(row, 6)
            Util.stroke(row, THEME.Border, 1)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -72, 0, 18)
            t.Position = UDim2.new(0, 14, 0, 8)
            t.BackgroundTransparency = 1
            t.Text = title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 12
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = row

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -72, 0, 15)
            s.Position = UDim2.new(0, 14, 0, 27)
            s.BackgroundTransparency = 1
            s.Text = subtitle
            s.Font = Enum.Font.Gotham
            s.TextSize = 11
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.Parent = row

            local track = Instance.new("Frame")
            track.Size = UDim2.new(0, 38, 0, 20)
            track.Position = UDim2.new(1, -52, 0.5, -10)
            track.BackgroundColor3 = defaultVal and THEME.Accent or THEME.Input
            track.Parent = row
            Util.corner(track, 10)
            Util.stroke(track, THEME.Border, 1)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 14, 0, 14)
            knob.Position = defaultVal and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
            knob.BackgroundColor3 = defaultVal and Color3.fromRGB(16, 18, 22) or THEME.Text
            knob.BorderSizePixel = 0
            knob.Parent = track
            Util.corner(knob, 7)

            local state = defaultVal and true or false
            row.MouseEnter:Connect(function() Util.tween(row, 0.12, { BackgroundColor3 = THEME.CardHover }) end)
            row.MouseLeave:Connect(function() Util.tween(row, 0.12, { BackgroundColor3 = THEME.Card }) end)

            row.MouseButton1Click:Connect(function()
                state = not state
                Util.tween(track, 0.18, { BackgroundColor3 = state and THEME.Accent or THEME.Input })
                Util.tween(knob, 0.18, {
                    Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                    BackgroundColor3 = state and Color3.fromRGB(16, 18, 22) or THEME.Text
                })
                if callback then callback(state) end
            end)
        end

        local function addSlider(parent, title, minVal, maxVal, defaultVal, step, suffix, callback)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 0, 58)
            box.BackgroundColor3 = THEME.Card
            box.Parent = parent
            Util.corner(box, 6)
            Util.stroke(box, THEME.Border, 1)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -90, 0, 18)
            t.Position = UDim2.new(0, 14, 0, 8)
            t.BackgroundTransparency = 1
            t.Text = title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 12
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = box

            local valLbl = Instance.new("TextLabel")
            valLbl.Size = UDim2.new(0, 72, 0, 18)
            valLbl.Position = UDim2.new(1, -86, 0, 8)
            valLbl.BackgroundTransparency = 1
            valLbl.Text = tostring(defaultVal) .. (suffix or "")
            valLbl.Font = Enum.Font.GothamBold
            valLbl.TextSize = 12
            valLbl.TextColor3 = THEME.Accent
            valLbl.TextXAlignment = Enum.TextXAlignment.Right
            valLbl.Parent = box

            local track = Instance.new("TextButton")
            track.Size = UDim2.new(1, -28, 0, 6)
            track.Position = UDim2.new(0, 14, 0, 38)
            track.BackgroundColor3 = THEME.Input
            track.Text = ""
            track.AutoButtonColor = false
            track.Parent = box
            Util.corner(track, 3)

            local initRatio = (defaultVal - minVal) / (maxVal - minVal)
            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(initRatio, 0, 1, 0)
            fill.BackgroundColor3 = THEME.Accent
            fill.BorderSizePixel = 0
            fill.Parent = track
            Util.corner(fill, 3)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.new(0, 14, 0, 14)
            knob.AnchorPoint = Vector2.new(0.5, 0.5)
            knob.Position = UDim2.new(initRatio, 0, 0.5, 0)
            knob.BackgroundColor3 = THEME.Text
            knob.BorderSizePixel = 0
            knob.Parent = track
            Util.corner(knob, 7)

            local dragging = false
            local function updateAt(xPos)
                local absX = track.AbsolutePosition.X
                local absW = track.AbsoluteSize.X
                if absW <= 0 then return end
                local r = math.clamp((xPos - absX) / absW, 0, 1)
                local raw = minVal + r * (maxVal - minVal)
                local snapped = math.floor((raw / step) + 0.5) * step
                snapped = math.clamp(math.floor(snapped * 100 + 0.5) / 100, minVal, maxVal)
                local finalR = (snapped - minVal) / (maxVal - minVal)
                fill.Size = UDim2.new(finalR, 0, 1, 0)
                knob.Position = UDim2.new(finalR, 0, 0.5, 0)
                valLbl.Text = tostring(snapped) .. (suffix or "")
                if callback then callback(snapped) end
            end

            track.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    updateAt(inp.Position.X)
                end
            end)
            Services.UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    updateAt(inp.Position.X)
                end
            end)
            Services.UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
        end

        local function addActionCard(parent, title, subtitle, actionText, callback)
            local card = Instance.new("TextButton")
            card.Size = UDim2.new(1, 0, 0, 52)
            card.BackgroundColor3 = THEME.Card
            card.Text = ""
            card.AutoButtonColor = false
            card.Parent = parent
            Util.corner(card, 6)
            Util.stroke(card, THEME.Border, 1)

            local t = Instance.new("TextLabel")
            t.Size = UDim2.new(1, -110, 0, 18)
            t.Position = UDim2.new(0, 14, 0, 8)
            t.BackgroundTransparency = 1
            t.Text = title
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = 12
            t.TextColor3 = THEME.Text
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = card

            local s = Instance.new("TextLabel")
            s.Size = UDim2.new(1, -110, 0, 15)
            s.Position = UDim2.new(0, 14, 0, 27)
            s.BackgroundTransparency = 1
            s.Text = subtitle
            s.Font = Enum.Font.Gotham
            s.TextSize = 11
            s.TextColor3 = THEME.SubText
            s.TextXAlignment = Enum.TextXAlignment.Left
            s.Parent = card

            local chev = Instance.new("TextLabel")
            chev.Size = UDim2.new(0, 84, 0, 24)
            chev.Position = UDim2.new(1, -96, 0.5, -12)
            chev.BackgroundTransparency = 1
            chev.Text = actionText or ">"
            chev.Font = Enum.Font.GothamBold
            chev.TextSize = 12
            chev.TextColor3 = THEME.SubText
            chev.TextXAlignment = Enum.TextXAlignment.Right
            chev.Parent = card

            card.MouseEnter:Connect(function()
                Util.tween(card, 0.12, { BackgroundColor3 = THEME.CardHover })
                Util.tween(chev, 0.12, { TextColor3 = THEME.Accent })
            end)
            card.MouseLeave:Connect(function()
                Util.tween(card, 0.12, { BackgroundColor3 = THEME.Card })
                Util.tween(chev, 0.12, { TextColor3 = THEME.SubText })
            end)
            card.MouseButton1Click:Connect(function()
                if callback then callback() end
            end)
        end

        -- =================================================================
        -- CRIAÇÃO DAS ABAS (NAVEGAÇÃO ESTILO LUNARZ + MULTI-JOGOS)
        -- =================================================================
        local pageMain = createPage("Principal", "Principal")
        local pageGame = createPage(detected.tabName, detected.tabName)
        local pageDesenhos = createPage("Desenhos", "Desenhos")
        local pageSad = createPage("Melancólicas", "Melancólicas")
        local pageAnime = createPage("Anime & Jogos", "Anime & Jogos")
        local pageClassic = createPage("Clássicas", "Clássicas")
        local pageLists = createPage("Listas", "Listas")
        local pageCustom = createPage("Custom", "Custom")
        local pageUniversal = createPage("Universal", "Universal")
        local pageSettings = createPage("Configurações", "Configurações")

        addNav("Principal", "▷", false)
        addNav(detected.tabName, "◈", true)
        addNav("Desenhos", "♪", false)
        addNav("Melancólicas", "♪", false)
        addNav("Anime & Jogos", "♪", false)
        addNav("Clássicas", "♪", false)
        addNav("Listas", "≡", false)
        addNav("Custom", "+", false)
        addNav("Universal", "❖", false)
        addNav("Configurações", "⚙", false)

        -- Modal de Seleção de Lista
        local listPicker = Instance.new("Frame")
        listPicker.Size = UDim2.new(0, 260, 0, 260)
        listPicker.Position = UDim2.new(0.5, -130, 0.5, -130)
        listPicker.BackgroundColor3 = THEME.Bg
        listPicker.Visible = false
        listPicker.ZIndex = 40
        listPicker.Parent = main
        Util.corner(listPicker, 8)
        Util.stroke(listPicker, THEME.Accent, 1.2)
        Util.pad(listPicker, 12, 12, 12, 12)

        local pickerHdr = Instance.new("TextLabel")
        pickerHdr.Size = UDim2.new(1, -28, 0, 22)
        pickerHdr.BackgroundTransparency = 1
        pickerHdr.Text = "Adicionar à Lista"
        pickerHdr.Font = Enum.Font.GothamBold
        pickerHdr.TextSize = 13
        pickerHdr.TextColor3 = THEME.Text
        pickerHdr.TextXAlignment = Enum.TextXAlignment.Left
        pickerHdr.ZIndex = 41
        pickerHdr.Parent = listPicker

        local pickerClose = Instance.new("TextButton")
        pickerClose.Size = UDim2.new(0, 24, 0, 24)
        pickerClose.Position = UDim2.new(1, -24, 0, 0)
        pickerClose.BackgroundColor3 = THEME.Card
        pickerClose.Text = "×"
        pickerClose.Font = Enum.Font.GothamBold
        pickerClose.TextSize = 14
        pickerClose.TextColor3 = THEME.Text
        pickerClose.ZIndex = 41
        pickerClose.Parent = listPicker
        Util.corner(pickerClose, 5)
        pickerClose.MouseButton1Click:Connect(function() listPicker.Visible = false end)

        local pickerList = Instance.new("ScrollingFrame")
        pickerList.Size = UDim2.new(1, 0, 1, -32)
        pickerList.Position = UDim2.new(0, 0, 0, 32)
        pickerList.BackgroundTransparency = 1
        pickerList.ScrollBarThickness = 3
        pickerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
        pickerList.CanvasSize = UDim2.new(0, 0, 0, 0)
        pickerList.ZIndex = 41
        pickerList.Parent = listPicker
        local pLay = Instance.new("UIListLayout")
        pLay.Padding = UDim.new(0, 6)
        pLay.Parent = pickerList

        local refreshPlaylistsUI -- forward declare

        local function openPlaylistPicker(song)
            for _, c in ipairs(pickerList:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            pickerHdr.Text = "Lista: " .. song.title
            for idx, pl in ipairs(playlists.playlists) do
                local has = playlists:isSongInPlaylist(idx, song.id)
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 32)
                b.BackgroundColor3 = has and THEME.Accent or THEME.Card
                b.Text = (has and "[✓] " or "[+] ") .. pl.name
                b.Font = Enum.Font.GothamMedium
                b.TextSize = 12
                b.TextColor3 = has and Color3.fromRGB(16, 18, 22) or THEME.Text
                b.ZIndex = 42
                b.Parent = pickerList
                Util.corner(b, 6)
                b.MouseButton1Click:Connect(function()
                    local added = playlists:toggleSongInPlaylist(idx, song.id)
                    b.BackgroundColor3 = added and THEME.Accent or THEME.Card
                    b.TextColor3 = added and Color3.fromRGB(16, 18, 22) or THEME.Text
                    b.Text = (added and "[✓] " or "[+] ") .. pl.name
                    if refreshPlaylistsUI then refreshPlaylistsUI() end
                end)
            end
            listPicker.Visible = true
        end

        local function playSong(song, fromList)
            if not fromList then playlists.activePlaylistIndex = nil end
            engine:play(song)
            nowTitle.Text = song.title
            nowSub.Text = song.artist .. "  •  " .. song.class .. "  •  " .. tostring(song.bpm) .. " BPM"
            notify("Tocando Agora", song.title, "ok")
        end

        -- -----------------------------------------------------------------
        -- ABA PRINCIPAL (Painel + Visualizador de Piano Ao Vivo + Maestria)
        -- -----------------------------------------------------------------
        do
            local infoCard = Instance.new("Frame")
            infoCard.Size = UDim2.new(1, 0, 0, 64)
            infoCard.BackgroundColor3 = THEME.Card
            infoCard.Parent = pageMain
            Util.corner(infoCard, 6)
            Util.stroke(infoCard, THEME.Border, 1)

            local uName = Instance.new("TextLabel")
            uName.Size = UDim2.new(1, -24, 0, 20)
            uName.Position = UDim2.new(0, 14, 0, 10)
            uName.BackgroundTransparency = 1
            uName.Text = "Sessão ativa: " .. account.username .. "   //   Jogo: " .. detected.gameName
            uName.Font = Enum.Font.GothamBold
            uName.TextSize = 12
            uName.TextColor3 = THEME.Text
            uName.TextXAlignment = Enum.TextXAlignment.Left
            uName.TextTruncate = Enum.TextTruncate.AtEnd
            uName.Parent = infoCard

            local uSub = Instance.new("TextLabel")
            uSub.Size = UDim2.new(1, -24, 0, 16)
            uSub.Position = UDim2.new(0, 14, 0, 34)
            uSub.BackgroundTransparency = 1
            uSub.Text = string.format("PlaceId: %d  •  Perfil carregado: %s  •  Atalho: RightShift", detected.placeId, detected.tabName)
            uSub.Font = Enum.Font.Gotham
            uSub.TextSize = 11
            uSub.TextColor3 = THEME.SubText
            uSub.TextXAlignment = Enum.TextXAlignment.Left
            uSub.Parent = infoCard

            -- Piano Visualizador Ao Vivo (61 teclas com fade suave!)
            local pianoBox = Instance.new("Frame")
            pianoBox.Size = UDim2.new(1, 0, 0, 84)
            pianoBox.BackgroundColor3 = THEME.Sidebar
            pianoBox.Parent = pageMain
            Util.corner(pianoBox, 6)
            Util.stroke(pianoBox, THEME.Border, 1)
            Util.pad(pianoBox, 6, 6, 6, 6)

            local keysHolder = Instance.new("Frame")
            keysHolder.Size = UDim2.new(1, 0, 1, 0)
            keysHolder.BackgroundTransparency = 1
            keysHolder.Parent = pianoBox

            local keyVisuals = {}
            local whiteIdx = 0
            local wWidth = 1 / 36
            for midi = 36, 96 do
                local info = NoteMapper.midiToKeyInfo(midi)
                if info and not info.isBlack then
                    local wk = Instance.new("Frame")
                    wk.Size = UDim2.new(wWidth, -1, 1, 0)
                    wk.Position = UDim2.new(whiteIdx * wWidth, 0, 0, 0)
                    wk.BackgroundColor3 = Color3.fromRGB(230, 234, 242)
                    wk.BorderSizePixel = 0
                    wk.ZIndex = 1
                    wk.Parent = keysHolder
                    Util.corner(wk, 2)
                    keyVisuals[midi] = { frame = wk, default = wk.BackgroundColor3 }
                    whiteIdx = whiteIdx + 1
                elseif info and info.isBlack then
                    local bk = Instance.new("Frame")
                    bk.Size = UDim2.new(wWidth * 0.65, 0, 0.58, 0)
                    bk.Position = UDim2.new((whiteIdx * wWidth) - (wWidth * 0.325), 0, 0, 0)
                    bk.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
                    bk.BorderSizePixel = 0
                    bk.ZIndex = 2
                    bk.Parent = keysHolder
                    Util.corner(bk, 2)
                    keyVisuals[midi] = { frame = bk, default = bk.BackgroundColor3 }
                end
            end

            engine.onNoteHit = function(keyInfo)
                local kv = keyVisuals[keyInfo.midi]
                if kv then
                    kv.frame.BackgroundColor3 = THEME.Accent
                end
                -- Pulsa equalizador
                for _, bar in ipairs(eqBars) do
                    local h = math.random(8, 22)
                    Util.tween(bar, 0.08, { Size = UDim2.new(0, 3, 0, h) })
                end
            end
            engine.onNoteRelease = function(keyInfo)
                local kv = keyVisuals[keyInfo.midi]
                if kv then
                    Util.tween(kv.frame, 0.18, { BackgroundColor3 = kv.default })
                end
            end

            addSlider(pageMain, "Velocidade de Execução", 0.4, 2.5, 1.0, 0.1, "x", function(v) engine.speed = v end)
            addSlider(pageMain, "Transposição de Tom", -12, 12, 0, 1, " st", function(v) engine.transpose = v end)
            addSlider(pageMain, "Chord Roll (Arpeggiando)", 0, 40, 14, 2, " ms", function(v) engine.chordRollMs = v end)
            addSlider(pageMain, "Sustain / Legato", 30, 130, 92, 5, "%", function(v) engine.sustainScale = v / 100 end)
            addSlider(pageMain, "Humanização (Rubato)", 0, 24, 6, 2, " ms", function(v) engine.humanizeMs = v end)
        end

        -- -----------------------------------------------------------------
        -- ABA DO JOGO DETECTADO (Dinâmica por PlaceId / GameId)
        -- -----------------------------------------------------------------
        do
            if detected.profile == "DOORS" then
                addToggle(pageGame, "Alerta de Entidades", "Notifica Rush, Ambush, Eyes, Seek e Halt em tempo real", false, function(v)
                    gameMods:setDoorsEntityAlert(v)
                end)
                addToggle(pageGame, "ESP de Chaves, Alavancas e Portas", "Destaca itens essenciais das salas", false, function(v)
                    gameMods:setDoorsObjEsp(v)
                end)
                addToggle(pageGame, "Fullbright & Sem Neblina", "Ilumina corredores escuros automaticamente", false, function(v)
                    gameMods:setFullbright(v)
                end)
            elseif detected.profile == "MM2" then
                addToggle(pageGame, "ESP de Papéis (Murderer / Sheriff)", "Vermelho = Assassino, Azul = Xerife, Arma no chão em Dourado", false, function(v)
                    gameMods:setMm2RoleEsp(v)
                end)
                addToggle(pageGame, "Velocidade Aprimorada (22)", "Aumenta levemente a velocidade de corrida", false, function(v)
                    gameMods.walkSpeed = v and 22 or 16
                    gameMods.lockSpeed = v
                end)
            elseif detected.profile == "BLOX_FRUITS" then
                addToggle(pageGame, "ESP de Frutas & Baús", "Destaca frutas dropadas e baús no mapa", false, function(v)
                    gameMods:setBloxFruitsEsp(v)
                end)
                addToggle(pageGame, "Pulo Infinito", "Facilita locomoção entre ilhas e torres", false, function(v)
                    gameMods.infJump = v
                end)
            elseif detected.profile == "BROOKHAVEN" then
                addActionCard(pageGame, "Teleporte: Banco", "Move instantaneamente para o cofre/banco", "Ir >", function()
                    gameMods:teleportTo(Vector3.new(-3, 25, 224))
                end)
                addActionCard(pageGame, "Teleporte: Hospital", "Move para a entrada do hospital", "Ir >", function()
                    gameMods:teleportTo(Vector3.new(-285, 25, 118))
                end)
                addActionCard(pageGame, "Teleporte: Praça Central", "Volta para o centro de Brookhaven", "Ir >", function()
                    gameMods:teleportTo(Vector3.new(-35, 20, -25))
                end)
            elseif detected.profile == "PIANO_GAME" then
                addActionCard(pageGame, "Preset: Concerto Expressivo", "Roll 16ms, Sustain 95%, Rubato 8ms", "Aplicar >", function()
                    engine.chordRollMs = 16
                    engine.sustainScale = 0.95
                    engine.humanizeMs = 8
                    notify("Piano Studio", "Preset Concerto Expressivo ativado.", "ok")
                end)
                addActionCard(pageGame, "Preset: Precisão Mecânica", "Roll 0ms, Sustain 85%, Rubato 0ms", "Aplicar >", function()
                    engine.chordRollMs = 0
                    engine.sustainScale = 0.85
                    engine.humanizeMs = 0
                    notify("Piano Studio", "Preset Precisão Mecânica ativado.", "ok")
                end)
            else
                addActionCard(pageGame, "Jogo detectado: " .. detected.gameName, "Perfil Universal ativo (Piano + Utilidades)", "Universal >", function()
                    switchTab("Universal")
                end)
            end

            addActionCard(pageGame, "Abrir Repertório de Piano", "Tocar qualquer música dentro de " .. detected.gameName, "Músicas >", function()
                switchTab("Melancólicas")
            end)
        end

        -- -----------------------------------------------------------------
        -- ABAS DE CLASSES MUSICAIS (Estilo exato da imagem!)
        -- -----------------------------------------------------------------
        local function populateMusicPage(page, className)
            local searchBox = Instance.new("TextBox")
            searchBox.Size = UDim2.new(1, 0, 0, 34)
            searchBox.BackgroundColor3 = THEME.Input
            searchBox.PlaceholderText = "Filtrar em " .. className .. "..."
            searchBox.Text = ""
            searchBox.Font = Enum.Font.Gotham
            searchBox.TextSize = 12
            searchBox.TextColor3 = THEME.Text
            searchBox.PlaceholderColor3 = THEME.SubText
            searchBox.ClearTextOnFocus = false
            searchBox.Parent = page
            Util.corner(searchBox, 6)
            Util.stroke(searchBox, THEME.Border, 1)
            Util.pad(searchBox, 0, 12, 0, 12)

            local listContainer = Instance.new("Frame")
            listContainer.Size = UDim2.new(1, 0, 0, 0)
            listContainer.AutomaticSize = Enum.AutomaticSize.Y
            listContainer.BackgroundTransparency = 1
            listContainer.Parent = page
            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 7)
            lay.Parent = listContainer

            local function render(filter)
                for _, c in ipairs(listContainer:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                local q = (filter or ""):lower()
                for _, song in ipairs(SongLibrary.Songs) do
                    if song.class == className and (q == "" or song.title:lower():find(q, 1, true) or song.artist:lower():find(q, 1, true)) then
                        local card = Instance.new("TextButton")
                        card.Size = UDim2.new(1, 0, 0, 56)
                        card.BackgroundColor3 = THEME.Card
                        card.Text = ""
                        card.AutoButtonColor = false
                        card.Parent = listContainer
                        Util.corner(card, 6)
                        local st = Util.stroke(card, THEME.Border, 1)

                        local t = Instance.new("TextLabel")
                        t.Size = UDim2.new(1, -170, 0, 18)
                        t.Position = UDim2.new(0, 14, 0, 10)
                        t.BackgroundTransparency = 1
                        t.Text = song.title
                        t.Font = Enum.Font.GothamSemibold
                        t.TextSize = 13
                        t.TextColor3 = THEME.Text
                        t.TextXAlignment = Enum.TextXAlignment.Left
                        t.TextTruncate = Enum.TextTruncate.AtEnd
                        t.Parent = card

                        local sub = Instance.new("TextLabel")
                        sub.Size = UDim2.new(1, -170, 0, 15)
                        sub.Position = UDim2.new(0, 14, 0, 30)
                        sub.BackgroundTransparency = 1
                        sub.Text = song.artist .. "  •  " .. tostring(song.bpm) .. " BPM  •  " .. (song.difficulty or "Piano")
                        sub.Font = Enum.Font.Gotham
                        sub.TextSize = 11
                        sub.TextColor3 = THEME.SubText
                        sub.TextXAlignment = Enum.TextXAlignment.Left
                        sub.Parent = card

                        local addListB = Instance.new("TextButton")
                        addListB.Size = UDim2.new(0, 48, 0, 26)
                        addListB.Position = UDim2.new(1, -142, 0.5, -13)
                        addListB.BackgroundColor3 = THEME.Sidebar
                        addListB.Text = "+Lista"
                        addListB.Font = Enum.Font.GothamMedium
                        addListB.TextSize = 11
                        addListB.TextColor3 = THEME.SubText
                        addListB.Parent = card
                        Util.corner(addListB, 5)
                        addListB.MouseButton1Click:Connect(function() openPlaylistPicker(song) end)

                        local queueB = Instance.new("TextButton")
                        queueB.Size = UDim2.new(0, 44, 0, 26)
                        queueB.Position = UDim2.new(1, -88, 0.5, -13)
                        queueB.BackgroundColor3 = THEME.Sidebar
                        queueB.Text = "+Fila"
                        queueB.Font = Enum.Font.GothamMedium
                        queueB.TextSize = 11
                        queueB.TextColor3 = THEME.SubText
                        queueB.Parent = card
                        Util.corner(queueB, 5)
                        queueB.MouseButton1Click:Connect(function()
                            playlists:enqueue(song)
                            notify("Fila", song.title .. " adicionada à fila.", "ok")
                        end)

                        local chev = Instance.new("TextLabel")
                        chev.Size = UDim2.new(0, 22, 0, 22)
                        chev.Position = UDim2.new(1, -34, 0.5, -11)
                        chev.BackgroundTransparency = 1
                        chev.Text = ">"
                        chev.Font = Enum.Font.GothamBold
                        chev.TextSize = 14
                        chev.TextColor3 = THEME.SubText
                        chev.Parent = card

                        card.MouseEnter:Connect(function()
                            Util.tween(card, 0.14, { BackgroundColor3 = THEME.CardHover })
                            Util.tween(st, 0.14, { Color = THEME.Accent })
                            Util.tween(chev, 0.14, { TextColor3 = THEME.Accent, Position = UDim2.new(1, -30, 0.5, -11) })
                        end)
                        card.MouseLeave:Connect(function()
                            Util.tween(card, 0.14, { BackgroundColor3 = THEME.Card })
                            Util.tween(st, 0.14, { Color = THEME.Border })
                            Util.tween(chev, 0.14, { TextColor3 = THEME.SubText, Position = UDim2.new(1, -34, 0.5, -11) })
                        end)
                        card.MouseButton1Click:Connect(function() playSong(song) end)
                    end
                end
            end

            searchBox:GetPropertyChangedSignal("Text"):Connect(function() render(searchBox.Text) end)
            render("")
            return render
        end

        populateMusicPage(pageDesenhos, "Desenhos")
        populateMusicPage(pageSad, "Melancólicas")
        populateMusicPage(pageAnime, "Anime & Jogos")
        populateMusicPage(pageClassic, "Clássicas")

        -- -----------------------------------------------------------------
        -- ABA LISTAS (Playlists)
        -- -----------------------------------------------------------------
        do
            local createBar = Instance.new("Frame")
            createBar.Size = UDim2.new(1, 0, 0, 36)
            createBar.BackgroundTransparency = 1
            createBar.Parent = pageLists

            local newIn = Instance.new("TextBox")
            newIn.Size = UDim2.new(1, -116, 1, 0)
            newIn.BackgroundColor3 = THEME.Input
            newIn.PlaceholderText = "Nome da nova lista..."
            newIn.Text = ""
            newIn.Font = Enum.Font.Gotham
            newIn.TextSize = 12
            newIn.TextColor3 = THEME.Text
            newIn.PlaceholderColor3 = THEME.SubText
            newIn.Parent = createBar
            Util.corner(newIn, 6)
            Util.stroke(newIn, THEME.Border, 1)
            Util.pad(newIn, 0, 12, 0, 12)

            local addPlBtn = Instance.new("TextButton")
            addPlBtn.Size = UDim2.new(0, 108, 1, 0)
            addPlBtn.Position = UDim2.new(1, -108, 0, 0)
            addPlBtn.BackgroundColor3 = THEME.Accent
            addPlBtn.Text = "Criar Lista"
            addPlBtn.Font = Enum.Font.GothamBold
            addPlBtn.TextSize = 12
            addPlBtn.TextColor3 = Color3.fromRGB(16, 18, 22)
            addPlBtn.Parent = createBar
            Util.corner(addPlBtn, 6)

            local plWrap = Instance.new("Frame")
            plWrap.Size = UDim2.new(1, 0, 0, 0)
            plWrap.AutomaticSize = Enum.AutomaticSize.Y
            plWrap.BackgroundTransparency = 1
            plWrap.Parent = pageLists
            local plLay = Instance.new("UIListLayout")
            plLay.Padding = UDim.new(0, 8)
            plLay.Parent = plWrap

            refreshPlaylistsUI = function()
                for _, c in ipairs(plWrap:GetChildren()) do
                    if c:IsA("Frame") then c:Destroy() end
                end
                for idx, pl in ipairs(playlists.playlists) do
                    local card = Instance.new("Frame")
                    card.Size = UDim2.new(1, 0, 0, 64)
                    card.BackgroundColor3 = THEME.Card
                    card.Parent = plWrap
                    Util.corner(card, 6)
                    Util.stroke(card, THEME.Border, 1)

                    local title = Instance.new("TextLabel")
                    title.Size = UDim2.new(1, -155, 0, 18)
                    title.Position = UDim2.new(0, 14, 0, 10)
                    title.BackgroundTransparency = 1
                    title.Text = pl.name .. "  (" .. #pl.songs .. " músicas)"
                    title.Font = Enum.Font.GothamSemibold
                    title.TextSize = 13
                    title.TextColor3 = THEME.Text
                    title.TextXAlignment = Enum.TextXAlignment.Left
                    title.Parent = card

                    local names = {}
                    for i = 1, math.min(3, #pl.songs) do
                        local s = playlists:findSongById(pl.songs[i])
                        if s then table.insert(names, s.title) end
                    end

                    local sub = Instance.new("TextLabel")
                    sub.Size = UDim2.new(1, -155, 0, 18)
                    sub.Position = UDim2.new(0, 14, 0, 32)
                    sub.BackgroundTransparency = 1
                    sub.Text = (#names > 0) and table.concat(names, "  •  ") or "Lista vazia"
                    sub.Font = Enum.Font.Gotham
                    sub.TextSize = 11
                    sub.TextColor3 = THEME.SubText
                    sub.TextXAlignment = Enum.TextXAlignment.Left
                    sub.TextTruncate = Enum.TextTruncate.AtEnd
                    sub.Parent = card

                    local playB = Instance.new("TextButton")
                    playB.Size = UDim2.new(0, 86, 0, 30)
                    playB.Position = UDim2.new(1, -98, 0.5, -15)
                    playB.BackgroundColor3 = THEME.Accent
                    playB.Text = "Tocar"
                    playB.Font = Enum.Font.GothamBold
                    playB.TextSize = 12
                    playB.TextColor3 = Color3.fromRGB(16, 18, 22)
                    playB.Parent = card
                    Util.corner(playB, 6)
                    playB.MouseButton1Click:Connect(function()
                        if #pl.songs == 0 then return end
                        playlists.activePlaylistIndex = idx
                        playlists.activePlaylistCursor = 1
                        local s = playlists:findSongById(pl.songs[1])
                        if s then playSong(s, true) end
                    end)

                    if idx > 1 then
                        local delB = Instance.new("TextButton")
                        delB.Size = UDim2.new(0, 32, 0, 30)
                        delB.Position = UDim2.new(1, -136, 0.5, -15)
                        delB.BackgroundColor3 = THEME.Input
                        delB.Text = "×"
                        delB.Font = Enum.Font.GothamBold
                        delB.TextSize = 14
                        delB.TextColor3 = THEME.Danger
                        delB.Parent = card
                        Util.corner(delB, 6)
                        delB.MouseButton1Click:Connect(function()
                            playlists:deletePlaylist(idx)
                            refreshPlaylistsUI()
                        end)
                    end
                end
            end

            addPlBtn.MouseButton1Click:Connect(function()
                if playlists:createPlaylist(newIn.Text) then
                    newIn.Text = ""
                    refreshPlaylistsUI()
                    notify("Listas", "Nova lista criada.", "ok")
                end
            end)
            refreshPlaylistsUI()
        end

        -- -----------------------------------------------------------------
        -- ABA CUSTOM (Importar Sheets + Músicas Salvas)
        -- -----------------------------------------------------------------
        local refreshCustomList
        do
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, 0, 0, 34)
            row.BackgroundTransparency = 1
            row.Parent = pageCustom

            local titleIn = Instance.new("TextBox")
            titleIn.Size = UDim2.new(0.68, -4, 1, 0)
            titleIn.BackgroundColor3 = THEME.Input
            titleIn.PlaceholderText = "Título da partitura..."
            titleIn.Text = ""
            titleIn.Font = Enum.Font.Gotham
            titleIn.TextSize = 12
            titleIn.TextColor3 = THEME.Text
            titleIn.PlaceholderColor3 = THEME.SubText
            titleIn.Parent = row
            Util.corner(titleIn, 6)
            Util.stroke(titleIn, THEME.Border, 1)
            Util.pad(titleIn, 0, 10, 0, 10)

            local bpmIn = Instance.new("TextBox")
            bpmIn.Size = UDim2.new(0.32, -4, 1, 0)
            bpmIn.Position = UDim2.new(0.68, 4, 0, 0)
            bpmIn.BackgroundColor3 = THEME.Input
            bpmIn.PlaceholderText = "BPM"
            bpmIn.Text = "110"
            bpmIn.Font = Enum.Font.Gotham
            bpmIn.TextSize = 12
            bpmIn.TextColor3 = THEME.Text
            bpmIn.PlaceholderColor3 = THEME.SubText
            bpmIn.Parent = row
            Util.corner(bpmIn, 6)
            Util.stroke(bpmIn, THEME.Border, 1)
            Util.pad(bpmIn, 0, 10, 0, 10)

            local sheetBox = Instance.new("TextBox")
            sheetBox.Size = UDim2.new(1, 0, 0, 110)
            sheetBox.BackgroundColor3 = THEME.Input
            sheetBox.PlaceholderText = "Cole sua sheet do Virtual Piano ([tuo] a s - [ypd]) ou notação TempoHub..."
            sheetBox.Text = ""
            sheetBox.Font = Enum.Font.Code
            sheetBox.TextSize = 12
            sheetBox.TextColor3 = THEME.Text
            sheetBox.PlaceholderColor3 = THEME.SubText
            sheetBox.MultiLine = true
            sheetBox.TextWrapped = true
            sheetBox.TextXAlignment = Enum.TextXAlignment.Left
            sheetBox.TextYAlignment = Enum.TextYAlignment.Top
            sheetBox.ClearTextOnFocus = false
            sheetBox.Parent = pageCustom
            Util.corner(sheetBox, 6)
            Util.stroke(sheetBox, THEME.Border, 1)
            Util.pad(sheetBox, 8, 10, 8, 10)

            local btnRow = Instance.new("Frame")
            btnRow.Size = UDim2.new(1, 0, 0, 34)
            btnRow.BackgroundTransparency = 1
            btnRow.Parent = pageCustom

            local fmt = "vp"
            local fmtBtn = Instance.new("TextButton")
            fmtBtn.Size = UDim2.new(0, 150, 1, 0)
            fmtBtn.BackgroundColor3 = THEME.Card
            fmtBtn.Text = "Formato: VP Sheet"
            fmtBtn.Font = Enum.Font.GothamMedium
            fmtBtn.TextSize = 11
            fmtBtn.TextColor3 = THEME.Text
            fmtBtn.Parent = btnRow
            Util.corner(fmtBtn, 6)
            Util.stroke(fmtBtn, THEME.Border, 1)
            fmtBtn.MouseButton1Click:Connect(function()
                fmt = (fmt == "vp") and "musical" or "vp"
                fmtBtn.Text = (fmt == "vp") and "Formato: VP Sheet" or "Formato: TempoHub"
            end)

            local savePlay = Instance.new("TextButton")
            savePlay.Size = UDim2.new(1, -158, 1, 0)
            savePlay.Position = UDim2.new(0, 158, 0, 0)
            savePlay.BackgroundColor3 = THEME.Accent
            savePlay.Text = "Salvar e Tocar Partitura"
            savePlay.Font = Enum.Font.GothamBold
            savePlay.TextSize = 12
            savePlay.TextColor3 = Color3.fromRGB(16, 18, 22)
            savePlay.Parent = btnRow
            Util.corner(savePlay, 6)

            local customContainer = Instance.new("Frame")
            customContainer.Size = UDim2.new(1, 0, 0, 0)
            customContainer.AutomaticSize = Enum.AutomaticSize.Y
            customContainer.BackgroundTransparency = 1
            customContainer.Parent = pageCustom
            local cLay = Instance.new("UIListLayout")
            cLay.Padding = UDim.new(0, 6)
            cLay.Parent = customContainer

            refreshCustomList = function()
                for _, c in ipairs(customContainer:GetChildren()) do
                    if c:IsA("TextButton") then c:Destroy() end
                end
                for _, s in ipairs(SongLibrary.Songs) do
                    if s.class == "Custom" then
                        addActionCard(customContainer, s.title, s.artist .. " • " .. tostring(s.bpm) .. " BPM", "Tocar >", function()
                            playSong(s)
                        end)
                    end
                end
            end

            savePlay.MouseButton1Click:Connect(function()
                if sheetBox.Text:gsub("%s+", "") == "" then return end
                local t = (titleIn.Text ~= "" and titleIn.Text) or ("Custom #" .. tostring(#playlists.customSongs + 1))
                local s = playlists:addCustomSong(t, account.username, bpmIn.Text, sheetBox.Text, fmt)
                titleIn.Text = ""
                sheetBox.Text = ""
                refreshCustomList()
                playSong(s)
            end)
            refreshCustomList()
        end

        -- -----------------------------------------------------------------
        -- ABA UNIVERSAL (Utilidades para qualquer jogo)
        -- -----------------------------------------------------------------
        do
            addToggle(pageUniversal, "Travar Velocidade (WalkSpeed)", "Mantém a velocidade escolhida abaixo", false, function(v)
                gameMods.lockSpeed = v
            end)
            addSlider(pageUniversal, "Velocidade de Caminhada", 16, 120, 16, 1, "", function(v)
                gameMods.walkSpeed = v
            end)
            addToggle(pageUniversal, "Travar Força do Pulo (JumpPower)", "Mantém o salto escolhido abaixo", false, function(v)
                gameMods.lockJump = v
            end)
            addSlider(pageUniversal, "Força do Pulo", 50, 200, 50, 5, "", function(v)
                gameMods.jumpPower = v
            end)
            addToggle(pageUniversal, "Pulo Infinito", "Permite pular novamente no ar", false, function(v)
                gameMods.infJump = v
            end)
            addToggle(pageUniversal, "Noclip", "Atravessa paredes e objetos", false, function(v)
                gameMods.noclip = v
            end)
            addToggle(pageUniversal, "Fullbright", "Remove escuridão e neblina do mapa", false, function(v)
                gameMods:setFullbright(v)
            end)
            addToggle(pageUniversal, "Player ESP", "Destaca jogadores próximos", false, function(v)
                gameMods:setPlayerEsp(v)
            end)
            addToggle(pageUniversal, "Anti-AFK", "Evita desconexão por inatividade", true, function(v)
                gameMods.antiAfk = v
            end)
            addActionCard(pageUniversal, "Reconectar ao Servidor (Rejoin)", "Entra novamente na instância atual", "Rejoin >", function()
                gameMods:rejoin()
            end)
        end

        -- -----------------------------------------------------------------
        -- ABA CONFIGURAÇÕES (Tema, Conta, Atalhos)
        -- -----------------------------------------------------------------
        do
            local accentCard = Instance.new("Frame")
            accentCard.Size = UDim2.new(1, 0, 0, 64)
            accentCard.BackgroundColor3 = THEME.Card
            accentCard.Parent = pageSettings
            Util.corner(accentCard, 6)
            Util.stroke(accentCard, THEME.Border, 1)

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -24, 0, 18)
            lbl.Position = UDim2.new(0, 14, 0, 8)
            lbl.BackgroundTransparency = 1
            lbl.Text = "Cor de Destaque (Accent)"
            lbl.Font = Enum.Font.GothamSemibold
            lbl.TextSize = 12
            lbl.TextColor3 = THEME.Text
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.Parent = accentCard

            local presets = {
                Color3.fromRGB(96, 175, 255),
                Color3.fromRGB(132, 108, 255),
                Color3.fromRGB(78, 205, 138),
                Color3.fromRGB(245, 194, 92),
                Color3.fromRGB(235, 92, 112),
            }
            for i, col in ipairs(presets) do
                local sw = Instance.new("TextButton")
                sw.Size = UDim2.new(0, 24, 0, 24)
                sw.Position = UDim2.new(0, 14 + (i - 1) * 32, 0, 32)
                sw.BackgroundColor3 = col
                sw.Text = ""
                sw.Parent = accentCard
                Util.corner(sw, 12)
                sw.MouseButton1Click:Connect(function()
                    THEME.Accent = col
                    activePill.BackgroundColor3 = col
                    progFill.BackgroundColor3 = col
                    dPlay.BackgroundColor3 = col
                    for _, b in ipairs(eqBars) do b.BackgroundColor3 = col end
                    if navButtons[currentTab] then
                        navButtons[currentTab].icon.TextColor3 = col
                    end
                    notify("Aparência", "Cor de destaque atualizada.", "ok")
                end)
            end

            addActionCard(pageSettings, "Conta KeyAuth: " .. account.username, "Plano: " .. tostring(account.subscription or "Standard") .. "  •  Autenticação em nuvem ativa", "Ativa", function() end)
            addActionCard(pageSettings, "Copiar Loadstring do Hub", "Copia o comando atualizado para área de transferência", "Copiar >", function()
                if setclipboard then
                    pcall(setclipboard, 'loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/Loader.lua"))()')
                    notify("Clipboard", "Loadstring copiado!", "ok")
                end
            end)
        end

        -- =================================================================
        -- EVENTOS DO PLAYER & JANELA
        -- =================================================================
        local function fmtTime(sec)
            sec = math.max(0, math.floor(sec + 0.5))
            return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
        end

        engine.onProgress = function(elapsed, total)
            local r = (total > 0) and math.clamp(elapsed / total, 0, 1) or 0
            progFill.Size = UDim2.new(r, 0, 1, 0)
            timeLbl.Text = fmtTime(elapsed) .. " / " .. fmtTime(total)
        end

        engine.onStateChanged = function()
            dPlay.Text = (engine.isPlaying and not engine.isPaused) and "Pause" or "Play"
            if not engine.isPlaying or engine.isPaused then
                for _, bar in ipairs(eqBars) do
                    Util.tween(bar, 0.16, { Size = UDim2.new(0, 3, 0, 5) })
                end
            end
        end

        local function playNext()
            local q = playlists:popQueue()
            if q then playSong(q, playlists.activePlaylistIndex ~= nil) return end
            if playlists.activePlaylistIndex then
                local pl = playlists.playlists[playlists.activePlaylistIndex]
                if pl and #pl.songs > 0 then
                    playlists.activePlaylistCursor = playlists.activePlaylistCursor + 1
                    if playlists.activePlaylistCursor > #pl.songs then
                        if engine.loopMode == "list" then playlists.activePlaylistCursor = 1
                        else playlists.activePlaylistIndex = nil return end
                    end
                    local ns = playlists:findSongById(pl.songs[playlists.activePlaylistCursor])
                    if ns then playSong(ns, true) end
                end
            elseif engine.loopMode == "song" and engine.currentSong then
                engine:play(engine.currentSong)
            end
        end

        engine.onSongFinished = function()
            if engine.loopMode == "song" and engine.currentSong then
                engine:play(engine.currentSong)
            else
                playNext()
            end
        end

        dPlay.MouseButton1Click:Connect(function()
            if engine.isPlaying then engine:pause()
            elseif engine.currentSong then engine:play()
            elseif #SongLibrary.Songs > 0 then playSong(SongLibrary.Songs[1]) end
        end)
        dStop.MouseButton1Click:Connect(function() engine:stop() end)
        dNext.MouseButton1Click:Connect(playNext)
        dPrev.MouseButton1Click:Connect(function() engine:seekPercent(0) end)

        dLoop.MouseButton1Click:Connect(function()
            if engine.loopMode == "none" then
                engine.loopMode = "song"
                dLoop.Text = "Loop: 1x"
            elseif engine.loopMode == "song" then
                engine.loopMode = "list"
                dLoop.Text = "Loop: All"
            else
                engine.loopMode = "none"
                dLoop.Text = "Loop: Off"
            end
        end)

        progBg.MouseButton1Down:Connect(function(x)
            local w = progBg.AbsoluteSize.X
            if w > 0 then engine:seekPercent((x - progBg.AbsolutePosition.X) / w) end
        end)

        btnMin.MouseButton1Click:Connect(function()
            isMinimized = not isMinimized
            body.Visible = not isMinimized
            dock.Visible = not isMinimized
            local targetSize = isMinimized and UDim2.new(0, 340, 0, 40) or (isExpanded and EXPANDED_SIZE or NORMAL_SIZE)
            Util.tween(main, 0.22, { Size = targetSize })
        end)

        btnMax.MouseButton1Click:Connect(function()
            if isMinimized then
                isMinimized = false
                body.Visible = true
                dock.Visible = true
            end
            isExpanded = not isExpanded
            Util.tween(main, 0.24, { Size = isExpanded and EXPANDED_SIZE or NORMAL_SIZE })
        end)

        local keyConn
        local hubAlive = true
        local function fullCleanup()
            hubAlive = false
            if keyConn then keyConn:Disconnect() keyConn = nil end
            engine:stop()
            gameMods:destroy()
            if screenGui and screenGui.Parent then
                screenGui:Destroy()
            end
        end

        btnClose.MouseButton1Click:Connect(function()
            local tw = Util.tween(main, 0.2, { BackgroundTransparency = 1, Size = UDim2.new(0, 660, 0, 400) })
            if tw then tw.Completed:Wait() end
            fullCleanup()
        end)

        keyConn = Services.UserInputService.InputBegan:Connect(function(inp, gp)
            if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
                main.Visible = not main.Visible
            end
        end)

        local env = (getgenv and getgenv()) or _G
        env.TempoHubCleanup = fullCleanup

        -- Verificação periódica de sessão KeyAuth (encerra se a licença for revogada/banida)
        task.spawn(function()
            while hubAlive do
                task.wait(180)
                if not hubAlive then break end
                local validSess = auth:checkSession()
                if not validSess then
                    notify("KeyAuth", "Sessão expirada ou revogada.", "err")
                    task.wait(1.5)
                    fullCleanup()
                    break
                end
            end
        end)

        switchTab("Principal")
        notify("TempoHub", "Bem-vindo, " .. account.username .. " • " .. detected.badge, "ok")
    end

    showAuthScreen()
end

FluentUI.start()
