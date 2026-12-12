-- VELYCH // Modulo Universal Limpo para Jogos sem Perfil Especifico
return function(ctx)
    local UI, page, mods, Util = ctx.UI, ctx.Page, ctx.Universal, ctx.Util

    UI.addSection(page, "Ambiente Detectado: " .. tostring(ctx.Detected and ctx.Detected.gameName or "Roblox"))

    UI.addToggle(page, "Interacao Instantanea (Sem Segurar E)", "Remove cooldown de ProximityPrompts neste jogo", mods.instantInteract, function(v)
        mods:setInstantInteract(v)
    end)

    UI.addToggle(page, "Fullbright (Claridade Total)", "Ilumina ambientes escuros preservando restauracao", mods.fullbright, function(v)
        mods:setFullbright(v)
    end)

    UI.addToggle(page, "Nao Ficar Cansado (Auto-Sprint)", "Mantem velocidade minima e stamina local", mods.autoSprint, function(v)
        mods:setAutoSprint(v)
    end)

    UI.addToggle(page, "Anti-AFK Inteligente", "Evita desconexao por ociosidade (20 min)", mods.antiAfk, function(v)
        mods.antiAfk = v
    end)

    UI.addActionCard(page, "FPS Boost Instantaneo", "Reduz sombras e particulas para mais fluidez", "Aplicar >", function()
        mods:applyFpsBoost()
    end)

    UI.addActionCard(page, "Trocar para Servidor Mais Vazio", "Busca instancia com menos jogadores online", "Server Hop >", function()
        mods:serverHop("low")
    end)
end