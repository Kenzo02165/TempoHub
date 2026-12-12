-- VELYCH // UI/VelychAIDispatcher.lua
-- Conecta Raio-X em tempo real e todas as acoes da IA Velych ao estado real do Hub (com persistencia).
return function(Util)
    local Dispatcher = {}

    function Dispatcher.buildContext(state)
        local lines = {}
        local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
        local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local pList = {}
        for _, p in ipairs(Util.Services.Players:GetPlayers()) do
            if p ~= lp then
                local distStr = ""
                local tHrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and tHrp then
                    distStr = string.format(" (%dm)", math.floor((tHrp.Position - hrp.Position).Magnitude))
                end
                table.insert(pList, p.DisplayName .. "@" .. p.Name .. distStr)
                if #pList >= 14 then break end
            end
        end
        table.insert(lines, "Jogadores: " .. (#pList > 0 and table.concat(pList, ", ") or "sozinho"))

        local placeProf = state.Profiles and state.Profiles:getGameProfile(game.PlaceId)
        if placeProf and type(placeProf.waypoints) == "table" and #placeProf.waypoints > 0 then
            local wn = {}
            for _, w in ipairs(placeProf.waypoints) do table.insert(wn, w.name) end
            table.insert(lines, "Waypoints salvos: " .. table.concat(wn, ", "))
        end

        local items = state.Visuals and state.Visuals:getNearbyItems() or {}
        if #items > 0 then
            local itNames = {}
            for i = 1, math.min(8, #items) do
                table.insert(itNames, string.format("#%d %s (%dm)", items[i].id, items[i].name, items[i].dist))
            end
            table.insert(lines, "Itens no radar: " .. table.concat(itNames, ", "))
        end
        if state.Autopilot and state.Autopilot.status then
            table.insert(lines, "Autopilot ativo: " .. tostring(state.Autopilot.status))
        end
        return table.concat(lines, "\n")
    end

    function Dispatcher.handleActions(actions, state)
        local visuals = state.Visuals
        local universal = state.Universal
        local autopilot = state.Autopilot
        local profiles = state.Profiles
        local radar2d = state.Radar2D
        local notify = state.Notify
        local hasPremium = state.HasPremium

        for _, a in ipairs(actions) do
            if type(a) == "table" then
                local tp = tostring(a.type or "")
                local v = (a.value == true)
                local num = tonumber(a.value)
                local txt = tostring(a.value or "")
                local okMsg

                if tp == "esp" then
                    visuals.cfg.enabled = v visuals.cfg.box = v visuals.cfg.name = v
                elseif tp == "box" then visuals.cfg.enabled = true visuals.cfg.box = v
                elseif tp == "skeleton" then visuals.cfg.enabled = true visuals.cfg.skeleton = v
                elseif tp == "chinahat" then visuals.cfg.chinaHat = v
                elseif tp == "itemradar" then visuals:setItemRadar(v)
                elseif tp == "freecam" then visuals:setFreecam(v)
                elseif tp == "xray" then visuals:setXRay(v)
                elseif tp == "shader" and txt ~= "" then visuals:applyShaderPreset(txt)
                elseif tp == "walk_to_player" and autopilot then
                    _, okMsg = autopilot:walkToPlayer(txt)
                    if okMsg then notify("IA Velych", okMsg, "ok") end
                elseif tp == "follow_player" and autopilot then
                    _, okMsg = autopilot:followPlayer(txt)
                    if okMsg then notify("IA Velych", okMsg, "ok") end
                elseif tp == "walk_to_waypoint" and autopilot then
                    local wps = profiles:getGameProfile(game.PlaceId).waypoints
                    _, okMsg = autopilot:walkToWaypoint(wps, txt)
                    if okMsg then notify("IA Velych", okMsg, "ok") end
                elseif tp == "start_route" and autopilot then
                    local wps = profiles:getGameProfile(game.PlaceId).waypoints
                    _, okMsg = autopilot:startRoute(wps)
                    if okMsg then notify("IA Velych", okMsg, "ok") end
                elseif (tp == "stop_route" or tp == "stop_autopilot") and autopilot then
                    autopilot:stop()
                    notify("IA Velych", "Autopilot parado!", "warn")
                elseif tp == "jump_times" and autopilot then autopilot:jump(num or 2)
                elseif tp == "sit" and autopilot then autopilot:sit(v)
                elseif tp == "spin" and autopilot then autopilot:spin(v)
                elseif tp == "wander" and autopilot then autopilot:wander(v)
                elseif tp == "emote" and autopilot then autopilot:emote(txt)
                elseif tp == "radar2d" and radar2d then radar2d.setVisible(v)
                elseif tp == "speed" and num then
                    universal.walkSpeed = math.clamp(num, 16, 120)
                    universal.lockSpeed = true
                elseif tp == "jump" and num then
                    universal.jumpPower = math.clamp(num, 50, 200)
                    universal.lockJump = true
                elseif tp == "fly" then
                    if v and not hasPremium() then notify("VIP", "Fly exige VIP!", "warn")
                    else universal:setFly(v) end
                elseif tp == "noclip" then
                    if v and not hasPremium() then notify("VIP", "Noclip exige VIP!", "warn")
                    else universal.noclip = v end
                elseif tp == "autoclick" then universal:setAutoClick(v)
                elseif tp == "autosprint" then universal:setAutoSprint(v)
                elseif tp == "infjump" then universal.infJump = v
                elseif tp == "clicktp" then universal:setClickTp(v)
                elseif tp == "airwalk" then universal:setAirWalk(v)
                elseif tp == "gravity" and num then universal:setGravity(num)
                elseif tp == "antifling" then universal:setAntiFling(v)
                elseif tp == "antivoid" then universal:setAntiVoid(v)
                elseif tp == "instant_e" then universal:setInstantInteract(v)
                elseif tp == "afk_eco" and state.SetAfkEco then state.SetAfkEco(v)
                elseif tp == "mute_game" then universal:setMuteGameAudio(v)
                elseif tp == "fps_boost" and v then universal:applyFpsBoost()
                elseif tp == "ultra_fps" and v then universal:applyUltraFps()
                elseif tp == "effect" and txt ~= "" and state.SetEffect then
                    state.SetEffect(txt)
                elseif tp == "theme" and txt ~= "" and state.ApplyThemeByName then
                    state.ApplyThemeByName(txt, true)
                elseif tp == "piano" and state.PlaySongByName then
                    state.PlaySongByName(txt)
                end
            end
        end
    end

    return Dispatcher
end