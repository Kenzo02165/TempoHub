return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright & Visao Limpa", "Iluminacao uniforme nas ilhas", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Lobby", "Evita desconexao entre partidas", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost (Baixa Latencia)", "Remove particulas e sombras pesadas", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("BedWars", "Modo baixa latencia aplicado!", "ok")
    end)

    UI.addActionCard(page, "Reentrar no Servidor", "Reconecta rapidamente", "Rejoin >", function()
        mods:rejoin()
    end)
end
