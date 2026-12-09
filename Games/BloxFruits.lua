return function(ctx)
    local UI, page, mods = ctx.UI, ctx.Page, ctx.Universal
    local fruitEsp = false
    local chestEsp = false

    UI.addToggle(page, "ESP & Alerta de Frutas", "Destaca frutas spawnadas no mapa", false, function(v)
        fruitEsp = v
        mods:clearEsp("BF_FRUIT")
        if v then
            task.spawn(function()
                while fruitEsp and ctx.Alive() do
                    for _, obj in ipairs(workspace:GetChildren()) do
                        if obj.Name:find("Fruit", 1, true) then
                            mods:addHighlight(obj, Color3.fromRGB(190, 105, 255), "BF_FRUIT")
                        end
                    end
                    task.wait(2.0)
                end
            end)
        end
    end)

    UI.addToggle(page, "ESP de Baus", "Destaca Chest1, Chest2 e Chest3", false, function(v)
        chestEsp = v
        mods:clearEsp("BF_CHEST")
        if v then
            task.spawn(function()
                while chestEsp and ctx.Alive() do
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") and (obj.Name == "Chest1" or obj.Name == "Chest2" or obj.Name == "Chest3") then
                            mods:addHighlight(obj, Color3.fromRGB(245, 194, 92), "BF_CHEST")
                        end
                    end
                    task.wait(2.5)
                end
            end)
        end
    end)

    UI.addToggle(page, "Pulo Infinito", "Escaladas e locomocao rapida", false, function(v)
        mods.infJump = v
    end)

    table.insert(ctx.Cleanup, function()
        fruitEsp = false
        chestEsp = false
        mods:clearEsp("BF_FRUIT")
        mods:clearEsp("BF_CHEST")
    end)
end
