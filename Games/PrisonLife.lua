return function(ctx)
    local UI, page, mods = ctx.UI, ctx.Page, ctx.Universal

    UI.addActionCard(page, "Teleporte: Armaria (Guardas)", "Move direto para a sala de armas", "Ir >", function()
        mods:teleportTo(Vector3.new(825, 100, 2260))
    end)
    UI.addActionCard(page, "Teleporte: Patio da Prisao", "Move para o patio central", "Ir >", function()
        mods:teleportTo(Vector3.new(785, 98, 2450))
    end)
    UI.addActionCard(page, "Teleporte: Base dos Criminosos", "Vai direto para o galpao fora da prisao", "Ir >", function()
        mods:teleportTo(Vector3.new(-920, 95, 2130))
    end)
    UI.addToggle(page, "Noclip", "Atravessa portoes e celas da prisao", false, function(v)
        mods.noclip = v
    end)
    UI.addToggle(page, "ESP de Jogadores", "Destaca guardas e prisioneiros", false, function(v)
        mods:setPlayerEsp(v)
    end)
end
