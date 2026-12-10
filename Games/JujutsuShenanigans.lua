return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright Mapa", "Visao clara em toda a cidade", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK", "Evita desconexao por inatividade", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost (Efeitos de Dominio)", "Reduz lag durante expansoes e efeitos pesados", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Jujutsu Shenanigans", "FPS Boost aplicado!", "ok")
    end)

    UI.addActionCard(page, "Server Hop: Quase Vazio", "Busca outro servidor publico", "Hop >", function()
        mods:serverHop("low")
    end)
end
