return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addActionCard(page, "Teleporte: Moosewood (Ilha Inicial)", "Vai para a ilha principal de pesca", "TP >", function()
        mods:teleportTo(Vector3.new(383, 135, 244))
        notify("Fisch", "Teleportado para Moosewood.", "ok")
    end)

    UI.addActionCard(page, "Teleporte: Roslit Bay", "Vai para a baia de Roslit", "TP >", function()
        mods:teleportTo(Vector3.new(-1476, 134, 672))
        notify("Fisch", "Teleportado para Roslit Bay.", "ok")
    end)

    UI.addActionCard(page, "Teleporte: Snowcap Island", "Vai para a ilha de neve", "TP >", function()
        mods:teleportTo(Vector3.new(2648, 142, 2521))
        notify("Fisch", "Teleportado para Snowcap Island.", "ok")
    end)

    UI.addToggle(page, "Fullbright & Agua Clara", "Melhora visibilidade noturna e neblina", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Pesca", "Impede desconexao por inatividade", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost (Modo Leve)", "Reduz particulas e sombras para mais FPS", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Fisch", "Modo leve aplicado!", "ok")
    end)
end
