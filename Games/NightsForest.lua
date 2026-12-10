return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright (Visao Noturna)", "Remove escuridao e neblina da floresta", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Acampamento", "Evita desconexao durante noites longas", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost Floresta", "Reduz sombras e particulas para mais FPS", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("99 Nights", "Modo leve aplicado!", "ok")
    end)

    UI.addActionCard(page, "Reentrar no Servidor", "Reconecta rapidamente na instancia", "Rejoin >", function()
        mods:rejoin()
    end)
end
