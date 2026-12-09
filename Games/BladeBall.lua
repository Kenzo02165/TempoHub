return function(ctx)
    local UI, page, mods, Util, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Util, ctx.Notify
    local ballEsp = false

    UI.addToggle(page, "ESP & Radar da Bola", "Destaca a bola na arena para acompanhar melhor a trajetoria", false, function(v)
        ballEsp = v
        mods:clearEsp("BB_BALL")
        if v then
            task.spawn(function()
                while ballEsp and ctx.Alive() do
                    local balls = workspace:FindFirstChild("Balls")
                    if balls then
                        for _, b in ipairs(balls:GetChildren()) do
                            mods:addHighlight(b, Color3.fromRGB(235, 75, 90), "BB_BALL")
                        end
                    end
                    task.wait(0.35)
                end
            end)
        end
    end)

    UI.addSlider(page, "Velocidade na Arena", 16, 85, 16, 1, "", function(v)
        mods.walkSpeed = v
        mods.lockSpeed = (v > 16)
    end)

    UI.addActionCard(page, "FPS Boost para Arena", "Desativa particulas e sombras para reduzir lag", "Aplicar >", function()
        mods:applyFpsBoost()
    end)

    table.insert(ctx.Cleanup, function()
        ballEsp = false
        mods:clearEsp("BB_BALL")
    end)
end
