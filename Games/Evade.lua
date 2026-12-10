return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Fullbright (Mapas Escuros)", "Remove escuridao e neblina dos mapas", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK", "Evita desconexao no lobby", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost Competitivo", "Desativa efeitos pesados para maximo FPS", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Evade", "FPS Boost aplicado!", "ok")
    end)

    UI.addActionCard(page, "Trocar de Servidor (Server Hop)", "Entra em outro servidor publico", "Hop >", function()
        mods:serverHop()
    end)
end
