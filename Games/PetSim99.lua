return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Anti-AFK Farm", "Mantem a sessao ativa sem desconectar", true, function(v)
        mods.antiAfk = v
    end)

    UI.addToggle(page, "Fullbright", "Iluminacao limpa em todas as areas", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addActionCard(page, "FPS Boost (Reduzir Lag de Pets)", "Otimiza graficos para sessoes longas", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Pet Sim 99", "Otimizacao de FPS aplicada!", "ok")
    end)

    UI.addActionCard(page, "Reentrar no Servidor", "Reconecta no mesmo servidor rapidamente", "Rejoin >", function()
        mods:rejoin()
    end)
end
