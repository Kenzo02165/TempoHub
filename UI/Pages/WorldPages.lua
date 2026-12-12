-- VELYCH // UI/Pages/WorldPages.lua
-- Constroi as categorias: Player, Mundo e Teleporte.
return function(S)
    local Pages = {}
    local Util = S.Util
    local UI = S.UI
    local visuals = S.Visuals
    local universal = S.Universal
    local profiles = S.Profiles
    local autopilot = S.Autopilot
    local notify = S.Notify

    -- =========================================================
    -- 5. PLAYER (Diagnostico, Avatar, Jogadores, Amigos, Detector Admin/Staff)
    -- =========================================================
    function Pages.buildPlayer(page)
        local subs = UI.createSubTabs(page, { "Personagem", "Jogadores", "Detector Staff" })
        local pChar, pPlrs, pStaff = subs["Personagem"], subs["Jogadores"], subs["Detector Staff"]

        local _, setCharCard = UI.addInfoCard(pChar, "Estado do Personagem", "Lendo atributos atuais...", "LIVE")
        local function refreshCharInfo()
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local char = lp and lp.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hum and hrp then
                local pos = hrp.Position
                setCharCard(
                    lp.DisplayName .. " (@" .. lp.Name .. ")",
                    string.format("Vida: %d/%d  |  Speed: %d  |  Jump: %d\nPosicao: %.1f, %.1f, %.1f",
                        math.floor(hum.Health), math.floor(hum.MaxHealth),
                        math.floor(hum.WalkSpeed), math.floor(hum.JumpPower),
                        pos.X, pos.Y, pos.Z),
                    "VIVO"
                )
            else
                setCharCard("Personagem", "Aguardando spawn do personagem...", "SPAWN")
            end
        end
        refreshCharInfo()
        UI.addActionCard(pChar, "Atualizar Diagnostico", "Le vida, velocidade, pulo e coordenadas atuais", "Atualizar", refreshCharInfo)
        UI.addActionCard(pChar, "Restaurar Meu Avatar Original", "Desfaz visual copiado de outros jogadores", "Restaurar", function()
            local ok, msg = universal:restoreAvatar()
            notify("Avatar", tostring(msg), ok and "ok" or "warn")
        end)

        -- JOGADORES
        local plrAction = "Ver"
        UI.addActionCard(pPlrs, "Acao ao Clicar no Jogador", "Alterna entre Espiar (Ver), Seguir e Copiar Avatar", "Modo: Ver", function(_, _, bdg)
            if plrAction == "Ver" then plrAction = "Seguir"
            elseif plrAction == "Seguir" then plrAction = "Avatar"
            else plrAction = "Ver" end
            bdg.Text = "Modo: " .. plrAction
        end)
        UI.addActionCard(pPlrs, "Parar Camera / Parar de Seguir", "Retorna camera normal e cancela acompanhamento", "Restaurar", function()
            universal:stopFollow()
            universal:stopSpectate()
        end)

        local plrHolder = Instance.new("Frame")
        plrHolder.Size = UDim2.new(1, 0, 0, 0)
        plrHolder.AutomaticSize = Enum.AutomaticSize.Y
        plrHolder.BackgroundTransparency = 1
        plrHolder.ZIndex = 7
        plrHolder.Parent = pPlrs
        local pLay = Instance.new("UIListLayout")
        pLay.Padding = UDim.new(0, 5)
        pLay.Parent = plrHolder

        local function rebuildPlayers()
            for _, ch in ipairs(plrHolder:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                if plr ~= lp then
                    UI.addActionCard(plrHolder, plr.DisplayName .. " (@" .. plr.Name .. ")", "Teleporte direto, espiar ou copiar avatar", plrAction, function()
                        if plrAction == "Ver" then
                            universal:spectatePlayer(plr)
                        elseif plrAction == "Seguir" then
                            universal:setFollowPlayer(plr)
                        elseif plrAction == "Avatar" then
                            local ok, msg = universal:copyAvatar(plr)
                            notify("Avatar", tostring(msg), ok and "ok" or "warn")
                        end
                    end)
                end
            end
        end
        UI.addActionCard(pPlrs, "Atualizar Lista de Jogadores", "Lista todos os usuarios presentes no servidor", "Atualizar >", rebuildPlayers)
        rebuildPlayers()

        UI.addSection(pPlrs, "Radar de Amigos / Alvos")
        local watchIn = UI.addInput(pPlrs, "Nicks separados por virgula (ex: Joao, Maria)...")
        local watchActive = false
        local watchNotified = {}
        local function checkWatch()
            if not watchActive then return end
            local raw = watchIn.Text:lower()
            if raw == "" then return end
            local targets = {}
            for part in string.gmatch(raw, "[^,]+") do
                local t = part:gsub("^%s+", ""):gsub("%s+$", "")
                if t ~= "" then targets[t] = true end
            end
            for _, p in ipairs(Util.Services.Players:GetPlayers()) do
                local ln, dn = p.Name:lower(), p.DisplayName:lower()
                if (targets[ln] or targets[dn]) and not watchNotified[p.UserId] then
                    watchNotified[p.UserId] = true
                    notify("Radar de Alvos", p.DisplayName .. " (@" .. p.Name .. ") esta no servidor!", "warn")
                end
            end
        end
        UI.addToggle(pPlrs, "Alertar quando Alvos Entrarem", "Notifica por Push quando um nick listado entrar", false, function(v)
            watchActive = v
            watchNotified = {}
            if v then checkWatch() end
        end)

        -- DETECTOR DE ADMIN / STAFF
        local staffAlerted = {}
        local staffRoles = { "admin", "staff", "owner", "dono", "dev", "mod", "moderator", "founder", "criador", "creator", "manager", "adm" }

        local function isStaffMember(plr)
            if not plr then return false, "" end
            if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
                return true, "Criador do Jogo"
            end
            local okR, isRbx = pcall(function() return plr:IsInGroup(1200769) end)
            if okR and isRbx then return true, "Staff Oficial Roblox" end
            if game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
                local okG, inGrp = pcall(function() return plr:IsInGroup(game.CreatorId) end)
                if okG and inGrp then
                    local okRk, rk = pcall(function() return plr:GetRankInGroup(game.CreatorId) end)
                    local okRole, role = pcall(function() return plr:GetRoleInGroup(game.CreatorId) end)
                    if okRk and tonumber(rk) and tonumber(rk) >= 200 then
                        return true, "Grupo Dono (" .. tostring(role or ("Rank " .. rk)) .. ")"
                    end
                    local rl = tostring(role or ""):lower()
                    for _, kw in ipairs(staffRoles) do
                        if rl:find(kw, 1, true) then
                            return true, "Cargo: " .. tostring(role)
                        end
                    end
                end
            end
            return false, ""
        end

        local function scanStaff(silentIfNone)
            local foundAny = false
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            for _, plr in ipairs(Util.Services.Players:GetPlayers()) do
                if plr ~= lp then
                    local okS, why = isStaffMember(plr)
                    if okS then
                        foundAny = true
                        if not staffAlerted[plr.UserId] then
                            staffAlerted[plr.UserId] = true
                            notify("ALERTA STAFF DETECTADO", plr.DisplayName .. " (@" .. plr.Name .. ") • " .. why, "err")
                            if S.GetStaffAutoHop() then
                                universal:serverHop("low")
                            end
                        end
                    end
                end
            end
            if not foundAny and not silentIfNone then
                notify("Detector de Staff", "Nenhum Admin/Staff detectado no servidor.", "ok")
            end
        end

        if Util.Services.Players then
            table.insert(S.Conns, Util.Services.Players.PlayerAdded:Connect(function(plr)
                if watchActive then task.delay(0.6, checkWatch) end
                if S.GetStaffDetector() then
                    task.delay(0.8, function()
                        local okS, why = isStaffMember(plr)
                        if okS and not staffAlerted[plr.UserId] then
                            staffAlerted[plr.UserId] = true
                            notify("ALERTA STAFF ENTROU!", plr.DisplayName .. " (@" .. plr.Name .. ") • " .. why, "err")
                            if S.GetStaffAutoHop() then
                                universal:serverHop("low")
                            end
                        end
                    end)
                end
            end))
        end

        UI.addToggle(pStaff, "Detector de Admin / Staff no Servidor", "Alerta imediatamente se criador, admin ou moderador entrar", S.GetStaffDetector(), function(v)
            S.SetStaffDetector(v)
            staffAlerted = {}
            if v then scanStaff(true) end
        end)
        UI.addToggle(pStaff, "Auto Server Hop se Staff Entrar", "Troca para outra instancia automaticamente em alerta", S.GetStaffAutoHop(), function(v)
            S.SetStaffAutoHop(v)
        end)
        UI.addActionCard(pStaff, "Verificar Staff Agora", "Escaneia todos os jogadores da sala atual", "Escanear", function()
            staffAlerted = {}
            scanStaff(false)
        end)
    end

    -- =========================================================
    -- 6. MUNDO (Ambiente, Horario, Clima/Shaders, Inspecao)
    -- =========================================================
    function Pages.buildWorld(page)
        local subs = UI.createSubTabs(page, { "Iluminacao & Clima", "Shaders", "Inspecao" })
        local wLight, wShad, wInsp = subs["Iluminacao & Clima"], subs["Shaders"], subs["Inspecao"]

        UI.addSlider(wLight, "Hora do Dia (ClockTime)", 0, 24, 14, 0.5, "h", function(v) visuals:setClockTime(v) end)
        UI.addToggle(wLight, "Remover Neblina (No Fog)", "Aumenta visibilidade do cenario ao maximo", visuals.cfg.noFog, function(v) visuals:setNoFog(v) end)
        UI.addToggle(wLight, "Fullbright (Claridade Total)", "Ilumina cavernas e areas escuras", universal.fullbright, function(v) universal:setFullbright(v) end)
        UI.addToggle(wLight, "Raio-X em Paredes (X-Ray)", "Torna estruturas do mapa semitransparentes", false, function(v) visuals:setXRay(v) end)

        UI.addSection(wShad, "Presets de Ceu & Pos-Processamento")
        local shGrid = UI.createGrid(wShad, 46)
        for _, sh in ipairs({
            { "Cyberpunk", "Noite Neon Roxo/Azul" },
            { "Sunset", "Por do Sol Dourado" },
            { "Winter", "Neve / Tom Glacial" },
            { "CleanDay", "Dia Limpo e Nitido" },
            { "Original", "Restaurar Padrao do Jogo" }
        }) do
            UI.addGridCard(shGrid, sh[1], sh[2], "SHADER", false, function()
                visuals:applyShaderPreset(sh[1])
                notify("Shader", sh[1] .. " aplicado!", "ok")
            end)
        end

        local _, setWorldStats = UI.addInfoCard(wInsp, "Inspecao do Cenario Atual", "PlaceId: " .. tostring(game.PlaceId) .. "\nJobId: " .. tostring(game.JobId), "MAPA")
        UI.addActionCard(wInsp, "Escanear Itens & Jogadores no Mapa", "Conta instancias detectaveis no workspace agora", "Inspecionar", function()
            local items = visuals:scanAllWorkspaceItems()
            local plrs = Util.Services.Players and #Util.Services.Players:GetPlayers() or 0
            setWorldStats("Inspecao do Workspace", string.format("Jogadores na sala: %d\nItens detectados: %d\nPlaceId: %s", plrs, #items, tostring(game.PlaceId)), "OK")
        end)
    end

    -- =========================================================
    -- 7. TELEPORTE (Waypoints, Auto-Rota, Servidores & Hop)
    -- =========================================================
    function Pages.buildTeleport(page)
        local subs = UI.createSubTabs(page, { "Waypoints & Auto-Rota", "Servidores & Hop" })
        local tWp, tSrv = subs["Waypoints & Auto-Rota"], subs["Servidores & Hop"]

        local wpNameIn = UI.addInput(tWp, "Nome do Waypoint (ex: Bau, Farm, Topo)...")
        local wpListHolder = Instance.new("Frame")
        wpListHolder.Size = UDim2.new(1, 0, 0, 0)
        wpListHolder.AutomaticSize = Enum.AutomaticSize.Y
        wpListHolder.BackgroundTransparency = 1
        wpListHolder.ZIndex = 7
        wpListHolder.Parent = tWp
        local wlLay = Instance.new("UIListLayout")
        wlLay.Padding = UDim.new(0, 5)
        wlLay.Parent = wpListHolder

        local function rebuildWaypoints()
            for _, ch in ipairs(wpListHolder:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local wps = profiles:getGameProfile(game.PlaceId).waypoints or {}
            if #wps == 0 then
                UI.addInfoCard(wpListHolder, "Nenhum Waypoint salvo neste jogo", "Digite um nome acima e clique em Salvar Posicao Atual.", nil)
                return
            end
            for idx, wp in ipairs(wps) do
                UI.addActionCard(wpListHolder, wp.name, string.format("XYZ: %.0f, %.0f, %.0f (Clique para TP)", wp.x, wp.y, wp.z), "Ir >", function()
                    universal:teleportTo(Vector3.new(wp.x, wp.y, wp.z))
                end)
                UI.addActionCard(wpListHolder, "Remover: " .. wp.name, "Exclui este waypoint do perfil", "Remover", function()
                    profiles:removeWaypoint(game.PlaceId, idx)
                    rebuildWaypoints()
                    notify("Waypoints", "Waypoint removido.", "warn")
                end)
            end
        end

        UI.addActionCard(tWp, "Salvar Posicao Atual", "Adiciona sua coordenada ao perfil deste jogo", "+ Salvar", function()
            local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
            local hrp = lp and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then notify("Waypoint", "Personagem nao encontrado.", "warn") return end
            local wp = profiles:addWaypoint(game.PlaceId, wpNameIn.Text, hrp.Position)
            wpNameIn.Text = ""
            rebuildWaypoints()
            notify("Waypoint", "Salvo: " .. wp.name, "ok")
        end)

        if autopilot then
            UI.addSection(tWp, "Auto-Rota de Waypoints (Autopilot)")
            UI.addToggle(tWp, "Caminhar Ate Pontos (Pathfinding)", "OFF = Teleporte direto entre pontos", autopilot.routeUseWalk, function(v)
                autopilot.routeUseWalk = v
            end)
            UI.addSlider(tWp, "Pausa em Cada Ponto", 0.5, 15, autopilot.routePause, 0.5, "s", function(v)
                autopilot.routePause = v
            end)
            UI.addActionCard(tWp, "Iniciar Auto-Rota", "Percorre seus Waypoints em ciclo continuo", "Iniciar >", function()
                local wps = profiles:getGameProfile(game.PlaceId).waypoints
                local okR, msgR = autopilot:startRoute(wps, autopilot.routePause, autopilot.routeUseWalk)
                notify("Auto-Rota", tostring(msgR), okR and "ok" or "warn")
            end)
            UI.addActionCard(tWp, "Parar Auto-Rota / Autopilot", "Cancela movimentacao automatica", "Parar", function()
                autopilot:stop()
                notify("Auto-Rota", "Parada!", "warn")
            end)
        end

        UI.addActionCard(tWp, "Limpar Todos Waypoints", "Apaga todos os pontos deste jogo", "Limpar", function()
            profiles:getGameProfile(game.PlaceId).waypoints = {}
            profiles:save()
            rebuildWaypoints()
        end)
        rebuildWaypoints()

        -- SERVIDORES & HOP
        UI.addActionCard(tSrv, "Copiar ID do Servidor (JobId)", "Copia para compartilhar com amigos", "Copiar", function()
            if setclipboard then pcall(setclipboard, tostring(game.JobId)) end
            notify("Servidor", "JobId copiado!", "ok")
        end)
        UI.addActionCard(tSrv, "Server Hop (Servidor Mais Vazio)", "Busca sala com menos jogadores", "Hop Vazio >", function() universal:serverHop("low") end)
        UI.addActionCard(tSrv, "Server Hop (Servidor Movimentado)", "Busca sala cheia com vagas", "Hop Cheio >", function() universal:serverHop("full") end)
        UI.addActionCard(tSrv, "Reentrar no Mesmo Servidor", "Reconecta nesta instancia", "Rejoin", function() universal:rejoin() end)
        UI.addToggle(tSrv, "Auto-Reconnect se Cair", "Reconecta automaticamente apos erro/queda", universal.autoReconnect, function(v) universal:setAutoReconnect(v) end)

        UI.addSection(tSrv, "Servidores Favoritos")
        local srvNickIn = UI.addInput(tSrv, "Apelido p/ este servidor (ex: Farm Privado)...")
        local srvList = Instance.new("Frame")
        srvList.Size = UDim2.new(1, 0, 0, 0)
        srvList.AutomaticSize = Enum.AutomaticSize.Y
        srvList.BackgroundTransparency = 1
        srvList.ZIndex = 7
        srvList.Parent = tSrv
        local svLay = Instance.new("UIListLayout")
        svLay.Padding = UDim.new(0, 5)
        svLay.Parent = srvList

        local function rebuildServers()
            for _, ch in ipairs(srvList:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local list = profiles.data.savedServers or {}
            if #list == 0 then
                UI.addInfoCard(srvList, "Nenhum servidor salvo", "Salve a instancia atual abaixo para voltar depois.", nil)
                return
            end
            for _, s in ipairs(list) do
                UI.addActionCard(srvList, s.label, s.gameName .. " • " .. tostring(s.jobId):sub(1, 10) .. "...", "Entrar >", function()
                    universal:queueAutoReinject()
                    pcall(function() Util.Services.TeleportService:TeleportToPlaceInstance(s.placeId, s.jobId, Util.Services.Players.LocalPlayer) end)
                end)
            end
        end
        UI.addActionCard(tSrv, "Salvar Servidor Atual", "Guarda PlaceId + JobId nos favoritos", "+ Salvar", function()
            if not game.JobId or game.JobId == "" then notify("Servidor", "Instancia local sem JobId.", "warn") return end
            profiles:addSavedServer(srvNickIn.Text, game.PlaceId, game.JobId, S.Detected.gameName)
            srvNickIn.Text = ""
            rebuildServers()
            notify("Servidores", "Servidor salvo!", "ok")
        end)
        UI.addActionCard(tSrv, "Limpar Servidores Favoritos", "Remove lista de instancias salvas", "Limpar", function()
            profiles:clearSavedServers()
            rebuildServers()
        end)
        rebuildServers()
    end

    return Pages
end