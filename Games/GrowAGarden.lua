return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Anti-AFK Colheita", "Impede desconexao enquanto o jardim cresce", true, function(v)
        mods.antiAfk = v
    end)

    UI.addToggle(page, "Fullbright & Dia Claro", "Remove escuridao noturna no jardim", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addSlider(page, "Velocidade de Caminhada", 16, 80, 24, 2, "", function(v)
        mods.walkSpeed = v
        mods.lockSpeed = (v > 16)
    end)

    UI.addActionCard(page, "FPS Boost (Jardins Grandes)", "Otimiza particulas de plantas e clima", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Grow a Garden", "FPS Boost aplicado!", "ok")
    end)

    UI.addActionCard(page, "Trocar para Servidor Vazio", "Encontra um servidor mais leve", "Hop >", function()
        mods:serverHop("low")
    end)
end
