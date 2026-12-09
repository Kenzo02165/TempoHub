local Themes = {}

Themes.Presets = {
    ["Fluent Dark"] = {
        Name = "Fluent Dark",
        Bg = Color3.fromRGB(22, 22, 26),
        Sidebar = Color3.fromRGB(17, 17, 21),
        Card = Color3.fromRGB(32, 32, 39),
        CardHover = Color3.fromRGB(41, 41, 50),
        Input = Color3.fromRGB(25, 25, 31),
        Border = Color3.fromRGB(52, 52, 62),
        Text = Color3.fromRGB(242, 244, 248),
        SubText = Color3.fromRGB(152, 156, 168),
        Accent = Color3.fromRGB(96, 175, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        Banner = nil
    },
    ["Natal (Christmas)"] = {
        Name = "Natal (Christmas)",
        Bg = Color3.fromRGB(20, 16, 19),
        Sidebar = Color3.fromRGB(16, 22, 19),
        Card = Color3.fromRGB(34, 24, 28),
        CardHover = Color3.fromRGB(46, 30, 35),
        Input = Color3.fromRGB(26, 19, 22),
        Border = Color3.fromRGB(92, 42, 48),
        Text = Color3.fromRGB(248, 244, 240),
        SubText = Color3.fromRGB(186, 172, 168),
        Accent = Color3.fromRGB(235, 74, 84),
        Success = Color3.fromRGB(72, 196, 128),
        Warn = Color3.fromRGB(246, 202, 92),
        Danger = Color3.fromRGB(245, 92, 92),
        Snow = true,
        Banner = "Edicao Especial de Natal • Neve Ativa"
    },
    ["Midnight Violet"] = {
        Name = "Midnight Violet",
        Bg = Color3.fromRGB(19, 17, 27),
        Sidebar = Color3.fromRGB(15, 13, 22),
        Card = Color3.fromRGB(29, 26, 42),
        CardHover = Color3.fromRGB(38, 34, 54),
        Input = Color3.fromRGB(22, 20, 32),
        Border = Color3.fromRGB(58, 50, 82),
        Text = Color3.fromRGB(242, 240, 250),
        SubText = Color3.fromRGB(156, 150, 178),
        Accent = Color3.fromRGB(142, 112, 255),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        Banner = nil
    },
    ["Obsidian Gold"] = {
        Name = "Obsidian Gold",
        Bg = Color3.fromRGB(18, 18, 20),
        Sidebar = Color3.fromRGB(14, 14, 16),
        Card = Color3.fromRGB(28, 28, 31),
        CardHover = Color3.fromRGB(38, 37, 40),
        Input = Color3.fromRGB(22, 22, 24),
        Border = Color3.fromRGB(68, 60, 44),
        Text = Color3.fromRGB(246, 244, 238),
        SubText = Color3.fromRGB(168, 162, 148),
        Accent = Color3.fromRGB(242, 194, 88),
        Success = Color3.fromRGB(78, 205, 138),
        Warn = Color3.fromRGB(242, 194, 88),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        Banner = nil
    },
    ["Emerald Cyber"] = {
        Name = "Emerald Cyber",
        Bg = Color3.fromRGB(15, 21, 20),
        Sidebar = Color3.fromRGB(12, 17, 16),
        Card = Color3.fromRGB(22, 32, 30),
        CardHover = Color3.fromRGB(28, 42, 39),
        Input = Color3.fromRGB(18, 26, 24),
        Border = Color3.fromRGB(40, 68, 62),
        Text = Color3.fromRGB(238, 248, 245),
        SubText = Color3.fromRGB(142, 168, 160),
        Accent = Color3.fromRGB(68, 214, 152),
        Success = Color3.fromRGB(68, 214, 152),
        Warn = Color3.fromRGB(240, 185, 85),
        Danger = Color3.fromRGB(235, 85, 98),
        Snow = false,
        Banner = nil
    }
}

function Themes.getDefault()
    local m = tonumber(os.date("%m")) or 1
    if m == 12 then
        return Themes.Presets["Natal (Christmas)"]
    end
    return Themes.Presets["Fluent Dark"]
end

return Themes
