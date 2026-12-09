local Util = {}

local function getService(name)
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

Util.Services = {
    Players = getService("Players"),
    UserInputService = getService("UserInputService"),
    TweenService = getService("TweenService"),
    HttpService = getService("HttpService"),
    CoreGui = getService("CoreGui"),
    RunService = getService("RunService"),
    VIM = getService("VirtualInputManager"),
    Lighting = getService("Lighting"),
    MarketplaceService = getService("MarketplaceService"),
    TeleportService = getService("TeleportService"),
    VirtualUser = getService("VirtualUser"),
    RbxAnalyticsService = getService("RbxAnalyticsService"),
    SoundService = getService("SoundService")
}

Util.Icons = {
    Crown = "rbxassetid://7733765398",
    Gamepad = "rbxassetid://7733799901",
    Globe = "rbxassetid://7733954760",
    Settings = "rbxassetid://7734053495",
    Shield = "rbxassetid://10734951847",
    User = "rbxassetid://7743875962",
    Music = "rbxassetid://7734020554"
}

function Util.tween(obj, duration, props, style, dir)
    if not obj or not Util.Services.TweenService then return nil end
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quint,
        dir or Enum.EasingDirection.Out
    )
    local tw = Util.Services.TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

function Util.hash(str)
    local h1, h2 = 5381, 2166136261
    local s = "TH_V2_SALT::" .. tostring(str or "")
    for i = 1, #s do
        local b = string.byte(s, i)
        h1 = ((h1 * 33) + b) % 4294967291
        h2 = ((h2 * 16777619) + b + i) % 4294967279
    end
    return string.format("%08x%08x", h1, h2)
end

function Util.getHwid()
    if gethwid then
        local ok, res = pcall(gethwid)
        if ok and res and res ~= "" then return tostring(res) end
    end
    if Util.Services.RbxAnalyticsService then
        local ok, res = pcall(function()
            return Util.Services.RbxAnalyticsService:GetClientId()
        end)
        if ok and res and res ~= "" then return tostring(res) end
    end
    return "LOCAL_CLIENT"
end

function Util.getExecutorName()
    if identifyexecutor then
        local ok, name = pcall(identifyexecutor)
        if ok and name then return tostring(name) end
    end
    if getexecutorname then
        local ok, name = pcall(getexecutorname)
        if ok and name then return tostring(name) end
    end
    return "Roblox Executor"
end

function Util.getGuiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local ok = pcall(function() local _ = Util.Services.CoreGui.Name end)
    if ok then return Util.Services.CoreGui end
    return Util.Services.Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- Baixa imagem do repositorio GitHub ou URL direta e carrega via getcustomasset (cache local validado)
function Util.loadRemoteAsset(relPathOrUrl, baseUrl, fallbackAsset)
    if not (getcustomasset and writefile) then
        return fallbackAsset or ""
    end
    local isFullUrl = type(relPathOrUrl) == "string" and (relPathOrUrl:sub(1, 8) == "https://" or relPathOrUrl:sub(1, 7) == "http://")
    local targetUrl = isFullUrl and relPathOrUrl or (baseUrl .. tostring(relPathOrUrl))
    local safeName = "TempoHub_WP_" .. Util.hash(targetUrl):sub(1, 12) .. ".jpg"

    local function isValidImageBytes(b)
        if type(b) ~= "string" or #b < 256 then return false end
        -- JPEG (\255\216), PNG (\137PNG) ou WebP (RIFF)
        return (b:sub(1, 2) == "\255\216")
            or (b:sub(1, 4) == "\137PNG")
            or (b:sub(1, 4) == "RIFF")
    end

    local okLoad, assetUri = pcall(function()
        local needsDownload = true
        if isfile and isfile(safeName) and readfile then
            local existing = readfile(safeName)
            if isValidImageBytes(existing) then
                needsDownload = false
            end
        end
        if needsDownload then
            local bytes = game:HttpGet(targetUrl)
            if isValidImageBytes(bytes) then
                writefile(safeName, bytes)
            else
                return nil
            end
        end
        return getcustomasset(safeName)
    end)
    if okLoad and type(assetUri) == "string" and assetUri ~= "" then
        return assetUri
    end
    return fallbackAsset or ""
end

function Util.corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = obj
    return c
end

function Util.stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(64, 68, 84)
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

function Util.formatRemaining(expiresAt)
    if not expiresAt or expiresAt == 0 or expiresAt == "lifetime" then
        return "Vitalicia"
    end
    local diff = expiresAt - os.time()
    if diff <= 0 then return "Expirada" end
    local days = math.floor(diff / 86400)
    local hours = math.floor((diff % 86400) / 3600)
    local mins = math.floor((diff % 3600) / 60)
    if days > 0 then
        return string.format("%dd %02dh %02dm", days, hours, mins)
    end
    return string.format("%02dh %02dm %02ds", hours, mins, diff % 60)
end

return Util
