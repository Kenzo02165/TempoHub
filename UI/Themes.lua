local Themes = {}

local VELYCH_NEON = {
    Name = "Velych Neon",
    Bg = Color3.fromRGB(13, 12, 24),
    Sidebar = Color3.fromRGB(16, 15, 30),
    Card = Color3.fromRGB(20, 19, 36),
    CardHover = Color3.fromRGB(28, 26, 50),
    Input = Color3.fromRGB(26, 25, 46),
    Border = Color3.fromRGB(58, 50, 96),
    Text = Color3.fromRGB(244, 245, 255),
    SubText = Color3.fromRGB(154, 158, 192),
    Accent = Color3.fromRGB(139, 92, 246),   -- #8B5CF6 Violeta real
    Accent2 = Color3.fromRGB(192, 132, 252), -- #C084FC Lavanda neon
    Success = Color3.fromRGB(52, 211, 153),
    Warn = Color3.fromRGB(250, 204, 21),
    Danger = Color3.fromRGB(248, 113, 113),
    IsLight = false,
    Snow = false,
    DefaultEffect = "Off",
    DefaultWallpaper = "Minimalista"
}

local WHITE_FROST = {
    Name = "White Frost",
    Bg = Color3.fromRGB(243, 246, 251),
    Sidebar = Color3.fromRGB(233, 239, 248),
    Card = Color3.fromRGB(255, 255, 255),
    CardHover = Color3.fromRGB(248, 250, 255),
    Input = Color3.fromRGB(255, 255, 255),
    Border = Color3.fromRGB(203, 213, 225),
    Text = Color3.fromRGB(9, 9, 11),
    SubText = Color3.fromRGB(82, 82, 91),
    Accent = Color3.fromRGB(139, 25, 255),
    Accent2 = Color3.fromRGB(37, 99, 235),
    Success = Color3.fromRGB(16, 185, 129),
    Warn = Color3.fromRGB(217, 119, 6),
    Danger = Color3.fromRGB(225, 29, 72),
    IsLight = true,
    Snow = false,
    DefaultEffect = "NeonOrbs",
    DefaultWallpaper = "Minimalista"
}

local NATAL = {
    Name = "Natal (Christmas)",
    Bg = Color3.fromRGB(10, 11, 16),
    Sidebar = Color3.fromRGB(8, 9, 14),
    Card = Color3.fromRGB(18, 19, 27),
    CardHover = Color3.fromRGB(27, 25, 36),
    Input = Color3.fromRGB(13, 14, 21),
    Border = Color3.fromRGB(110, 46, 60),
    Text = Color3.fromRGB(246, 248, 252),
    SubText = Color3.fromRGB(160, 166, 184),
    Accent = Color3.fromRGB(242, 78, 94),
    Accent2 = Color3.fromRGB(70, 212, 142),
    Success = Color3.fromRGB(70, 212, 142),
    Warn = Color3.fromRGB(250, 204, 88),
    Danger = Color3.fromRGB(246, 86, 98),
    Snow = true,
    DefaultEffect = "Neve",
    DefaultWallpaper = "Christmas Snow"
}

local DARK = {
    Name = "Velych Dark",
    Bg = Color3.fromRGB(9, 11, 17),
    Sidebar = Color3.fromRGB(7, 9, 14),
    Card = Color3.fromRGB(16, 19, 29),
    CardHover = Color3.fromRGB(24, 29, 44),
    Input = Color3.fromRGB(12, 14, 22),
    Border = Color3.fromRGB(58, 72, 108),
    Text = Color3.fromRGB(244, 247, 255),
    SubText = Color3.fromRGB(148, 158, 184),
    Accent = Color3.fromRGB(98, 168, 255),
    Accent2 = Color3.fromRGB(138, 112, 255),
    Success = Color3.fromRGB(72, 214, 146),
    Warn = Color3.fromRGB(248, 196, 86),
    Danger = Color3.fromRGB(244, 86, 102),
    Snow = false,
    DefaultEffect = "Estrelas",
    DefaultWallpaper = "TempoHub Banner"
}

local CRIMSON = {
    Name = "Crimson Flame",
    Bg = Color3.fromRGB(13, 9, 12),
    Sidebar = Color3.fromRGB(10, 7, 9),
    Card = Color3.fromRGB(23, 16, 20),
    CardHover = Color3.fromRGB(34, 22, 28),
    Input = Color3.fromRGB(16, 11, 14),
    Border = Color3.fromRGB(132, 56, 46),
    Text = Color3.fromRGB(250, 244, 242),
    SubText = Color3.fromRGB(182, 158, 154),
    Accent = Color3.fromRGB(255, 106, 61),
    Accent2 = Color3.fromRGB(252, 188, 74),
    Success = Color3.fromRGB(72, 214, 146),
    Warn = Color3.fromRGB(252, 196, 82),
    Danger = Color3.fromRGB(246, 82, 86),
    Snow = false,
    DefaultEffect = "Brasas",
    DefaultWallpaper = "Tanjiro Flame"
}

local GOLD = {
    Name = "Obsidian Gold",
    Bg = Color3.fromRGB(11, 11, 15),
    Sidebar = Color3.fromRGB(8, 8, 12),
    Card = Color3.fromRGB(20, 20, 26),
    CardHover = Color3.fromRGB(30, 28, 36),
    Input = Color3.fromRGB(14, 14, 19),
    Border = Color3.fromRGB(112, 92, 52),
    Text = Color3.fromRGB(248, 246, 240),
    SubText = Color3.fromRGB(174, 166, 148),
    Accent = Color3.fromRGB(245, 196, 81),
    Accent2 = Color3.fromRGB(218, 158, 56),
    Success = Color3.fromRGB(72, 214, 146),
    Warn = Color3.fromRGB(245, 196, 81),
    Danger = Color3.fromRGB(244, 86, 102),
    Snow = false,
    DefaultEffect = "Estrelas",
    DefaultWallpaper = "TempoHub Banner"
}

