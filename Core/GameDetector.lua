return function(Util)
    local GameDetector = {}

    GameDetector.Catalog = {
        {
            id = "PIANO_GAME",
            name = "Piano Keyboard v1.1",
            placeId = 5499832445,
            category = "Musica",
            features = "Auto-Piano 61 teclas, Natal, Desenhos, Melancolicas, Listas e VP Sheets",
            isPiano = true
        },
        {
            id = "DOORS",
            name = "DOORS",
            placeId = 6516141723,
            category = "Terror",
            features = "Alerta de Entidades (Rush/Ambush/Eyes), ESP Chaves/Portas e Fullbright"
        },
        {
            id = "MM2",
            name = "Murder Mystery 2",
            placeId = 142823291,
            category = "Acao",
            features = "Role ESP (Murderer/Sheriff), ESP Moedas e Pegar Arma Caida"
        },
        {
            id = "BLOX_FRUITS",
            name = "Blox Fruits",
            placeId = 2753915549,
            category = "RPG",
            features = "ESP de Frutas, ESP de Baus e Pulo Infinito"
        },
        {
            id = "BROOKHAVEN",
            name = "Brookhaven RP",
            placeId = 4924922222,
            category = "Roleplay",
            features = "Teleportes rapidos (Praca, Banco, Hospital, Escola) e Velocidade"
        },
        {
            id = "BLADE_BALL",
            name = "Blade Ball",
            placeId = 13772394625,
            category = "Acao",
            features = "Radar de Bola (Distancia/Velocidade), Velocidade e FPS Boost"
        },
        {
            id = "ADOPT_ME",
            name = "Adopt Me!",
            placeId = 920587237,
            category = "Roleplay",
            features = "Teleportes (Centro, Hospital, Escola, Bercario) e Anti-AFK"
        },
        {
            id = "PRISON_LIFE",
            name = "Prison Life",
            placeId = 155615604,
            category = "Acao",
            features = "Teleportes (Armaria, Patio, Cidade, Telhado), ESP e Noclip"
        },
        {
            id = "NATURAL_DISASTER",
            name = "Natural Disaster Survival",
            placeId = 189707,
            category = "Sobrevivencia",
            features = "Anti-Queda, Alerta de Desastre Atual e Teleporte Torre"
        },
        {
            id = "TOWER_OF_HELL",
            name = "Tower of Hell",
            placeId = 1962086868,
            category = "Parkour",
            features = "Pulo Infinito, Teleporte Topo da Torre e Fullbright"
        },
        {
            id = "FISCH",
            name = "Fisch",
            placeId = 16732694052,
            category = "Aventura",
            features = "Teleportes de Ilhas (Moosewood/Roslit/Snowcap), Fullbright e FPS Boost"
        },
        {
            id = "PET_SIM_99",
            name = "Pet Simulator 99",
            placeId = 8737899170,
            category = "Simulador",
            features = "Anti-AFK, Otimizacao de FPS para Pets e Fullbright"
        },
        {
            id = "EVADE",
            name = "Evade",
            placeId = 9872472334,
            category = "Sobrevivencia",
            features = "Fullbright para mapas escuros, FPS Boost e Server Hop"
        },
        {
            id = "BEDWARS",
            name = "BedWars",
            placeId = 6872265039,
            category = "Arena",
            features = "Modo Baixa Latencia (FPS Boost), Fullbright e Anti-AFK"
        },
        {
            id = "GROW_A_GARDEN",
            name = "Grow a Garden",
            placeId = 126884695634066,
            category = "Simulador",
            features = "Anti-AFK Colheita, Velocidade, Fullbright e FPS Boost"
        },
        {
            id = "NIGHTS_FOREST",
            name = "99 Nights in the Forest",
            placeId = 79546208627805,
            category = "Terror",
            features = "Visao Noturna (Fullbright), Anti-AFK e FPS Boost Floresta"
        },
        {
            id = "DEAD_RAILS",
            name = "Dead Rails",
            placeId = 116495829188952,
            category = "Sobrevivencia",
            features = "Fullbright Deserto/Noite, Anti-AFK Trem e FPS Boost"
        },
        {
            id = "ANIME_VANGUARDS",
            name = "Anime Vanguards",
            placeId = 16146832113,
            category = "Tower Defense",
            features = "Anti-AFK Waves, FPS Boost de Skills e Fullbright"
        },
        {
            id = "RIVALS",
            name = "Rivals",
            placeId = 17625359962,
            category = "Arena",
            features = "FPS Boost Competitivo, Fullbright Arena e Server Hop"
        },
        {
            id = "DRESS_TO_IMPRESS",
            name = "Dress to Impress",
            placeId = 15101393044,
            category = "Roleplay",
            features = "Velocidade Passarela, Fullbright Estudio, Anti-AFK e FPS Boost"
        },
        {
            id = "STRONGEST_BG",
            name = "The Strongest Battlegrounds",
            placeId = 10449761463,
            category = "Acao",
            features = "FPS Boost Competitivo, Fullbright Arena e Server Hop Vazio"
        },
        {
            id = "JUJUTSU_SHEN",
            name = "Jujutsu Shenanigans",
            placeId = 9391468976,
            category = "Acao",
            features = "FPS Boost de Dominio, Fullbright Mapa e Server Hop"
        },
        {
            id = "FLEE_FACILITY",
            name = "Flee the Facility",
            placeId = 893973440,
            category = "Terror",
            features = "ESP de Computadores/Portas, Fullbright e FPS Boost"
        }
    }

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
            id = "BLADE_BALL",
            modulePath = "Games/BladeBall.lua",
            tabName = "Blade Ball",
            badge = "Blade Ball • Arena",
            placeIds = { [13772394625] = true, [14915220621] = true },
            gameIds = { [4777817887] = true }
        },
        {
            id = "ADOPT_ME",
            modulePath = "Games/AdoptMe.lua",
            tabName = "Adopt Me",
            badge = "Adopt Me! • Cidade",
            placeIds = { [920587237] = true },
            gameIds = { [383310974] = true }
        },
        {
            id = "PRISON_LIFE",
            modulePath = "Games/PrisonLife.lua",
            tabName = "Prison Life",
            badge = "Prison Life • Acao",
            placeIds = { [155615604] = true },
            gameIds = { [73885730] = true }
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
            id = "FISCH",
            modulePath = "Games/Fisch.lua",
            tabName = "Fisch",
            badge = "Fisch • Ilhas & Pesca",
            placeIds = { [16732694052] = true },
            gameIds = { [5750914919] = true }
        },
        {
            id = "PET_SIM_99",
            modulePath = "Games/PetSim99.lua",
            tabName = "Pet Sim 99",
            badge = "Pet Simulator 99 • QoL",
            placeIds = { [8737899170] = true },
            gameIds = { [3317771874] = true }
        },
        {
            id = "EVADE",
            modulePath = "Games/Evade.lua",
            tabName = "Evade",
            badge = "Evade • Sobrevivencia",
            placeIds = { [9872472334] = true },
            gameIds = { [3647333358] = true }
        },
        {
            id = "BEDWARS",
            modulePath = "Games/BedWars.lua",
            tabName = "BedWars",
            badge = "BedWars • Arena",
            placeIds = { [6872265039] = true, [8560631822] = true },
            gameIds = { [2619619496] = true }
        },
        {
            id = "GROW_A_GARDEN",
            modulePath = "Games/GrowAGarden.lua",
            tabName = "Grow a Garden",
            badge = "Grow a Garden • Jardim",
            placeIds = { [126884695634066] = true },
            gameIds = { [7436755782] = true }
        },
        {
            id = "NIGHTS_FOREST",
            modulePath = "Games/NightsForest.lua",
            tabName = "99 Nights",
            badge = "99 Nights • Floresta",
            placeIds = { [79546208627805] = true },
            gameIds = { [7326934954] = true }
        },
        {
            id = "DEAD_RAILS",
            modulePath = "Games/DeadRails.lua",
            tabName = "Dead Rails",
            badge = "Dead Rails • Trilhos",
            placeIds = { [116495829188952] = true },
            gameIds = { [7018190066] = true }
        },
        {
            id = "ANIME_VANGUARDS",
            modulePath = "Games/AnimeVanguards.lua",
            tabName = "Anime Vanguards",
            badge = "Anime Vanguards • TD",
            placeIds = { [16146832113] = true },
            gameIds = { [5578556129] = true }
        },
        {
            id = "RIVALS",
            modulePath = "Games/Rivals.lua",
            tabName = "Rivals",
            badge = "Rivals • Arena",
            placeIds = { [17625359962] = true },
            gameIds = { [6035872082] = true }
        },
        {
            id = "DRESS_TO_IMPRESS",
            modulePath = "Games/DressToImpress.lua",
            tabName = "Dress to Impress",
            badge = "DTI • Passarela",
            placeIds = { [15101393044] = true },
            gameIds = { [5203828273] = true }
        },
        {
            id = "STRONGEST_BG",
            modulePath = "Games/StrongestBG.lua",
            tabName = "Strongest BG",
            badge = "TSB • Arena",
            placeIds = { [10449761463] = true },
            gameIds = { [3808081382] = true }
        },
        {
            id = "JUJUTSU_SHEN",
            modulePath = "Games/JujutsuShenanigans.lua",
            tabName = "Jujutsu Shen.",
            badge = "JJS • Combate",
            placeIds = { [9391468976] = true },
            gameIds = { [3508322461] = true }
        },
        {
            id = "FLEE_FACILITY",
            modulePath = "Games/FleeFacility.lua",
            tabName = "Flee Facility",
            badge = "FTF • Sobrevivencia",
            placeIds = { [893973440] = true },
            gameIds = { [372226183] = true }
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
                    gameId = gameId,
                    isPiano = (p.id == "PIANO_GAME")
                }
            end
        end

        local lower = gameName:lower()
        local isPiano = lower:find("piano", 1, true) or lower:find("talent", 1, true) or lower:find("midi", 1, true)
        local isClickerSim = lower:find("click", 1, true)
            or lower:find("clicker", 1, true)
            or lower:find("clicador", 1, true)
            or lower:find("simulator", 1, true)
            or lower:find("simulador", 1, true)
            or lower:find("anime", 1, true)
            or lower:find("evo", 1, true)
            or lower:find("punch", 1, true)
            or lower:find("fighting", 1, true)
            or lower:find("sorcerer", 1, true)
            or lower:find("feiticeiro", 1, true)
            or lower:find("tap", 1, true)

        if Util.Services.Players and Util.Services.Players.LocalPlayer then
            pcall(function()
                local pg = Util.Services.Players.LocalPlayer:FindFirstChild("PlayerGui")
                if pg then
                    for _, d in ipairs(pg:GetDescendants()) do
                        local dn = d.Name:lower()
                        if dn:find("piano", 1, true) then
                            isPiano = true
                            break
                        end
                        if (d:IsA("TextLabel") or d:IsA("TextButton")) then
                            local txt = d.Text:lower()
                            if txt:find("clicador", 1, true) or txt:find("exp", 1, true) or txt:find("rebirth", 1, true) or txt:find("auto click", 1, true) then
                                isClickerSim = true
                            end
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
                gameId = gameId,
                isPiano = true
            }
        end

        if isClickerSim then
            return {
                profile = "CLICKER_SIM",
                modulePath = "Games/ClickerSimulator.lua",
                tabName = "Farm & Clicker",
                badge = "Clicker / Simulator Detectado",
                gameName = gameName,
                placeId = placeId,
                gameId = gameId,
                isPiano = false
            }
        end

        return {
            profile = "UNIVERSAL",
            modulePath = "Games/ClickerSimulator.lua",
            tabName = "Jogo Atual",
            badge = "Modo Universal",
            gameName = gameName,
            placeId = placeId,
            gameId = gameId,
            isPiano = false
        }
    end

    return GameDetector
end
