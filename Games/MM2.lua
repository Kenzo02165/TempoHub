return function(ctx)
    local UI, page, mods, Util = ctx.UI, ctx.Page, ctx.Universal, ctx.Util
    local roleEsp = false
    local coinEsp = false

    UI.addToggle(page, "Role ESP (Murderer / Sheriff / Arma)", "Vermelho = Murderer | Azul = Sheriff | Dourado = Arma no chao", false, function(v)
        roleEsp = v
        mods:clearEsp("MM2_ROLE")
        if v then
            local lp = Util.Services.Players.LocalPlayer
            task.spawn(function()
                while roleEsp and ctx.Alive() do
                    for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                        if plr ~= lp and plr.Character then
                            local bp = plr:FindFirstChild("Backpack")
                            local knife = (bp and bp:FindFirstChild("Knife")) or plr.Character:FindFirstChild("Knife")
                            local gun = (bp and bp:FindFirstChild("Gun")) or plr.Character:FindFirstChild("Gun")
                            local col = Color3.fromRGB(220, 224, 235)
                            if knife then col = Color3.fromRGB(235, 75, 90)
                            elseif gun then col = Color3.fromRGB(85, 170, 255) end
                            mods:addHighlight(plr.Character, col, "MM2_ROLE")
                        end
                    end
                    local drop = workspace:FindFirstChild("GunDrop", true)
                    if drop then mods:addHighlight(drop, Color3.fromRGB(246, 202, 85), "MM2_ROLE") end
                    task.wait(0.8)
                end
            end)
        end
    end)

    UI.addToggle(page, "ESP de Moedas", "Destaca moedas espalhadas pelo mapa atual", false, function(v)
        coinEsp = v
        mods:clearEsp("MM2_COIN")
        if v then
            task.spawn(function()
                while coinEsp and ctx.Alive() do
                    for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj.Name == "Coin_Server" and obj:IsA("BasePart") then
                            mods:addHighlight(obj, Color3.fromRGB(246, 202, 85), "MM2_COIN")
                        end
                    end
                    task.wait(2.0)
                end
            end)
        end
    end)

    UI.addActionCard(page, "Pegar Arma Caida (Teleporte)", "Vai ate GunDrop se o Sheriff morreu e volta", "Ir >", function()
        local drop = workspace:FindFirstChild("GunDrop", true)
        local lp = Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        if drop and drop:IsA("BasePart") and hrp then
            local old = hrp.CFrame
            hrp.CFrame = drop.CFrame + Vector3.new(0, 2, 0)
            task.delay(0.25, function()
                if hrp and hrp.Parent then hrp.CFrame = old end
            end)
        else
            ctx.Notify("MM2", "Nenhuma arma caida encontrada no mapa.", "warn")
        end
    end)

    table.insert(ctx.Cleanup, function()
        roleEsp = false
        coinEsp = false
        mods:clearEsp("MM2_ROLE")
        mods:clearEsp("MM2_COIN")
    end)
end
