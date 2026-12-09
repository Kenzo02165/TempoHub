return function(ctx)
    local UI, page, mods, Util, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Util, ctx.Notify

    UI.addToggle(page, "Pulo Infinito (Parkour)", "Permite pular no ar durante a torre", false, function(v)
        mods.infJump = v
    end)

    UI.addActionCard(page, "Teleporte: Topo da Torre", "Tenta localizar a porta/plataforma final", "Topo >", function()
        local lp = Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local tower = workspace:FindFirstChild("tower")
        local finish = tower and (tower:FindFirstChild("finishes", true) or tower:FindFirstChild("Finish", true))
        if hrp and finish then
            local part = finish:IsA("BasePart") and finish or finish:FindFirstChildWhichIsA("BasePart", true)
            if part then
                hrp.CFrame = part.CFrame + Vector3.new(0, 4, 0)
                notify("Tower of Hell", "Teleportado para o final!", "ok")
                return
            end
        end
        notify("Tower of Hell", "Nao foi possivel localizar a chegada.", "warn")
    end)

    UI.addToggle(page, "Fullbright", "Ilumina torres escuras", false, function(v)
        mods:setFullbright(v)
    end)
end
