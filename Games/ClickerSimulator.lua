return function(ctx)
    local UI, page, mods, Util, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Util, ctx.Notify
    local autoCollect = false
    local autoSkills = false

    UI.addToggle(page, "Auto Clicker (Atalho: F6)", "Clica automaticamente para farmar EXP / Golpes / Moedas", false, function(v)
        mods:setAutoClick(v)
        notify("Auto Clicker", v and "Ativado (" .. tostring(mods.autoClickCps) .. " CPS)" or "Desativado", v and "ok" or "warn")
    end)

    UI.addSlider(page, "Velocidade do Auto Click (CPS)", 1, 60, 18, 1, " CPS", function(v)
        mods.autoClickCps = v
    end)

    UI.addToggle(page, "Clicar na Posicao do Mouse", "Desativado = Centro da tela | Ativado = Onde o mouse estiver", false, function(v)
        mods.autoClickMode = v and "Mouse" or "Center"
    end)

    UI.addToggle(page, "Auto Skills (Teclas 1, 2, 3, 4)", "Dispara habilidades em jogos de Anime / Simulator", false, function(v)
        autoSkills = v
        if v then
            task.spawn(function()
                local vim = Util.Services.VIM
                local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four }
                while autoSkills and ctx.Alive() do
                    if vim then
                        for _, kc in ipairs(keys) do
                            if not autoSkills or not ctx.Alive() then break end
                            pcall(function()
                                vim:SendKeyEvent(true, kc, false, game)
                                task.wait(0.03)
                                vim:SendKeyEvent(false, kc, false, game)
                            end)
                            task.wait(0.18)
                        end
                    end
                    task.wait(0.4)
                end
            end)
        end
    end)

    UI.addToggle(page, "Auto Coletar Drops / Orbs", "Puxa moedas, esferas e itens coletaveis proximos ate voce", false, function(v)
        autoCollect = v
        if v then
            task.spawn(function()
                local lp = Util.Services.Players.LocalPlayer
                while autoCollect and ctx.Alive() do
                    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        for _, obj in ipairs(workspace:GetDescendants()) do
                            if not autoCollect or not ctx.Alive() then break end
                            if obj:IsA("TouchTransmitter") and obj.Parent and obj.Parent:IsA("BasePart") then
                                local part = obj.Parent
                                local n = part.Name:lower()
                                if n:find("coin", 1, true) or n:find("orb", 1, true) or n:find("drop", 1, true) or n:find("gem", 1, true) or n:find("exp", 1, true) or n:find("yen", 1, true) or n:find("cash", 1, true) then
                                    if (part.Position - hrp.Position).Magnitude <= 140 then
                                        pcall(function()
                                            if firetouchinterest then
                                                firetouchinterest(hrp, part, 0)
                                                firetouchinterest(hrp, part, 1)
                                            else
                                                part.CFrame = hrp.CFrame
                                            end
                                        end)
                                    end
                                end
                            end
                        end
                    end
                    task.wait(0.55)
                end
            end)
        end
    end, { premium = true })

    UI.addToggle(page, "Auto Interagir (Tecla E)", "Pressiona E repetidamente para baus, NPCs ou missoes", false, function(v)
        mods:setAutoKeyE(v)
    end)

    UI.addActionCard(page, "Ativar FPS Boost (AFK Seguro)", "Remove sombras e particulas pesadas para farmar liso", "Aplicar >", function()
        mods:applyFpsBoost()
    end)

    table.insert(ctx.Cleanup, function()
        autoCollect = false
        autoSkills = false
    end)
end