local VIOLET = {
    Name = "Cyber Violet",
    Bg = Color3.fromRGB(10, 9, 18),
    Sidebar = Color3.fromRGB(8, 7, 14),
    Card = Color3.fromRGB(18, 16, 32),
    CardHover = Color3.fromRGB(28, 24, 48),
    Input = Color3.fromRGB(13, 12, 24),
    Border = Color3.fromRGB(94, 66, 150),
    Text = Color3.fromRGB(246, 244, 255),
    SubText = Color3.fromRGB(164, 156, 196),
    Accent = Color3.fromRGB(168, 107, 255),
    Accent2 = Color3.fromRGB(88, 204, 255),
    Success = Color3.fromRGB(72, 214, 146),
    Warn = Color3.fromRGB(250, 202, 86),
    Danger = Color3.fromRGB(246, 86, 108),
    Snow = false,
    DefaultEffect = "Estrelas",
    DefaultWallpaper = "TempoHub Banner"
}

Themes.Presets = {
    ["Velych Neon"] = VELYCH_NEON,
    ["White Frost"] = WHITE_FROST,
    ["Velych Dark"] = DARK,
    ["Cyber Violet"] = VIOLET,
    ["Obsidian Gold"] = GOLD,
    ["Crimson Flame"] = CRIMSON,
    ["Natal (Christmas)"] = NATAL,
    ["Halloween"] = {
        Name = "Halloween",
        Bg = Color3.fromRGB(13, 9, 16), Sidebar = Color3.fromRGB(10, 7, 13),
        Card = Color3.fromRGB(22, 16, 28), CardHover = Color3.fromRGB(32, 22, 40),
        Input = Color3.fromRGB(16, 11, 20), Border = Color3.fromRGB(122, 62, 32),
        Text = Color3.fromRGB(248, 242, 238), SubText = Color3.fromRGB(178, 158, 174),
        Accent = Color3.fromRGB(255, 132, 42), Accent2 = Color3.fromRGB(168, 92, 246),
        Success = Color3.fromRGB(72, 214, 146), Warn = Color3.fromRGB(255, 182, 66),
        Danger = Color3.fromRGB(245, 82, 82), Snow = false, DefaultEffect = "Brasas", DefaultWallpaper = "Tanjiro Flame"
    },
    ["Ano Novo"] = {
        Name = "Ano Novo",
        Bg = Color3.fromRGB(9, 11, 18), Sidebar = Color3.fromRGB(7, 9, 15),
        Card = Color3.fromRGB(17, 20, 30), CardHover = Color3.fromRGB(25, 29, 44),
        Input = Color3.fromRGB(12, 14, 22), Border = Color3.fromRGB(128, 104, 48),
        Text = Color3.fromRGB(250, 248, 240), SubText = Color3.fromRGB(178, 174, 158),
        Accent = Color3.fromRGB(250, 208, 72), Accent2 = Color3.fromRGB(92, 188, 255),
        Success = Color3.fromRGB(72, 214, 146), Warn = Color3.fromRGB(250, 208, 72),
        Danger = Color3.fromRGB(245, 88, 88), Snow = false, DefaultEffect = "Fogos", DefaultWallpaper = "TempoHub Banner"
    },
    ["Carnaval"] = {
        Name = "Carnaval",
        Bg = Color3.fromRGB(11, 9, 18), Sidebar = Color3.fromRGB(8, 7, 14),
        Card = Color3.fromRGB(20, 17, 32), CardHover = Color3.fromRGB(30, 24, 46),
        Input = Color3.fromRGB(14, 12, 23), Border = Color3.fromRGB(108, 62, 142),
        Text = Color3.fromRGB(248, 246, 252), SubText = Color3.fromRGB(172, 166, 194),
        Accent = Color3.fromRGB(245, 88, 178), Accent2 = Color3.fromRGB(64, 218, 168),
        Success = Color3.fromRGB(74, 212, 142), Warn = Color3.fromRGB(250, 206, 72),
        Danger = Color3.fromRGB(245, 88, 98), Snow = false, DefaultEffect = "Fogos", DefaultWallpaper = "TempoHub Banner"
    }
}

Themes.Order = {
    "Velych Neon",
    "White Frost",
    "Velych Dark",
    "Cyber Violet",
    "Obsidian Gold",
    "Crimson Flame",
    "Natal (Christmas)",
    "Halloween",
    "Ano Novo",
    "Carnaval"
}

Themes.Wallpapers = {
    { name = "Minimalista", path = "NONE", desc = "Glassmorphism Velych sem imagem" },
    { name = "TempoHub Banner", path = "Assets/wp_tempohub.jpg", desc = "Banner oficial TempoHub" },
    { name = "Tanjiro Flame", path = "Assets/wp_tanjiro.jpg", desc = "Chamas / Demon Slayer" },
    { name = "Christmas Snow", path = "Assets/wp_christmas_snow.jpg", desc = "Noite de Natal com neve" },
    { name = "Natal Anime", path = "Assets/wp_anime_natal.jpg", desc = "Arte especial de Natal" },
    { name = "Jogo Atual (Live)", path = nil, desc = "Thumbnail oficial do jogo" }
}

function Themes.getDefault()
    return Themes.Presets["Velych Neon"]
end

return Themes