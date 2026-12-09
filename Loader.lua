--[[
    TempoHub v2.0 // Modular Loader
    Repositorio: https://github.com/Kenzo02165/TempoHub
]]

do
    local env = (getgenv and getgenv()) or _G
    if env.TempoHubCleanup then
        pcall(env.TempoHubCleanup)
    end
end

local BASE_URL = "https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/"

local function import(path)
    local url = BASE_URL .. path .. "?t=" .. tostring(math.floor(os.time() / 60))
    local okGet, src = pcall(function()
        return game:HttpGet(url)
    end)
    if not okGet or type(src) ~= "string" or src == "" then
        error("[TempoHub] Falha ao baixar modulo: " .. path)
    end
    local fn, compileErr = loadstring(src, "@" .. path)
    if not fn then
        error("[TempoHub] Erro de sintaxe em " .. path .. ": " .. tostring(compileErr))
    end
    return fn()
end

local Util = import("Core/Util.lua")
local Themes = import("UI/Themes.lua")
local AuthFactory = import("Core/Auth.lua")
local Auth = AuthFactory(Util, BASE_URL)
local GameDetector = import("Core/GameDetector.lua")(Util)
local Detected = GameDetector.detect()
local PianoMod = import("Core/PianoEngine.lua")(Util)
local SongLibrary = import("Songs/Library.lua")
local PlaylistMgr = import("Core/PlaylistMgr.lua")(Util, SongLibrary)
local UniversalMod = import("Games/Universal.lua")(Util, function() end)

local HubUI = import("UI/HubUI.lua")({
    Util = Util,
    Themes = Themes,
    Auth = Auth,
    GameDetector = GameDetector,
    Detected = Detected,
    PianoMod = PianoMod,
    SongLibrary = SongLibrary,
    PlaylistMgr = PlaylistMgr,
    UniversalMod = UniversalMod,
    ImportFn = import
})

HubUI.start()
