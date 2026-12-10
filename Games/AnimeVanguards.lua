return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify

    UI.addToggle(page, "Anti-AFK Waves / Lobby", "Mantem a conta ativa em partidas infinitas", true, function(v)
        mods.antiAfk = v
    end)

    UI.addToggle(page, "Fullbright", "Iluminacao limpa nos mapas de defesa", false, function(v)
        mods:setFullbright(v)
    end)

    UI.addActionCard(page, "FPS Boost (Efeitos de Skills)", "Reduz particulas de habilidades em waves altas", "Otimizar >", function()
        mods:applyFpsBoost()
        notify("Anime Vanguards", "Otimizacao de FPS aplicada!", "ok")
    end)

    UI.addActionCard(page, "Reentrar no Servidor", "Reconecta rapidamente", "Rejoin >", function()
        mods:rejoin()
    end)
end
