return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify
    local pcEsp = false

    UI.addToggle(page, "ESP de Computadores & Portas", "Destaca PCs e saidas do mapa atual", false, function(v)
        pcEsp = v
        mods:clearEsp("FTF")
        if v then
            task.spawn(function()
                while pcEsp and ctx.Alive() do
                    for _, d in ipairs(workspace:GetDescendants()) do
                        if d:IsA("Model") and d.Name == "ComputerTable" then
                            mods:addHighlight(d, Color3.fromRGB(72, 205, 255), "FTF")
                        elseif d:IsA("Model") and d.Name == "ExitDoor" then
                            mods:addHighlight(d, Color3.fromRGB(78, 225, 138), "FTF")
                        end
                    end
                    task.wait(2.0)
                end
            end)
        end
    end)

    UI.addToggle(page, "Fullbright (Mapas Escuros)", "Remove escuridao dos corredores", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Lobby", "Evita desconexao entre partidas", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost", "Melhora desempenho geral", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Flee the Facility", "FPS Boost aplicado!", "ok")
    end)

    table.insert(ctx.Cleanup, function()
        pcEsp = false
        mods:clearEsp("FTF")
    end)
end
