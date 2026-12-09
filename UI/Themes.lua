local Themes = {}

Themes.Presets = {
    ["Natal (Christmas)"] = {
        Name = "Natal (Christmas)",
        Bg = Color3.fromRGB(16, 14, 17),
        Sidebar = Color3.fromRGB(13, 17, 15),
        Card = Color3.fromRGB(27, 21, 24),
        CardHover = Color3.fromRGB(39, 28, 32),
        Input = Color3.fromRGB(21, 17, 20),
        Border = Color3.fromRGB(88, 42, 48),
        Text = Color3.fromRGB(248, 244, 240),
        SubText = Color3.fromRGB(178, 166, 162),
        Accent = Color3.fromRGB(235, 76, 86),
        Accent2 = Color3.fromRGB(68, 186, 122),
        Success = Color3.fromRGB(74, 202, 132),
        Warn = Color3.fromRGB(246, 202, 92),
        Danger = Color3.fromRGB(245, 92, 92),
        Snow = true,
        DefaultWallpaper = "Natal Bokeh",
        Banner = "Edicao Especial de Natal • Neve Ativa"
    },
    ["Velych Tactical"] = {
        Name = "Velych Tactical",
        Bg = Color3.fromRGB(15, 16, 21),
        Sidebar = Color3.fromRGB(11, 12, 16),
        Card = Color3.fromRGB(24, 26, 34),
        CardHover = Color3.fromRGB(33, 36, 46),
        Input = Color3.fromRGB(19, 20, 27),
        Border = Color3.fromRGB(48, 52, 68),
        Text = Color3.fromRGB(242, 244, 250),
        SubText = Color3.fromRGB(150, 156, 172),
        Accent = Color3.fromRGB(88, 168, 255),
        Accent2 = Color3.fromRGB(122, 102, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        DefaultWallpaper = "Launcher Tatico",
        Banner = "Velych Launcher • Multi-Jogos"
    },
    ["Midnight Violet"] = {
        Name = "Midnight Violet",
        Bg = Color3.fromRGB(16, 14, 24),
        Sidebar = Color3.fromRGB(12, 10, 19),
        Card = Color3.fromRGB(26, 23, 38),
        CardHover = Color3.fromRGB(35, 31, 50),
        Input = Color3.fromRGB(20, 18, 30),
        Border = Color3.fromRGB(58, 50, 82),
        Text = Color3.fromRGB(242, 240, 250),
        SubText = Color3.fromRGB(156, 150, 178),
        Accent = Color3.fromRGB(142, 112, 255),
        Accent2 = Color3.fromRGB(96, 175, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        DefaultWallpaper = "Jogo Atual (Live)",
        Banner = nil
    },
    ["Obsidian Gold"] = {
        Name = "Obsidian Gold",
        Bg = Color3.fromRGB(15, 15, 17),
        Sidebar = Color3.fromRGB(11, 11, 13),
        Card = Color3.fromRGB(25, 25, 28),
        CardHover = Color3.fromRGB(35, 34, 38),
        Input = Color3.fromRGB(19, 19, 22),
        Border = Color3.fromRGB(68, 60, 44),
        Text = Color3.fromRGB(246, 244, 238),
        SubText = Color3.fromRGB(168, 162, 148),
        Accent = Color3.fromRGB(242, 194, 88),
        Accent2 = Color3.fromRGB(214, 154, 56),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(242, 194, 88),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        DefaultWallpaper = "Launcher Tatico",
        Banner = nil
    },
    ["Emerald Cyber"] = {
        Name = "Emerald Cyber",
        Bg = Color3.fromRGB(13, 18, 17),
        Sidebar = Color3.fromRGB(10, 14, 13),
        Card = Color3.fromRGB(20, 29, 27),
        CardHover = Color3.fromRGB(27, 39, 36),
        Input = Color3.fromRGB(16, 23, 21),
        Border = Color3.fromRGB(40, 68, 62),
        Text = Color3.fromRGB(238, 248, 245),
        SubText = Color3.fromRGB(142, 168, 160),
        Accent = Color3.fromRGB(68, 214, 152),
        Accent2 = Color3.fromRGB(80, 185, 220),
        Success = Color3.fromRGB(68, 214, 152),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        DefaultWallpaper = "Jogo Atual (Live)",
        Banner = nil
    }
}

Themes.Wallpapers = {
    "Natal Bokeh",
    "Launcher Tatico",
    "Jogo Atual (Live)",
    "Minimalista"
}

function Themes.getDefault()
    local m = tonumber(os.date("%m")) or 1
    if m == 12 then
        return Themes.Presets["Natal (Christmas)"]
    end
    return Themes.Presets["Velych Tactical"]
end

return Themes
