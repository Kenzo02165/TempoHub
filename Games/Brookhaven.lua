return function(ctx)
    local UI, page, mods = ctx.UI, ctx.Page, ctx.Universal

    UI.addActionCard(page, "Teleporte: Praca Central", "Move para o centro de Brookhaven", "Ir >", function()
        mods:teleportTo(Vector3.new(-35, 20, -25))
    end)
    UI.addActionCard(page, "Teleporte: Banco", "Move para a entrada/cofre do banco", "Ir >", function()
        mods:teleportTo(Vector3.new(-3, 25, 224))
    end)
    UI.addActionCard(page, "Teleporte: Hospital", "Move para o hospital da cidade", "Ir >", function()
        mods:teleportTo(Vector3.new(-285, 25, 118))
    end)
    UI.addActionCard(page, "Teleporte: Escola", "Move para a escola", "Ir >", function()
        mods:teleportTo(Vector3.new(-295, 25, 210))
    end)

    UI.addSlider(page, "Velocidade em Brookhaven", 16, 120, 16, 2, "", function(v)
        mods.walkSpeed = v
        mods.lockSpeed = (v > 16)
    end)
end
