return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright Arena", "Iluminacao uniforme sem sombras escuras", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Lobby", "Evita desconexao entre partidas", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost Competitivo", "Desativa particulas e sombras para maximo FPS", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Rivals", "Modo alto FPS aplicado!", "ok")
    end)

    UI.addActionCard(page, "Trocar de Servidor", "Entra em outro servidor publico", "Hop >", function()
        mods:serverHop("low")
    end)
end
