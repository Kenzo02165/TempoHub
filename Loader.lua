--[[
    TempoHub v3.0 // Velych Glass Launcher & Multi-Game Suite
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
local Auth = import("Core/Auth.lua")(Util, BASE_URL)
local GameDetector = import("Core/GameDetector.lua")(Util)
local Detected = GameDetector.detect()
local PianoMod = import("Core/PianoEngine.lua")(Util)
local SongLibrary = import("Songs/Library.lua")
local PlaylistMgr = import("Core/PlaylistMgr.lua")(Util, SongLibrary)
local MusicMod = import("Core/MusicPlayer.lua")(Util)
local UniversalMod = import("Games/Universal.lua")(Util, function() end)

-- Carrega configuracao remota (Manutencao, Wallpapers extras e Musicas extras)
local function fetchRemoteConfig()
    local ok, raw = pcall(function()
        return game:HttpGet(BASE_URL .. "config.json?t=" .. tostring(os.time()))
    end)
    if ok and type(raw) == "string" and raw ~= "" then
        local okJ, cfg = pcall(function()
            return Util.Services.HttpService:JSONDecode(raw)
        end)
        if okJ and type(cfg) == "table" then
            return cfg
        end
    end
    return { maintenance = false, extraWallpapers = {}, extraMusic = {} }
end

local RemoteConfig = fetchRemoteConfig()
if type(RemoteConfig.extraWallpapers) == "table" then
    for _, wp in ipairs(RemoteConfig.extraWallpapers) do
        if type(wp) == "table" and wp.name and (wp.url or wp.path) then
            table.insert(Themes.Wallpapers, 1, {
                name = tostring(wp.name),
                path = tostring(wp.url or wp.path),
                desc = tostring(wp.desc or "Wallpaper remoto")
            })
        end
    end
end

local HubUI = import("UI/HubUI.lua")({
    Util = Util,
    BaseUrl = BASE_URL,
    Themes = Themes,
    Auth = Auth,
    GameDetector = GameDetector,
    Detected = Detected,
    PianoMod = PianoMod,
    SongLibrary = SongLibrary,
    PlaylistMgr = PlaylistMgr,
    MusicMod = MusicMod,
    UniversalMod = UniversalMod,
    RemoteConfig = RemoteConfig,
    FetchConfig = fetchRemoteConfig,
    ImportFn = import
})

HubUI.start()
