--[[
    VELYCH // BEYOND THE LIMITS v4.0 (TempoHub Modular Edition)
    Repositorio: https://github.com/Kenzo02165/TempoHub
]]

do
    local env = (getgenv and getgenv()) or _G
    if env.TempoHubCleanup then
        pcall(env.TempoHubCleanup)
    end
end

local HUB_VERSION = "4.0"
local BASE_URL = "https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/"
local WORKER_CONFIG_URL = "https://tempohub-log.pvkis-pdc.workers.dev/config"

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
local I18n = import("Core/I18n.lua")()
local GhostMod = import("Core/GhostRecorder.lua")(Util)
local SmartNavMod = import("Core/SmartNav.lua")(Util)
local RemoteCtrlMod = import("Core/RemoteControl.lua")(Util)
local Themes = import("UI/Themes.lua")
local Auth = import("Core/Auth.lua")(Util, BASE_URL, HUB_VERSION)
local ProfileMgr = import("Core/ProfileMgr.lua")(Util)
local GameDetector = import("Core/GameDetector.lua")(Util)
local Detected = GameDetector.detect()
local PianoMod = import("Core/PianoEngine.lua")(Util)
local AutoAccompanyMod = import("Core/AutoAccompany.lua")(Util)
local PianoRecMod = import("Core/PianoRecorder.lua")(Util)
local SongLibrary = import("Songs/Library.lua")
local PlaylistMgr = import("Core/PlaylistMgr.lua")(Util, SongLibrary)
local MusicMod = import("Core/MusicPlayer.lua")(Util)
local UniversalMod = import("Games/Universal.lua")(Util, function() end)
local WatermarkMod = import("UI/Watermark.lua")(Util)
local ToastMod = import("UI/Toast.lua")(Util)
local MiniPlayerMod = import("UI/MiniPlayer.lua")(Util)
local MacroMod = import("Core/MacroMgr.lua")(Util)
local CloudMod = import("Core/CloudMod.lua")(Util)
local StatsMod = import("Core/StatsMgr.lua")(Util)
local VisualsMod = import("Core/Visuals.lua")(Util)
local ComponentsMod = import("UI/Components.lua")(Util)
local Radar2DMod = import("UI/Radar2D.lua")(Util)
local ActiveListMod = import("UI/ActiveList.lua")(Util)
local AutopilotMod = import("Core/Autopilot.lua")(Util)
local VelychAIMod = import("UI/VelychAI.lua")(Util)
local FrostTokens = import("UI/FrostTokens.lua")(Util)
local ParticlePool = import("UI/ParticlePool.lua")(Util)
local VelychAIDispatcher = import("UI/VelychAIDispatcher.lua")(Util)
local AuthLauncher = import("UI/AuthLauncher.lua")
local PrimaryPages = import("UI/Pages/PrimaryPages.lua")
local WorldPages = import("UI/Pages/WorldPages.lua")
local StudioPages = import("UI/Pages/StudioPages.lua")
local Ascended = nil
do
    local okAsc, resAsc = pcall(function() return import("Ascended/Bridge.lua")() end)
    if okAsc then
        Ascended = resAsc
    else
        warn("[TempoHub] bridge Ascended falhou: " .. tostring(resAsc))
    end
end

local function fetchRemoteConfig()
    local sources = {
        WORKER_CONFIG_URL .. "?t=" .. tostring(os.time()),
        BASE_URL .. "config.json?t=" .. tostring(os.time())
    }
    for _, url in ipairs(sources) do
        local ok, raw = pcall(function() return game:HttpGet(url) end)
        if ok and type(raw) == "string" and raw:sub(1, 1) == "{" then
            local okJ, cfg = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
            if okJ and type(cfg) == "table" then
                return cfg
            end
        end
    end
    return { maintenance = false, extraWallpapers = {}, extraMusic = {} }
end

local RemoteConfig = fetchRemoteConfig()
if type(RemoteConfig.extraSongs) == "table" then
    for _, s in ipairs(RemoteConfig.extraSongs) do
        if type(s) == "table" and s.title and s.sheet then
            s.class = tostring(s.class or "Melancólicas")
            s.id = s.id or ("Cloud::" .. tostring(s.title))
            table.insert(SongLibrary.Songs, 1, s)
        end
    end
end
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
    Version = HUB_VERSION,
    Util = Util,
    I18n = I18n,
    GhostMod = GhostMod,
    SmartNavMod = SmartNavMod,
    RemoteCtrlMod = RemoteCtrlMod,
    BaseUrl = BASE_URL,
    Themes = Themes,
    Auth = Auth,
    ProfileMgr = ProfileMgr,
    GameDetector = GameDetector,
    Detected = Detected,
    PianoMod = PianoMod,
    AutoAccompanyMod = AutoAccompanyMod,
    PianoRecMod = PianoRecMod,
    SongLibrary = SongLibrary,
    PlaylistMgr = PlaylistMgr,
    MusicMod = MusicMod,
    UniversalMod = UniversalMod,
    WatermarkMod = WatermarkMod,
    ToastMod = ToastMod,
    MiniPlayerMod = MiniPlayerMod,
    MacroMod = MacroMod,
    CloudMod = CloudMod,
    StatsMod = StatsMod,
    VisualsMod = VisualsMod,
    ComponentsMod = ComponentsMod,
    Radar2DMod = Radar2DMod,
    ActiveListMod = ActiveListMod,
    AutopilotMod = AutopilotMod,
    VelychAIMod = VelychAIMod,
    VelychAIDispatcher = VelychAIDispatcher,
    FrostTokens = FrostTokens,
    ParticlePool = ParticlePool,
    AuthLauncher = AuthLauncher,
    PrimaryPages = PrimaryPages,
    WorldPages = WorldPages,
    StudioPages = StudioPages,
    Ascended = Ascended,
    RemoteConfig = RemoteConfig,
    FetchConfig = fetchRemoteConfig,
    ImportFn = import
})

HubUI.start()
