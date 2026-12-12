local Util = {}

Util.Config = {
    Version = "4.0",
    Brand = "VELYCH",
    Subtitle = "BEYOND THE LIMITS",
    BaseUrl = "https://raw.githubusercontent.com/Kenzo02165/TempoHub/main/",
    RelayUrl = "https://tempohub-log.pvkis-pdc.workers.dev"
}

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

-- Som sutil de interface (UI SFX)
function Util.playSfx(kind, enabled)
    if enabled == false then return end
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = (kind == "toast") and "rbxassetid://4590657391" or "rbxassetid://6895079853"
        s.Volume = (kind == "toast") and 0.22 or 0.16
        s.PlaybackSpeed = (kind == "toggle") and 1.15 or 1.0
        s.Parent = Util.Services.SoundService or workspace
        s:Play()
        task.delay(1.2, function()
            if s and s.Parent then s:Destroy() end
        end)
    end)
end

-- Baixa imagem binaria (request/http_request primeiro para evitar corrupcao de \0) e carrega via getcustomasset/getsynasset
function Util.loadRemoteAsset(relPathOrUrl, baseUrl, fallbackAsset)
    if type(relPathOrUrl) == "string" then
        if relPathOrUrl:sub(1, 13) == "rbxassetid://" or relPathOrUrl:sub(1, 11) == "rbxthumb://" then
            return relPathOrUrl
        end
        if relPathOrUrl:match("^%d+$") then
            return "rbxassetid://" .. relPathOrUrl
        end
    end

    local assetFn = getcustomasset or getsynasset
    if not (assetFn and writefile) then
        return fallbackAsset or ""
    end

    local isFullUrl = type(relPathOrUrl) == "string" and (relPathOrUrl:sub(1, 8) == "https://" or relPathOrUrl:sub(1, 7) == "http://")
    local targetUrl = isFullUrl and relPathOrUrl or (baseUrl .. tostring(relPathOrUrl))
    local hashBase = "TempoHub_WP_V2_" .. Util.hash(targetUrl):sub(1, 12)

    local function detectExt(b)
        if type(b) ~= "string" or #b < 256 then return nil end
        if b:sub(1, 2) == "\255\216" then return ".jpg" end
        if b:sub(1, 4) == "\137PNG" then return ".png" end
        if b:sub(1, 4) == "RIFF" then return ".webp" end
        return nil
    end

    local function downloadBinary(url)
        local env = (getgenv and getgenv()) or _G
        local reqFn = request or http_request or (http and http.request) or (syn and syn.request) or env.request or env.http_request
        if reqFn then
            local okR, res = pcall(reqFn, {
                Url = url,
                Method = "GET",
                Headers = { ["User-Agent"] = "Mozilla/5.0", ["Accept"] = "image/*,*/*;q=0.8" }
            })
            if okR and type(res) == "table" and type(res.Body) == "string" and detectExt(res.Body) then
                return res.Body
            end
        end
        local okG, raw = pcall(function() return game:HttpGet(url) end)
        if okG and type(raw) == "string" and detectExt(raw) then
            return raw
        end
        return nil
    end

    local okLoad, assetUri = pcall(function()
        -- Verifica cache existente (.jpg / .png / .webp)
        if isfile and readfile then
            for _, ext in ipairs({ ".jpg", ".png", ".webp" }) do
                local fn = hashBase .. ext
                if isfile(fn) then
                    local existing = readfile(fn)
                    if detectExt(existing) then
                        return assetFn(fn)
                    end
                end
            end
        end

        local bytes = downloadBinary(targetUrl)
        local ext = detectExt(bytes)
        if not ext then return nil end

        local fn = hashBase .. ext
        writefile(fn, bytes)
        return assetFn(fn)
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

function Util.escRichText(str)
    return tostring(str or "")
        :gsub("&", "&amp;")
        :gsub("<", "&lt;")
        :gsub(">", "&gt;")
end

function Util.getHttpRequester()
    local env = (getgenv and getgenv()) or _G
    return request
        or http_request
        or (http and http.request)
        or (syn and syn.request)
        or env.request
        or env.http_request
end

function Util.requestJson(opts)
    local url = opts and opts.Url
    local method = (opts and opts.Method) or "GET"
    local headers = (opts and opts.Headers) or {}
    local reqFn = Util.getHttpRequester()
    local raw, statusCode, networkErr = nil, 0, nil

    if reqFn then
        local payload = opts and opts.Body
        if type(payload) == "table" then
            local okEnc, encStr = pcall(function()
                return Util.Services.HttpService:JSONEncode(payload)
            end)
            if not okEnc then
                return nil, "Falha ao codificar JSON.", 0
            end
            payload = encStr
            if not headers["Content-Type"] then
                headers["Content-Type"] = "application/json"
            end
        end
        local ok, res = pcall(reqFn, {
            Url = url,
            Method = method,
            Headers = headers,
            Body = payload
        })
        if ok and type(res) == "table" then
            statusCode = tonumber(res.StatusCode) or 0
            raw = res.Body
        else
            networkErr = "Sem resposta HTTP."
        end
    elseif method == "GET" then
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and type(body) == "string" then
            raw = body
            statusCode = 200
        else
            networkErr = "Falha em HttpGet."
        end
    else
        return nil, "Executor sem suporte a HTTP POST.", 0
    end

    if type(raw) ~= "string" or raw == "" then
        return nil, networkErr or "Servidor TempoHub indisponivel.", statusCode
    end
    local okDec, decoded = pcall(function()
        return Util.Services.HttpService:JSONDecode(raw)
    end)
    if not okDec or type(decoded) ~= "table" then
        return nil, "Resposta invalida do servidor (HTTP " .. tostring(statusCode) .. ").", statusCode
    end
    return decoded, nil, statusCode
end

function Util.makeDraggable(handle, target, onMove)
    if not (handle and target) then
        return { destroy = function() end }
    end
    local dragging, moved, dragStart, startPos = false, false, nil, nil
    local conns = {}
    local uis = Util.Services.UserInputService

    table.insert(conns, handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = inp.Position
            startPos = target.Position
        end
    end))
    if uis then
        table.insert(conns, uis.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local d = inp.Position - dragStart
                if d.Magnitude > 4 then moved = true end
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                if onMove then pcall(onMove, target.Position) end
            end
        end))
        table.insert(conns, uis.InputEnded:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
            end
        end))
    end

    return {
        wasMoved = function() return moved end,
        destroy = function()
            for _, c in ipairs(conns) do
                pcall(function() c:Disconnect() end)
            end
            conns = {}
        end
    }
end

return Util
