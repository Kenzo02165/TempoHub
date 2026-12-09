return function(ctx)
    local UI, page, mods = ctx.UI, ctx.Page, ctx.Universal

    UI.addActionCard(page, "Teleporte: Centro da Ilha", "Move para a praca principal de Adopt Me", "Ir >", function()
        mods:teleportTo(Vector3.new(-250, 32, -1720))
    end)
    UI.addActionCard(page, "Teleporte: Bercario (Nursery)", "Vai direto para a entrada do bercario", "Ir >", function()
        mods:teleportTo(Vector3.new(-255, 32, -1480))
    end)
    UI.addActionCard(page, "Teleporte: Parque / Playground", "Move para a area do playground", "Ir >", function()
        mods:teleportTo(Vector3.new(-390, 32, -1760))
    end)
    UI.addSlider(page, "Velocidade de Caminhada", 16, 90, 16, 2, "", function(v)
        mods.walkSpeed = v
        mods.lockSpeed = (v > 16)
    end)
end
