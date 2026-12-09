return function(ctx)
    local UI, page, mods, Util, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Util, ctx.Notify
    local noFall = false
    local conn

    UI.addToggle(page, "No Fall Damage (Anti-Queda)", "Zera velocidade vertical brusca ao cair", false, function(v)
        noFall = v
        if v and not conn then
            local lp = Util.Services.Players.LocalPlayer
            conn = Util.Services.RunService.Heartbeat:Connect(function()
                if not noFall then return end
                local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if hrp and hrp.AssemblyLinearVelocity.Y < -55 then
                    hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -20, hrp.AssemblyLinearVelocity.Z)
                end
            end)
            table.insert(ctx.Cleanup, function() if conn then conn:Disconnect() end end)
        end
    end)

    UI.addActionCard(page, "Teleporte: Lobby / Torre", "Vai para a plataforma alta de espera", "Ir >", function()
        mods:teleportTo(Vector3.new(-280, 180, 340))
    end)

    UI.addActionCard(page, "Verificar Desastre Atual", "Le o SurvivalTag no personagem", "Checar >", function()
        local lp = Util.Services.Players.LocalPlayer
        local tag = lp.Character and lp.Character:FindFirstChild("SurvivalTag")
        if tag and tag:IsA("StringValue") then
            notify("Desastre Atual", tag.Value, "warn")
        else
            notify("NDS", "Nenhum desastre ativo no momento.", "ok")
        end
    end)

    table.insert(ctx.Cleanup, function()
        noFall = false
    end)
end
