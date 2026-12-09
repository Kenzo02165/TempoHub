return function(Util)
    local GameDetector = {}

    local PROFILES = {
        {
            id = "DOORS",
            modulePath = "Games/Doors.lua",
            tabName = "Doors",
            badge = "DOORS • Sobrevivencia",
            placeIds = { [6516141723] = true, [6839171747] = true },
            gameIds = { [2440500124] = true }
        },
        {
            id = "MM2",
            modulePath = "Games/MM2.lua",
            tabName = "Murder Mystery 2",
            badge = "MM2 • Papeis & ESP",
            placeIds = { [142823291] = true },
            gameIds = { [66654135] = true }
        },
        {
            id = "BLOX_FRUITS",
            modulePath = "Games/BloxFruits.lua",
            tabName = "Blox Fruits",
            badge = "Blox Fruits • Frutas & Baus",
            placeIds = { [2753915549] = true, [4442272183] = true, [7449423635] = true },
            gameIds = { [994732206] = true }
        },
        {
            id = "BROOKHAVEN",
            modulePath = "Games/Brookhaven.lua",
            tabName = "Brookhaven",
            badge = "Brookhaven RP • Cidade",
            placeIds = { [4924922222] = true },
            gameIds = { [1685831367] = true }
        },
        {
            id = "NATURAL_DISASTER",
            modulePath = "Games/NaturalDisaster.lua",
            tabName = "Natural Disaster",
            badge = "NDS • Sobrevivencia",
            placeIds = { [189707] = true },
            gameIds = { [65241] = true }
        },
        {
            id = "TOWER_OF_HELL",
            modulePath = "Games/TowerOfHell.lua",
            tabName = "Tower of Hell",
            badge = "Tower of Hell • Parkour",
            placeIds = { [1962086868] = true, [3582763398] = true },
            gameIds = { [703124385] = true }
        },
        {
            id = "PIANO_GAME",
            modulePath = "Games/PianoStudio.lua",
            tabName = "Piano Studio",
            badge = "Jogo de Piano Detectado",
            placeIds = { [5499832445] = true, [1586272220] = true, [4490140733] = true, [5508420829] = true },
            gameIds = {}
        }
    }

    function GameDetector.detect()
        local placeId = game.PlaceId
        local gameId = game.GameId
        local gameName = "Roblox Experience"

        if Util.Services.MarketplaceService and placeId and placeId > 0 then
            local ok, info = pcall(function()
                return Util.Services.MarketplaceService:GetProductInfo(placeId)
            end)
            if ok and info and info.Name then
                gameName = info.Name
            end
        end

        for _, p in ipairs(PROFILES) do
            if p.placeIds[placeId] or p.gameIds[gameId] then
                return {
                    profile = p.id,
                    modulePath = p.modulePath,
                    tabName = p.tabName,
                    badge = p.badge,
                    gameName = gameName,
                    placeId = placeId,
                    gameId = gameId
                }
            end
        end

        local lower = gameName:lower()
        local isPiano = lower:find("piano", 1, true) or lower:find("talent", 1, true) or lower:find("midi", 1, true)
        if not isPiano and Util.Services.Players and Util.Services.Players.LocalPlayer then
            pcall(function()
                local pg = Util.Services.Players.LocalPlayer:FindFirstChild("PlayerGui")
                if pg then
                    for _, d in ipairs(pg:GetDescendants()) do
                        if d.Name:lower():find("piano", 1, true) then
                            isPiano = true
                            break
                        end
                    end
                end
            end)
        end

        if isPiano then
            return {
                profile = "PIANO_GAME",
                modulePath = "Games/PianoStudio.lua",
                tabName = "Piano Studio",
                badge = "Piano Detectado",
                gameName = gameName,
                placeId = placeId,
                gameId = gameId
            }
        end

        return {
            profile = "UNIVERSAL",
            modulePath = nil,
            tabName = "Jogo Atual",
            badge = "Modo Universal",
            gameName = gameName,
            placeId = placeId,
            gameId = gameId
        }
    end

    return GameDetector
end
