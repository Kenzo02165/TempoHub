-- VELYCH // UI/FrostTokens.lua
-- Sistema unificado de design: tokens Frost Glass, contraste inteligente, backdrop e logotipo.
return function(Util)
    local Tokens = {}

    Tokens.Brand = "VELYCH"
    Tokens.Subtitle = "BEYOND THE LIMITS"
    Tokens.Version = (Util.Config and Util.Config.Version) or "4.0"

    Tokens.Radius = {
        Window = 14,
        Card = 9,
        Control = 7,
        Pill = 999
    }

    Tokens.Glyphs = {
        Principal = "◈",
        Jogo = "▸",
        Visuais = "◎",
        Movimento = "»",
        Player = "◇",
        Mundo = "✦",
        Teleporte = "⌖",
        Midia = "♪",
        Scripts = "</>",
        IA = "✧",
        Config = "⚙",
        Admin = "★",
        Search = "⌕"
    }

    function Tokens.getContrastText(bgCol)
        if not bgCol then return Color3.new(1, 1, 1) end
        local lum = 0.299 * bgCol.R + 0.587 * bgCol.G + 0.114 * bgCol.B
        return (lum > 0.60) and Color3.fromRGB(12, 12, 18) or Color3.fromRGB(248, 247, 255)
    end

    function Tokens.resolveWallpaperUri(Themes, wpName)
        local fallback = (game.PlaceId and game.PlaceId > 0)
            and ("rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=512&h=512")
            or ""
        for _, wp in ipairs(Themes.Wallpapers) do
            if wp.name == wpName then
                if wp.path == "NONE" then return "" end
                if wp.path == nil then return fallback end
                local baseUrl = (Util.Config and Util.Config.BaseUrl) or ""
                return Util.loadRemoteAsset(wp.path, baseUrl, fallback)
            end
        end
        return fallback
    end

    function Tokens.buildGlassBackdrop(parent, THEME, Themes, getWpName, getDimAlpha)
        local layer = Instance.new("Frame")
        layer.Name = "Velych_Backdrop"
        layer.Size = UDim2.new(1, 0, 1, 0)
        layer.BackgroundTransparency = 1
        layer.ClipsDescendants = true
        layer.ZIndex = 1
        layer.Parent = parent

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Crop
        img.ImageTransparency = 0.48
        img.ZIndex = 1
        img.Parent = layer

        local dim = Instance.new("Frame")
        dim.Size = UDim2.new(1, 0, 1, 0)
        dim.BackgroundColor3 = THEME.Bg
        dim.BackgroundTransparency = math.clamp(getDimAlpha and getDimAlpha() or 0.22, 0.08, 0.72)
        dim.BorderSizePixel = 0
        dim.ZIndex = 2
        dim.Parent = layer

        -- Halo violeta sutil de vidro fosco nos cantos
        local glow = Instance.new("UIGradient")
        glow.Rotation = 135
        glow.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Accent),
            ColorSequenceKeypoint.new(0.45, THEME.Bg),
            ColorSequenceKeypoint.new(1, THEME.Accent2 or THEME.Accent)
        })
        glow.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.86),
            NumberSequenceKeypoint.new(0.42, 0.98),
            NumberSequenceKeypoint.new(1, 0.88)
        })
        glow.Parent = dim

        local function refresh(newTheme)
            local T = newTheme or THEME
            dim.BackgroundColor3 = T.Bg
            dim.BackgroundTransparency = math.clamp(getDimAlpha and getDimAlpha() or 0.22, 0.08, 0.72)
            glow.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, T.Accent),
                ColorSequenceKeypoint.new(0.45, T.Bg),
                ColorSequenceKeypoint.new(1, T.Accent2 or T.Accent)
            })
            local wp = getWpName and getWpName() or "Minimalista"
            task.spawn(function()
                local uri = Tokens.resolveWallpaperUri(Themes, wp)
                if img and img.Parent then
                    img.Image = uri
                    img.Visible = (uri ~= "")
                end
            end)
        end

        refresh(THEME)
        return layer, refresh
    end

    function Tokens.makeLogoBadge(parent, THEME, sz, pos)
        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, sz, 0, sz)
        box.Position = pos
        box.BackgroundColor3 = THEME.Card
        box.BackgroundTransparency = 0.15
        box.ClipsDescendants = true
        box.ZIndex = (parent.ZIndex or 5) + 2
        box.Parent = parent
        Util.corner(box, math.max(8, math.floor(sz * 0.28)))
        local st = Util.stroke(box, THEME.Accent, 1.4, 0.18)

        local ft = Instance.new("TextLabel")
        ft.Size = UDim2.new(1, 0, 1, 0)
        ft.BackgroundTransparency = 1
        ft.Text = "V"
        ft.Font = Enum.Font.GothamBlack
        ft.TextSize = math.max(11, math.floor(sz * 0.48))
        ft.TextColor3 = THEME.Accent2 or THEME.Accent
        ft.ZIndex = box.ZIndex + 1
        ft.Parent = box

        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(1, 0, 1, 0)
        img.BackgroundTransparency = 1
        img.ScaleType = Enum.ScaleType.Crop
        img.ZIndex = box.ZIndex + 2
        img.Parent = box
        Util.corner(img, math.max(8, math.floor(sz * 0.28)))

        task.spawn(function()
            local baseUrl = (Util.Config and Util.Config.BaseUrl) or ""
            local uri = Util.loadRemoteAsset("Assets/logo_tempohub.jpg", baseUrl, "")
            if uri ~= "" and img and img.Parent then
                img.Image = uri
                ft.Visible = false
            end
        end)

        return {
            frame = box,
            refreshTheme = function(t)
                box.BackgroundColor3 = t.Card
                st.Color = t.Accent
                ft.TextColor3 = t.Accent2 or t.Accent
            end
        }
    end

    function Tokens.computeResponsiveWindowSize(baseW, baseH, scale)
        local cam = workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local sc = math.clamp(tonumber(scale) or 1.0, 0.8, 1.2)
        local w = math.min(math.floor(baseW * sc), math.max(480, vp.X - 48))
        local h = math.min(math.floor(baseH * sc), math.max(360, vp.Y - 64))
        return w, h, vp
    end

    return Tokens
end