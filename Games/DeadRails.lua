return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright (Deserto & Noite)", "Melhora visibilidade nos trilhos a noite", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Trem", "Mantem a sessao ativa durante viagens", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost (Sem Travamentos)", "Remove sombras pesadas do mapa", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Dead Rails", "FPS Boost aplicado!", "ok")
    end)

    UI.addActionCard(page, "Reentrar no Servidor", "Reconecta rapidamente", "Rejoin >", function()
        mods:rejoin()
    end)
end
