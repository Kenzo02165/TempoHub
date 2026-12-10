local Themes = {}

Themes.Presets = {
    ["Natal (Christmas)"] = {
        Name = "Natal (Christmas)",
        Bg = Color3.fromRGB(13, 12, 16),
        Sidebar = Color3.fromRGB(10, 11, 14),
        Card = Color3.fromRGB(20, 18, 23),
        CardHover = Color3.fromRGB(30, 24, 30),
        Input = Color3.fromRGB(15, 14, 18),
        Border = Color3.fromRGB(96, 46, 54),
        Text = Color3.fromRGB(246, 244, 242),
        SubText = Color3.fromRGB(168, 160, 162),
        Accent = Color3.fromRGB(235, 76, 86),
        Accent2 = Color3.fromRGB(72, 192, 128),
        Success = Color3.fromRGB(74, 202, 132),
        Warn = Color3.fromRGB(246, 202, 92),
        Danger = Color3.fromRGB(245, 92, 92),
        Snow = true,
        DefaultWallpaper = "Christmas Snow"
    },
    ["Velych Dark"] = {
        Name = "Velych Dark",
        Bg = Color3.fromRGB(12, 13, 18),
        Sidebar = Color3.fromRGB(9, 10, 14),
        Card = Color3.fromRGB(19, 21, 28),
        CardHover = Color3.fromRGB(27, 30, 40),
        Input = Color3.fromRGB(14, 15, 21),
        Border = Color3.fromRGB(58, 64, 84),
        Text = Color3.fromRGB(242, 244, 250),
        SubText = Color3.fromRGB(148, 154, 172),
        Accent = Color3.fromRGB(92, 172, 255),
        Accent2 = Color3.fromRGB(128, 106, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        DefaultWallpaper = "TempoHub Banner"
    },
    ["Crimson Flame"] = {
        Name = "Crimson Flame",
        Bg = Color3.fromRGB(16, 11, 12),
        Sidebar = Color3.fromRGB(12, 8, 9),
        Card = Color3.fromRGB(26, 18, 19),
        CardHover = Color3.fromRGB(36, 24, 26),
        Input = Color3.fromRGB(18, 13, 14),
        Border = Color3.fromRGB(110, 48, 42),
        Text = Color3.fromRGB(248, 242, 240),
        SubText = Color3.fromRGB(178, 158, 152),
        Accent = Color3.fromRGB(245, 108, 66),
        Accent2 = Color3.fromRGB(245, 184, 72),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(246, 194, 82),
        Danger = Color3.fromRGB(245, 82, 82),
        Snow = false,
        DefaultWallpaper = "Tanjiro Flame"
    },
    ["Obsidian Gold"] = {
        Name = "Obsidian Gold",
        Bg = Color3.fromRGB(13, 13, 15),
        Sidebar = Color3.fromRGB(10, 10, 12),
        Card = Color3.fromRGB(21, 21, 24),
        CardHover = Color3.fromRGB(31, 30, 34),
        Input = Color3.fromRGB(16, 16, 18),
        Border = Color3.fromRGB(82, 70, 48),
        Text = Color3.fromRGB(246, 244, 238),
        SubText = Color3.fromRGB(168, 162, 148),
        Accent = Color3.fromRGB(242, 194, 88),
        Accent2 = Color3.fromRGB(214, 154, 56),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(242, 194, 88),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        DefaultWallpaper = "TempoHub Banner"
    },
    ["Halloween"] = {
        Name = "Halloween",
        Bg = Color3.fromRGB(14, 10, 16),
        Sidebar = Color3.fromRGB(11, 8, 13),
        Card = Color3.fromRGB(22, 16, 26),
        CardHover = Color3.fromRGB(32, 22, 38),
        Input = Color3.fromRGB(17, 12, 20),
        Border = Color3.fromRGB(112, 58, 28),
        Text = Color3.fromRGB(248, 242, 238),
        SubText = Color3.fromRGB(178, 158, 172),
        Accent = Color3.fromRGB(255, 132, 42),
        Accent2 = Color3.fromRGB(168, 92, 246),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(255, 182, 66),
        Danger = Color3.fromRGB(245, 82, 82),
        Snow = false,
        DefaultEffect = "Brasas",
        DefaultWallpaper = "Tanjiro Flame"
    },
    ["Ano Novo"] = {
        Name = "Ano Novo",
        Bg = Color3.fromRGB(10, 12, 18),
        Sidebar = Color3.fromRGB(8, 10, 15),
        Card = Color3.fromRGB(18, 20, 28),
        CardHover = Color3.fromRGB(26, 28, 40),
        Input = Color3.fromRGB(13, 15, 22),
        Border = Color3.fromRGB(118, 96, 44),
        Text = Color3.fromRGB(250, 248, 240),
        SubText = Color3.fromRGB(178, 174, 158),
        Accent = Color3.fromRGB(250, 208, 72),
        Accent2 = Color3.fromRGB(92, 188, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(250, 208, 72),
        Danger = Color3.fromRGB(245, 88, 88),
        Snow = false,
        DefaultEffect = "Fogos",
        DefaultWallpaper = "TempoHub Banner"
    },
    ["Carnaval"] = {
        Name = "Carnaval",
        Bg = Color3.fromRGB(12, 10, 18),
        Sidebar = Color3.fromRGB(9, 8, 14),
        Card = Color3.fromRGB(20, 17, 30),
        CardHover = Color3.fromRGB(30, 24, 42),
        Input = Color3.fromRGB(15, 13, 22),
        Border = Color3.fromRGB(92, 58, 126),
        Text = Color3.fromRGB(248, 246, 252),
        SubText = Color3.fromRGB(172, 166, 192),
        Accent = Color3.fromRGB(245, 88, 178),
        Accent2 = Color3.fromRGB(64, 218, 168),
        Success = Color3.fromRGB(74, 212, 142),
        Warn = Color3.fromRGB(250, 206, 72),
        Danger = Color3.fromRGB(245, 88, 98),
        Snow = false,
        DefaultEffect = "Fogos",
        DefaultWallpaper = "TempoHub Banner"
    }
}

-- Wallpapers enviados pelo usuario (salvos em Assets/ no repositorio)
Themes.Wallpapers = {
    { name = "Christmas Snow", path = "Assets/wp_christmas_snow.jpg", desc = "Noite de Natal com neve" },
    { name = "TempoHub Banner", path = "Assets/wp_tempohub.jpg", desc = "Banner oficial TempoHub" },
    { name = "Tanjiro Flame", path = "Assets/wp_tanjiro.jpg", desc = "Chamas / Demon Slayer" },
    { name = "Natal Anime", path = "Assets/wp_anime_natal.jpg", desc = "Arte especial de Natal" },
    { name = "Jogo Atual (Live)", path = nil, desc = "Thumbnail oficial do jogo atual" },
    { name = "Minimalista", path = "NONE", desc = "Vidro escuro sem imagem" }
}

function Themes.getDefault()
    local m = tonumber(os.date("%m")) or 1
    local d = tonumber(os.date("%d")) or 1
    if (m == 12 and d >= 30) or (m == 1 and d <= 3) then
        return Themes.Presets["Ano Novo"]
    elseif m == 12 then
        return Themes.Presets["Natal (Christmas)"]
    elseif m == 10 then
        return Themes.Presets["Halloween"]
    elseif m == 2 then
        return Themes.Presets["Carnaval"]
    end
    return Themes.Presets["Velych Dark"]
end

return Themes
