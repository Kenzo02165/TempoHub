return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright Arena", "Remove sombras escuras do mapa", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK", "Mantem a sessao ativa", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost Competitivo", "Desativa particulas pesadas de golpes para mais FPS", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Strongest BG", "Modo alto FPS aplicado!", "ok")
    end)

    UI.addActionCard(page, "Server Hop: Quase Vazio", "Entra em um servidor mais tranquilo para treinar", "Hop >", function()
        mods:serverHop("low")
    end)
end
