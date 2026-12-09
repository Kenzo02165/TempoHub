return function(ctx)
    local UI, page, mods, notify = ctx.UI, ctx.Page, ctx.Universal, ctx.Notify
    local entityWatch = false
    local objEsp = false
    local conn

    UI.addToggle(page, "Alerta de Entidades (Rush / Ambush / Eyes)", "Notifica instantaneamente quando uma entidade aparece", false, function(v)
        entityWatch = v
        if v and not conn then
            local watched = { RushMoving = true, AmbushMoving = true, Eyes = true, SeekMoving = true, Halt = true }
            conn = workspace.ChildAdded:Connect(function(ch)
                if entityWatch and watched[ch.Name] then
                    notify("DOORS // Alerta", ch.Name .. " detectado! Procure abrigo.", "warn")
                end
            end)
            table.insert(ctx.Cleanup, function() if conn then conn:Disconnect() end end)
        end
    end)

    UI.addToggle(page, "ESP de Chaves, Alavancas e Portas", "Destaca itens importantes das salas atuais", false, function(v)
        objEsp = v
        mods:clearEsp("DOORS")
        if v then
            task.spawn(function()
                while objEsp and ctx.Alive() do
                    local rooms = workspace:FindFirstChild("CurrentRooms")
                    if rooms then
                        for _, d in ipairs(rooms:GetDescendants()) do
                            if d:IsA("Model") and (d.Name == "KeyObtain" or d.Name == "LeverForGate" or d.Name == "LiveHintBook") then
                                mods:addHighlight(d, Color3.fromRGB(245, 194, 92), "DOORS")
                            elseif d:IsA("Model") and d.Name == "Door" then
                                mods:addHighlight(d, Color3.fromRGB(78, 205, 138), "DOORS")
                            end
                        end
                    end
                    task.wait(1.4)
                end
            end)
        end
    end)

    UI.addToggle(page, "Fullbright & Sem Neblina", "Visao clara em salas escuras", false, function(v)
        mods:setFullbright(v)
    end)

    table.insert(ctx.Cleanup, function()
        entityWatch = false
        objEsp = false
        mods:clearEsp("DOORS")
    end)
end
