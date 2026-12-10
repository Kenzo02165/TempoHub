return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addSlider(page, "Velocidade na Loja / Passarela", 16, 70, 26, 2, "", function(v)
        mods.walkSpeed = v
        mods.lockSpeed = (v > 16)
    end)

    UI.addToggle(page, "Fullbright Estudio", "Iluminacao limpa para montar looks", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Anti-AFK Desfile", "Evita desconexao entre rodadas", true, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost Passarela", "Reduz sombras e particulas para rodar liso", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Dress to Impress", "FPS Boost aplicado!", "ok")
    end)
end
