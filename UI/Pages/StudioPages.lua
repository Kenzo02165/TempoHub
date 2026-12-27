-- VELYCH // UI/Pages/StudioPages.lua
-- Constroi as categorias: Midia & Piano, Scripts & Social, IA Velych, Configuracoes (incl. Sobre) e Admin.
return function(S)
    local Pages = {}
    local Util = S.Util
    local UI = S.UI
    local Themes = S.Themes
    local profiles = S.Profiles
    local auth = S.Auth
    local stats = S.Stats
    local music = S.Music
    local engine = S.PianoEngine
    local pianoRec = S.PianoRecorder
    local playlists = S.Playlists
    local SongLibrary = S.SongLibrary
    local cloud = S.CloudMod
    local universal = S.Universal
    local notify = S.Notify

    -- =========================================================
    -- 8. MIDIA & PIANO (Player + Audius + Radio + Piano 61-Key + Partituras + Gravador)
    -- =========================================================
    function Pages.buildMediaPiano(page)
        local subs = UI.createSubTabs(page, { "Player & Audius" })
        local mPlayer, mStudio, mSheets, mCustom = subs["Player & Audius"], subs["Piano Studio 61-Key"], subs["Partituras"], subs["Custom & Gravador"]

        -- PLAYER & AUDIUS
        local _, setNowCard = UI.addInfoCard(mPlayer, "Tocando Agora", "Nenhuma musica selecionada", "PLAYER")

        local ctrlRow = Instance.new("Frame")
        ctrlRow.Size = UDim2.new(1, 0, 0, 34)
        ctrlRow.BackgroundTransparency = 1
        ctrlRow.ZIndex = 7
        ctrlRow.Parent = mPlayer
        local cLay = Instance.new("UIListLayout")
        cLay.FillDirection = Enum.FillDirection.Horizontal
        cLay.Padding = UDim.new(0, 6)
        cLay.Parent = ctrlRow

        local ctrlButtons = {}
        local function mkTrBtn(txt, cb)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0.25, -4, 1, 0)
            b.BackgroundColor3 = S.GetTheme().Card
            b.BackgroundTransparency = 0.18
            b.Text = txt
            b.Font = Enum.Font.GothamBold
            b.TextSize = 10
            b.TextColor3 = S.GetTheme().Text
            b.AutoButtonColor = false
            b.ZIndex = 8
            b.Parent = ctrlRow
            Util.corner(b, 7)
            local st = Util.stroke(b, S.GetTheme().Border, 1, 0.45)
            b.MouseButton1Click:Connect(function()
                S.PlaySfx("click")
                cb()
            end)
            table.insert(ctrlButtons, { b = b, st = st })
            return b
        end
        mkTrBtn("|< Ant", function() music:prev() end)
        mkTrBtn("Play / Pause", function() music:togglePause() end)
        mkTrBtn("Stop", function() music:stop() end)
        mkTrBtn("Prox >|", function() music:next() end)

        S.HookTheme(function()
            local t = S.GetTheme()
            for _, x in ipairs(ctrlButtons) do
                x.b.BackgroundColor3 = t.Card
                x.b.TextColor3 = t.Text
                x.st.Color = t.Border
            end
        end)

        UI.addSlider(mPlayer, "Volume da Musica", 0, 100, math.floor(music.volume * 100), 2, "%", function(v) music:setVolume(v / 100) end)
        UI.addToggle(mPlayer, "Repetir Faixa (Loop)", "Reproduz em ciclo continuo", music.loop, function(v) music:setLoop(v) end)
        UI.addToggle(mPlayer, "Mutar Sons do Jogo", "Silencia apenas o jogo mantendo sua musica tocando", false, function(v) universal:setMuteGameAudio(v) end)
        UI.addToggle(mPlayer, "Modo Radio TempoHub (Discord)", "Sincroniza com a musica transmitida via /radio", profiles.data.radioSync == true, function(v)
            profiles.data.radioSync = v
            profiles:save()
            if v and S.RemoteConfig and S.RemoteConfig.radio and S.RemoteConfig.radio.source ~= "" then
                S.PlayRadio(S.RemoteConfig.radio)
            end
        end)

        UI.addSection(mPlayer, "Busca Online (Audius) & Link Custom")
        local audiusIn = UI.addInput(mPlayer, "Nome da musica/artista (Audius) ou Audio ID / .mp3...")
        local audResults = Instance.new("Frame")
        audResults.Size = UDim2.new(1, 0, 0, 0)
        audResults.AutomaticSize = Enum.AutomaticSize.Y
        audResults.BackgroundTransparency = 1
        audResults.ZIndex = 7
        audResults.Parent = mPlayer
        local arLay = Instance.new("UIListLayout")
        arLay.Padding = UDim.new(0, 5)
        arLay.Parent = audResults

        UI.addActionCard(mPlayer, "Buscar no Audius Online", "Musicas reais sem ID direto no Player", "Buscar >", function()
            for _, c in ipairs(audResults:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            notify("Audius", "Pesquisando '" .. audiusIn.Text .. "'...", "ok")
            task.spawn(function()
                local res, err = music:searchAudius(audiusIn.Text)
                if err or #res == 0 then notify("Audius", tostring(err or "Sem resultados."), "warn") return end
                for _, tr in ipairs(res) do
                    UI.addActionCard(audResults, tr.title, tr.artist, "Tocar >", function()
                        local okP, pErr = music:playTrackObject(tr)
                        if not okP then notify("Player", tostring(pErr), "err") end
                    end)
                end
            end)
        end)

        UI.addActionCard(mPlayer, "Adicionar ID Roblox / Link .mp3 Direto", "Salva o campo acima como faixa customizada", "+ Adicionar", function()
            local okA, itemOrErr = music:addTrack("", audiusIn.Text)
            if okA then
                notify("Player", "Faixa adicionada!", "ok")
                music:playTrackObject(itemOrErr)
            else
                notify("Player", tostring(itemOrErr), "warn")
            end
        end)

        local catIdx = 1
        local catList = S.MusicMod.Categories or { "Todas" }
        local tGrid = UI.createGrid(mPlayer, 44)
        local function renderTracks()
            for _, c in ipairs(tGrid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            local catName = catList[catIdx] or "Todas"
            for i, tr in ipairs(music.tracks) do
                if catName == "Todas" or tr.category == catName then
                    local badge = music:isFavorite(tr) and "★" or (tr.kind or "MP3")
                    UI.addGridCard(tGrid, tr.title, tostring(tr.category) .. " • " .. tostring(tr.artist or ""), badge, music.currentTrack == tr, function()
                        local okP, errP = music:playIndex(i)
                        if not okP then notify("Player", tostring(errP), "err") end
                        renderTracks()
                    end)
                end
            end
        end
        UI.addActionCard(mPlayer, "Filtrar Categoria", "Alterna entre categorias do catalogo", "Todas", function(_, _, bdg)
            catIdx = (catIdx % #catList) + 1
            bdg.Text = catList[catIdx]
            renderTracks()
        end)
        UI.addActionCard(mPlayer, "Favoritar Faixa Atual", "Marca/desmarca musica em reproducao", "Favoritar", function()
            if music.currentTrack then
                local fav = music:toggleFavorite(music.currentTrack)
                notify("Player", fav and "Adicionada aos favoritos!" or "Removida dos favoritos.", "ok")
                renderTracks()
            end
        end)
        renderTracks()

        music.onChanged = function(track, playing)
            local title = (track and track.title) or "Nenhuma"
            local sub = (track and (tostring(track.artist or "") .. " [" .. tostring(track.kind or "Audio") .. "]")) or ""
            setNowCard(playing and ("Tocando: " .. title) or ("Pausada: " .. title), sub, playing and "PLAY" or "PAUSE")
            if S.MiniPlayer then S.MiniPlayer.update(track, playing) end
        end

        -- PIANO STUDIO 61-KEY (opcao de piano retirada)
        if mStudio then
        local kbWrap = Instance.new("Frame")
        kbWrap.Size = UDim2.new(1, 0, 0, 74)
        kbWrap.BackgroundColor3 = S.GetTheme().Input
        kbWrap.BackgroundTransparency = 0.12
        kbWrap.ZIndex = 7
        kbWrap.Parent = mStudio
        Util.corner(kbWrap, 8)
        Util.stroke(kbWrap, S.GetTheme().Border, 1, 0.4)

        local keyVis = {}
        local wIdx = 0
        for midi = 60, 83 do
            local mod = midi % 12
            local isBlack = (mod == 1 or mod == 3 or mod == 6 or mod == 8 or mod == 10)
            if not isBlack then
                local kf = Instance.new("Frame")
                kf.Size = UDim2.new(1 / 14, -2, 1, -10)
                kf.Position = UDim2.new(wIdx / 14, 1, 0, 5)
                kf.BackgroundColor3 = Color3.fromRGB(238, 240, 250)
                kf.BorderSizePixel = 0
                kf.ZIndex = 8
                kf.Parent = kbWrap
                Util.corner(kf, 3)
                keyVis[midi] = { frame = kf, base = kf.BackgroundColor3 }
                wIdx = wIdx + 1
            else
                local kf = Instance.new("Frame")
                kf.Size = UDim2.new(1 / 22, 0, 0.62, 0)
                kf.Position = UDim2.new(wIdx / 14, -(1 / 44) * 380, 0, 5)
                kf.BackgroundColor3 = Color3.fromRGB(16, 14, 28)
                kf.BorderSizePixel = 0
                kf.ZIndex = 10
                kf.Parent = kbWrap
                Util.corner(kf, 3)
                keyVis[midi] = { frame = kf, base = kf.BackgroundColor3 }
            end
        end

        local pianoBaseHit = engine.onNoteHit
        local pianoBaseRel = engine.onNoteRelease
        local trainActive = false
        local setTrainToggle = nil

        engine.onNoteHit = function(midi, label)
            local kv = keyVis[midi]
            if kv then kv.frame.BackgroundColor3 = S.GetTheme().Accent end
            if S.Synthesia then pcall(S.Synthesia.spawnNote, midi, tostring(label or ""):find("#") ~= nil) end
            if S.MusicalAura then pcall(function() S.MusicalAura:pulse(midi) end) end
            if pianoBaseHit then pcall(pianoBaseHit, midi, label) end
        end
        engine.onNoteRelease = function(midi)
            local kv = keyVis[midi]
            if kv then kv.frame.BackgroundColor3 = kv.base end
            if pianoBaseRel then pcall(pianoBaseRel, midi) end
        end

        local function playSongObj(song)
            playlists:recordHistory(song.id)
            engine:play(song)
            if S.Account and S.Account.hubToken then auth:reportEvent("song") end
            if stats then stats:recordSong(function(a) notify("Conquista!", a.name, "ok") end) end
            notify("Auto-Piano", "Tocando: " .. tostring(song.title), "ok")
        end
        S.PlaySongByObj = playSongObj

        UI.addActionCard(mStudio, "Pause / Retomar Piano", "Pausa ou continua a execucao sem perder o tempo", "Play/Pause", function()
            if engine.isPlaying then engine:pause()
            elseif engine.currentSong then engine:play() end
        end)
        UI.addActionCard(mStudio, "Parar Piano Agora", "Libera imediatamente todas as teclas pressionadas", "Stop", function()
            engine:stop()
        end)
        UI.addActionCard(mStudio, "Tocar Aleatoria (Shuffle)", "Escolhe e toca uma musica aleatoria da nuvem", "Shuffle", function()
            if #SongLibrary.Songs == 0 then
                notify("Auto-Piano", "Nenhuma musica carregada ainda.", "warn")
                return
            end
            local pick = SongLibrary.Songs[math.random(1, #SongLibrary.Songs)]
            if pick then playSongObj(pick) end
        end)
        local rebuildAllSheets = nil
        local function syncCloudSongs(silent)
            local base = (Util.Config and Util.Config.RelayUrl) or "https://tempohub-log.pvkis-pdc.workers.dev"
            local okG, raw = pcall(function() return game:HttpGet(base .. "/config?t=" .. tostring(os.time())) end)
            if not (okG and type(raw) == "string" and raw:sub(1, 1) == "{") then
                if not silent then notify("Auto-Piano", "Nao foi possivel atualizar da nuvem.", "warn") end
                return
            end
            local okJ, cfg = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
            if not (okJ and type(cfg) == "table" and type(cfg.extraSongs) == "table") then return end

            -- Mantem musicas embutidas + atualiza/adiciona as da nuvem sem duplicar
            local embedded = {}
            for _, s in ipairs(SongLibrary.Songs) do
                if not tostring(s.id or ""):match("^Cloud::") then
                    table.insert(embedded, s)
                end
            end
            local newList = {}
            for _, s in ipairs(cfg.extraSongs) do
                if type(s) == "table" and s.title and s.sheet then
                    s.class = tostring(s.class or "Melancólicas")
                    s.id = s.id or ("Cloud::" .. tostring(s.title))
                    table.insert(newList, s)
                end
            end
            for _, s in ipairs(embedded) do table.insert(newList, s) end

            local changed = (#newList ~= #SongLibrary.Songs)
            if not changed and #newList > 0 and SongLibrary.Songs[1] then
                changed = (tostring(newList[1].title) ~= tostring(SongLibrary.Songs[1].title))
            end
            SongLibrary.Songs = newList
            if rebuildAllSheets and (changed or not silent) then
                rebuildAllSheets()
            end
            if not silent then
                notify("Auto-Piano", "Nuvem atualizada: " .. tostring(#SongLibrary.Songs) .. " musicas prontas!", "ok")
            end
        end

        UI.addActionCard(mStudio, "Recarregar Musicas da Nuvem", "Puxa musicas novas do painel /midi e extensao agora", "Atualizar", function()
            task.spawn(function() syncCloudSongs(false) end)
        end)
        -- Auto-atualizacao em segundo plano a cada 15 segundos
        task.spawn(function()
            while S.Alive() do
                task.wait(15)
                if S.Alive() then pcall(syncCloudSongs, true) end
            end
        end)
        UI.addActionCard(mStudio, "Modo Concerto: Transmitir", "Envia a musica atual para amigos sincronizarem no servidor", "Transmitir", function()
            if not engine.currentSong then
                notify("Modo Concerto", "Toque uma musica primeiro para transmitir!", "warn")
                return
            end
            task.spawn(function()
                local base = (Util.Config and Util.Config.RelayUrl) or "https://tempohub-log.pvkis-pdc.workers.dev"
                local res = Util.requestJson({
                    Url = base .. "/concert/start",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = {
                        title = tostring(engine.currentSong.title or ""),
                        host = S.GetDisplayUser and S.GetDisplayUser() or "Host",
                        jobId = tostring(game.JobId or "")
                    }
                })
                if res and res.ok then
                    notify("Modo Concerto", "Transmitindo '" .. tostring(engine.currentSong.title) .. "' para amigos!", "ok")
                else
                    notify("Modo Concerto", "Falha ao iniciar transmissao.", "err")
                end
            end)
        end)
        UI.addActionCard(mStudio, "Modo Concerto: Sincronizar", "Toca a mesma musica que seu amigo esta transmitindo agora", "Sincronizar", function()
            task.spawn(function()
                local base = (Util.Config and Util.Config.RelayUrl) or "https://tempohub-log.pvkis-pdc.workers.dev"
                local okG, raw = pcall(function() return game:HttpGet(base .. "/concert?t=" .. tostring(os.time())) end)
                if not okG or type(raw) ~= "string" then
                    notify("Modo Concerto", "Nao foi possivel consultar o concerto.", "err")
                    return
                end
                local okJ, st = pcall(function() return Util.Services.HttpService:JSONDecode(raw) end)
                if not (okJ and type(st) == "table" and st.active and st.title ~= "") then
                    notify("Modo Concerto", "Nenhum concerto ativo no momento.", "warn")
                    return
                end
                for _, s in ipairs(SongLibrary.Songs) do
                    if tostring(s.title):lower() == tostring(st.title):lower() then
                        playSongObj(s)
                        notify("Modo Concerto", "Sincronizado com " .. tostring(st.host) .. ": " .. tostring(s.title), "ok")
                        return
                    end
                end
                notify("Modo Concerto", "Musica '" .. tostring(st.title) .. "' nao encontrada. Clique em Recarregar da Nuvem!", "warn")
            end)
        end)
        UI.addSlider(mStudio, "Velocidade de Reproducao", 0.4, 2.5, engine.speed, 0.05, "x", function(v) engine.speed = v end)
        UI.addSlider(mStudio, "Transposicao (Semitons)", -12, 12, engine.transpose, 1, " st", function(v) engine.transpose = v end)
        UI.addSlider(mStudio, "Sustain (Duracao das Notas)", 30, 130, math.floor(engine.sustainScale * 100), 5, "%", function(v) engine.sustainScale = v / 100 end)
        UI.addSlider(mStudio, "Humanizador (Toque Natural)", 0, 35, math.floor(engine.humanizeMs or 10), 1, " ms", function(v) engine.humanizeMs = v end)
        UI.addToggle(mStudio, "Auto-Sustain (Pedal Space)", "Segura o pedal automaticamente entre acordes", engine.autoSustain ~= false, function(v)
            if engine.setAutoSustain then engine:setAutoSustain(v) else engine.autoSustain = v end
        end)
        local handModes = { "all", "left", "right" }
        local handLabels = { all = "Todas (Solo)", left = "Mao Esquerda (Graves)", right = "Mao Direita (Melodia)" }
        local handIdx = 1
        UI.addActionCard(mStudio, "Modo Dueto Split-Track", "Divide o MIDI entre 2 jogadores (Esquerda / Direita)", "Trocar Mao", function()
            handIdx = (handIdx % #handModes) + 1
            engine.handMode = handModes[handIdx]
            notify("Modo Dueto", "Mao ativa: " .. handLabels[engine.handMode], "ok")
        end)
        local jukeboxMode = false
        local baseSongFinished = engine.onSongFinished
        engine.onSongFinished = function(finishedSong)
            if baseSongFinished then pcall(baseSongFinished, finishedSong) end
            if jukeboxMode and #SongLibrary.Songs > 0 then
                task.delay(0.8, function()
                    if not jukeboxMode or not S.Alive() then return end
                    local pick = SongLibrary.Songs[math.random(1, #SongLibrary.Songs)]
                    if pick then playSongObj(pick) end
                end)
            end
        end

        UI.addToggle(mStudio, "Modo Jukebox (Auto-Proxima)", "Ao terminar uma musica, toca a proxima automaticamente", false, function(v)
            jukeboxMode = (v == true)
            notify("Jukebox", jukeboxMode and "Playlist continua ativada!" or "Jukebox desativada.", "ok")
        end)
        UI.addToggle(mStudio, "Dueto Ao Vivo (Qualquer Jogador)", "Ouve o piano de qualquer player (mesmo sem menu) e acompanha na oitava", false, function(v)
            if S.AutoAccompany then
                S.AutoAccompany:setEnabled(v, notify)
            end
        end)
        UI.addToggle(mStudio, "Visualizador Synthesia (Falling Notes)", "Painel flutuante com notas neon caindo ao vivo", false, function(v)
            if S.Synthesia then S.Synthesia.setVisible(v) end
        end)
        UI.addToggle(mStudio, "Aura Musical 3D (No Personagem)", "12 barras neon 3D orbitando voce no ritmo do piano", false, function(v)
            if S.MusicalAura then S.MusicalAura:setEnabled(v, notify) end
        end)

        _, setTrainToggle = UI.addToggle(mStudio, "Modo Treino (Teclado Guia)", "Espera voce pressionar a tecla antes de avancar", false, function(v)
            trainActive = v
            if not v or not engine.currentSong then return end
            engine:stop()
            local compiled = S.PianoMod.SheetParser.compileSong(engine.currentSong)
            local evIdx = 1
            local conn
            local function advanceStep()
                while evIdx <= #compiled do
                    local ev = compiled[evIdx]
                    if ev and ev.notes and #ev.notes > 0 then
                        local firstNote = ev.notes[1]
                        local kInfo = S.PianoMod.NoteMapper.midiToKeyInfo(firstNote.midi + engine.transpose)
                        if kInfo then
                            if keyVis[kInfo.midi] then keyVis[kInfo.midi].frame.BackgroundColor3 = S.GetTheme().Success end
                            notify("Treino [" .. tostring(evIdx) .. "/" .. #compiled .. "]", "Pressione: " .. tostring(kInfo.vpChar), "ok")
                            return
                        end
                    end
                    evIdx = evIdx + 1
                end
                if conn then conn:Disconnect() end
                trainActive = false
                if setTrainToggle then setTrainToggle(false) end
                notify("Modo Treino", "Partitura concluida!", "ok")
            end
            conn = Util.Services.UserInputService.InputBegan:Connect(function(inp, gp)
                if not trainActive or gp or not S.Alive() then if conn then conn:Disconnect() end return end
                local ev = compiled[evIdx]
                local firstNote = ev and ev.notes and ev.notes[1]
                local kInfo = firstNote and S.PianoMod.NoteMapper.midiToKeyInfo(firstNote.midi + engine.transpose)
                if kInfo and inp.KeyCode == kInfo.keyCode then
                    if keyVis[kInfo.midi] then keyVis[kInfo.midi].frame.BackgroundColor3 = keyVis[kInfo.midi].base end
                    evIdx = evIdx + 1
                    advanceStep()
                end
            end)
            table.insert(S.Conns, conn)
            advanceStep()
        end)

        -- PARTITURAS & PLAYLISTS
        local songSubTabs = UI.createSubTabs(mSheets, { "Anime", "Melancolicas", "Nostalgicas", "Classicas", "Natal", "Favoritas" })
        local classMap = {
            ["Natal"] = { "Natal" },
            ["Melancolicas"] = { "Melancólicas" },
            ["Nostalgicas"] = { "Nostálgicas" },
            ["Anime"] = { "Anime", "Anime & Jogos" },
            ["Classicas"] = { "Clássicas" }
        }
        local favHolder = songSubTabs["Favoritas"]

        local function rebuildFavSongs()
            for _, ch in ipairs(favHolder:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local count = 0
            for _, song in ipairs(SongLibrary.Songs) do
                if playlists:isFavorite(song.id) then
                    count = count + 1
                    UI.addActionCard(favHolder, song.title, song.artist .. " • " .. tostring(song.bpm) .. " BPM", "Tocar >", function()
                        playSongObj(song)
                    end)
                end
            end
            if count == 0 then
                UI.addInfoCard(favHolder, "Sem partituras favoritas", "Clique em Favoritar ao lado de qualquer partitura.", nil)
            end
        end

        rebuildAllSheets = function()
            for tabLbl, clsList in pairs(classMap) do
                local container = songSubTabs[tabLbl]
                for _, ch in ipairs(container:GetChildren()) do
                    if ch:IsA("GuiObject") then ch:Destroy() end
                end
                for _, song in ipairs(SongLibrary.Songs) do
                    local match = false
                    for _, cName in ipairs(clsList) do
                        if song.class == cName then match = true break end
                    end
                    if match then
                        UI.addActionCard(container, song.title, tostring(song.artist or "") .. " • " .. tostring(song.bpm or 110) .. " BPM", "Tocar >", function()
                            playSongObj(song)
                        end)
                    end
                end
            end
            rebuildFavSongs()
        end
        rebuildAllSheets()

        -- CUSTOM & GRAVADOR
        local function accountNameSafe(acc)
            return (acc and acc.username) or "Usuario"
        end
        local cTitle = UI.addInput(mCustom, "Titulo da partitura custom...")
        local cSheet = UI.addInput(mCustom, "Cole sua VP Sheet aqui (ex: t y u i | [tu] o p)...", true)
        UI.addActionCard(mCustom, "Salvar e Tocar VP Sheet", "Adiciona na biblioteca e toca no Auto-Piano", "Tocar >", function()
            if cSheet.Text:gsub("%s+", "") == "" then notify("Piano", "Cole uma partitura primeiro.", "warn") return end
            local s = playlists:addCustomSong(cTitle.Text ~= "" and cTitle.Text or "Custom VP", accountNameSafe(S.Account), 120, cSheet.Text, "vp")
            playSongObj(s)
        end)
        UI.addActionCard(mCustom, "Gravar / Parar Piano Manual", "Transforma suas teclas no teclado em VP Sheet pronta", "Gravar", function(_, sub, bdg)
            if not pianoRec.recording then
                pianoRec:start()
                sub.Text = "Gravando! Toque as notas e clique novamente."
                bdg.Text = "Parar"
                notify("Gravador", "Gravacao iniciada!", "ok")
            else
                local vp, count = pianoRec:stop()
                cSheet.Text = vp
                sub.Text = "Notas gravadas: " .. tostring(count)
                bdg.Text = "Gravar"
                notify("Gravador", "VP Sheet gerada com " .. tostring(count) .. " notas!", "ok")
            end
        end)
        end -- if mStudio (piano removido)
    end

    -- =========================================================
    -- 9. SCRIPTS & SOCIAL (Editor Lua + Nuvem + Chat Cross-Game + Ranking + Portal)
    -- =========================================================
    function Pages.buildScriptsSocial(page)
        local subs = UI.createSubTabs(page, { "Editor Lua", "Chat & Enquete", "Ranking & Portal" })
        local sEd, sChat, sRank = subs["Editor Lua"], subs["Chat & Enquete"], subs["Ranking & Portal"]

        local scrNameIn = UI.addInput(sEd, "Nome para salvar na biblioteca na nuvem...")
        local scrCodeIn = UI.addInput(sEd, "-- Digite ou cole seu script Luau aqui...\nprint('VELYCH Hub ativo!')", true)
        scrCodeIn.Size = UDim2.new(1, 0, 0, 128)

        local _, setOutCard = UI.addInfoCard(sEd, "Terminal do Editor Lua", "Pronto para executar no cliente.", "IDLE")
        UI.addActionCard(sEd, "Executar Script Agora", "Compila e executa no seu cliente com seguranca", "Executar ▶", function()
            local src = scrCodeIn.Text
            if src:gsub("%s+", "") == "" then return end
            if type(loadstring) ~= "function" then
                setOutCard("Erro", "loadstring indisponivel neste ambiente.", "ERR")
                return
            end
            local fn, compErr = loadstring(src)
            if not fn then
                setOutCard("Erro de Sintaxe", tostring(compErr), "ERR")
                return
            end
            task.spawn(function()
                local ok, runErr = pcall(fn)
                if ok then
                    setOutCard("Executado", "Script finalizado sem erros.", "OK")
                else
                    setOutCard("Erro em Execucao", tostring(runErr), "ERR")
                end
            end)
        end)

        local savedHolder = Instance.new("Frame")
        savedHolder.Size = UDim2.new(1, 0, 0, 0)
        savedHolder.AutomaticSize = Enum.AutomaticSize.Y
        savedHolder.BackgroundTransparency = 1
        savedHolder.ZIndex = 7
        savedHolder.Parent = sEd
        local svLay = Instance.new("UIListLayout")
        svLay.Padding = UDim.new(0, 5)
        svLay.Parent = savedHolder

        local function rebuildSavedScripts()
            for _, ch in ipairs(savedHolder:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end
            local list = profiles.data.savedScripts or {}
            if #list == 0 then
                UI.addInfoCard(savedHolder, "Nenhum script salvo", "Salve scripts para reutilizar e sincronizar na Nuvem.", nil)
                return
            end
            for _, sc in ipairs(list) do
                UI.addActionCard(savedHolder, sc.name, tostring(sc.code or ""):sub(1, 64), "Carregar", function()
                    scrNameIn.Text = tostring(sc.name)
                    scrCodeIn.Text = tostring(sc.code)
                    setOutCard("Carregado", "Script '" .. sc.name .. "' aberto no editor.", "LOAD")
                end)
            end
        end

        UI.addActionCard(sEd, "Salvar na Biblioteca Local & Nuvem", "Armazena ate 20 scripts no seu perfil", "+ Salvar", function()
            local okS, res = profiles:saveScript(scrNameIn.Text, scrCodeIn.Text)
            if okS then
                scrNameIn.Text = ""
                rebuildSavedScripts()
                if S.VelychAI then S.VelychAI.refreshSavedScripts() end
                notify("Scripts", "Script '" .. tostring(res) .. "' salvo!", "ok")
            else
                notify("Scripts", tostring(res), "warn")
            end
        end)
        UI.addSection(sEd, "Scripts Salvos")
        rebuildSavedScripts()

        -- CHAT CROSS-GAME & ENQUETE
        local pollHolder = Instance.new("Frame")
        pollHolder.Size = UDim2.new(1, 0, 0, 0)
        pollHolder.AutomaticSize = Enum.AutomaticSize.Y
        pollHolder.BackgroundTransparency = 1
        pollHolder.ZIndex = 7
        pollHolder.Parent = sChat
        local plLay = Instance.new("UIListLayout")
        plLay.Padding = UDim.new(0, 5)
        plLay.Parent = pollHolder

        local chatHolder = Instance.new("Frame")
        chatHolder.Size = UDim2.new(1, 0, 0, 0)
        chatHolder.AutomaticSize = Enum.AutomaticSize.Y
        chatHolder.BackgroundTransparency = 1
        chatHolder.ZIndex = 7
        chatHolder.Parent = sChat
        local chLay = Instance.new("UIListLayout")
        chLay.Padding = UDim.new(0, 4)
        chLay.Parent = chatHolder

        local function rebuildPoll()
            for _, c in ipairs(pollHolder:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            local pl = S.RemoteConfig and S.RemoteConfig.poll
            if type(pl) ~= "table" or not pl.question then return end
            UI.addSection(pollHolder, "ENQUETE AO VIVO: " .. tostring(pl.question))
            local total = (tonumber(pl.votes1) or 0) + (tonumber(pl.votes2) or 0)
            local p1 = total > 0 and math.floor(((tonumber(pl.votes1) or 0) / total) * 100) or 0
            local p2 = total > 0 and math.floor(((tonumber(pl.votes2) or 0) / total) * 100) or 0
            UI.addActionCard(pollHolder, "1. " .. tostring(pl.op1), string.format("%d votos (%d%%)", tonumber(pl.votes1) or 0, p1), "Votar >", function()
                local ok, dec, err = cloud.votePoll(S.Account, 1)
                if ok and dec and dec.poll then
                    S.RemoteConfig.poll = dec.poll
                    rebuildPoll()
                    notify("Enquete", "Voto computado!", "ok")
                else
                    notify("Enquete", tostring(err or "Erro"), "warn")
                end
            end)
            UI.addActionCard(pollHolder, "2. " .. tostring(pl.op2), string.format("%d votos (%d%%)", tonumber(pl.votes2) or 0, p2), "Votar >", function()
                local ok, dec, err = cloud.votePoll(S.Account, 2)
                if ok and dec and dec.poll then
                    S.RemoteConfig.poll = dec.poll
                    rebuildPoll()
                    notify("Enquete", "Voto computado!", "ok")
                else
                    notify("Enquete", tostring(err or "Erro"), "warn")
                end
            end)
        end

        local _, setChatCard = UI.addInfoCard(sChat, "Chat Cross-Game (Roblox ↔ Web)", "Carregando mensagens...", "ONLINE")
        local function refreshChat()
            local msgs = cloud.fetchChat(S.Account)
            for _, c in ipairs(chatHolder:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            if #msgs == 0 then
                setChatCard("Chat Privado", "Nenhuma mensagem ainda.", "VAZIO")
                return
            end
            setChatCard("Chat Privado (" .. tostring(#msgs) .. " mensagens)", "Atualizado ao vivo", "ONLINE")
            for i = math.max(1, #msgs - 8), #msgs do
                local m = msgs[i]
                local rolePrefix = m.isOwner and "[DONO] " or (m.isVip and "[VIP] " or "")
                local txt = tostring(m.text or "")
                local invPid, invJid, invName = txt:match("^%[INVITE:(%d+):([^:]+):(.+)%]$")
                if invPid and invJid then
                    UI.addActionCard(chatHolder, rolePrefix .. tostring(m.user) .. " convidou!", "Jogo: " .. tostring(invName), "Entrar >", function()
                        universal:queueAutoReinject()
                        pcall(function() Util.Services.TeleportService:TeleportToPlaceInstance(tonumber(invPid), invJid, Util.Services.Players.LocalPlayer) end)
                    end)
                else
                    UI.addInfoCard(chatHolder, rolePrefix .. tostring(m.user) .. " • " .. tostring(m.game), txt, nil)
                end
            end
        end

        local chatIn = UI.addInput(sChat, "Mensagem no Chat Privado (Enter envia)...")
        local function doSendChat()
            local txt = chatIn.Text
            if txt:gsub("%s+", "") == "" then return end
            chatIn.Text = ""
            local ok, _, err = cloud.sendChat(S.Account, S.Detected, txt)
            if ok then
                if stats then stats:recordChat() end
                refreshChat()
            else
                notify("Chat", tostring(err or "Falha ao enviar."), "warn")
            end
        end
        chatIn.FocusLost:Connect(function(enter) if enter then doSendChat() end end)
        UI.addActionCard(sChat, "Enviar / Atualizar Chat", "Converse com outros usuarios e pelo Dashboard Web", "Enviar >", function()
            if chatIn.Text:gsub("%s+", "") ~= "" then doSendChat() else refreshChat() end
        end)
        UI.addActionCard(sChat, "Convidar pro Meu Servidor (Party)", "Envia card clicavel com seu JobId atual", "Convidar >", function()
            if not game.JobId or game.JobId == "" then notify("Party", "Instancia local sem JobId.", "warn") return end
            local msg = string.format("[INVITE:%d:%s:%s]", game.PlaceId, game.JobId, S.Detected.gameName)
            local ok, _, err = cloud.sendChat(S.Account, S.Detected, msg)
            if ok then refreshChat() notify("Party", "Convite enviado!", "ok")
            else notify("Party", tostring(err), "warn") end
        end)

        rebuildPoll()
        task.spawn(refreshChat)
        task.spawn(function()
            while S.Alive() do
                task.wait(8)
                if page.Visible and sChat.Visible then pcall(refreshChat) end
            end
        end)

        -- RANKING & PORTAL
        local rkMode = "minutes"
        local rkHolder = Instance.new("Frame")
        rkHolder.Size = UDim2.new(1, 0, 0, 0)
        rkHolder.AutomaticSize = Enum.AutomaticSize.Y
        rkHolder.BackgroundTransparency = 1
        rkHolder.ZIndex = 7
        rkHolder.Parent = sRank
        local rkLay = Instance.new("UIListLayout")
        rkLay.Padding = UDim.new(0, 5)
        rkLay.Parent = rkHolder

        local function rebuildRanking()
            for _, c in ipairs(rkHolder:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            local data = cloud.fetchRanking()
            local list = data and data[rkMode]
            if type(list) ~= "table" or #list == 0 then
                UI.addInfoCard(rkHolder, "Ranking Global", "Sem registros nesta categoria ainda.", nil)
                return
            end
            for i, row in ipairs(list) do
                local unit = (rkMode == "minutes") and "min" or ((rkMode == "songs") and "musicas" or "msgs")
                UI.addInfoCard(rkHolder, string.format("#%d  %s", i, tostring(row.user)), string.format("%s %s", tostring(math.floor(tonumber(row.v) or 0)), unit), nil)
            end
        end
        UI.addActionCard(sRank, "Categoria do Ranking", "Alterna entre Tempo, Musicas e Mensagens", "Tempo", function(_, _, bdg)
            if rkMode == "minutes" then rkMode = "songs" bdg.Text = "Musicas"
            elseif rkMode == "songs" then rkMode = "msgs" bdg.Text = "Mensagens"
            else rkMode = "minutes" bdg.Text = "Tempo" end
            rebuildRanking()
        end)
        UI.addActionCard(sRank, "Atualizar Ranking Top 10", "Busca placar publico no Cloudflare D1", "Atualizar >", rebuildRanking)
        UI.addSection(sRank, "Portal de Jogos (23+ Jogos Suportados)")
        local pGrid = UI.createGrid(sRank, 48)
        for _, g in ipairs(S.GameDetector.Catalog) do
            local isCur = (g.placeId == game.PlaceId)
            UI.addGridCard(pGrid, g.name, g.category, isCur and "ATUAL" or "IR", isCur, function()
                if isCur then S.SwitchTab(S.Detected.tabName)
                else universal:joinPlace(g.placeId, g.name) end
            end)
        end
    end

    -- =========================================================
    -- 10. IA VELYCH (Central da Assistente Flutuante)
    -- =========================================================
    function Pages.buildVelychAI(page)
        UI.addInfoCard(
            page,
            "IA VELYCH  •  ASSISTENTE INTELIGENTE",
            "Posicao dedicada a direita do menu principal com avatar futurista holografico, voz neural PT-BR (Aoede/Kore/Leda/Zephyr), Autopilot e Executor Lua.",
            S.Account and S.Account.hubToken and "ONLINE" or "OFFLINE"
        )
        UI.addActionCard(page, "Abrir / Fechar Janela da IA", "Exibe a janela independente de conversa a direita do menu", "Abrir >", function()
            if S.VelychAI then S.VelychAI.setPanelOpen(true) end
        end)
        UI.addToggle(page, "Mostrar Personagem Flutuante", "Oculta ou exibe o avatar holografico da IA", true, function(v)
            if S.VelychAI then S.VelychAI.setVisible(v) end
        end)
        UI.addToggle(page, "Voz Neural de Boas-Vindas", "Saudacao falada ao abrir o menu", profiles.data.welcomeVoice ~= false, function(v)
            profiles.data.welcomeVoice = v
            profiles:save()
        end)

        UI.addSection(page, "Comandos Diretos de Voz & Autopilot")
        UI.addActionCard(page, "Parar IA / Autopilot Agora", "Interrompe caminhada ou rota controlada pela IA", "Parar IA", function()
            if S.Autopilot then S.Autopilot:stop() end
            notify("IA Velych", "Autopilot parado!", "warn")
        end)
        UI.addActionCard(page, "Explorar Mapa (Autopilot)", "Faz seu personagem caminhar explorando ao redor", "Explorar", function()
            if S.Autopilot then S.Autopilot:wander(true) end
        end)
        UI.addActionCard(page, "Dancar Agora (Emote)", "Executa animacao / comando de danca", "Dancar", function()
            if S.Autopilot then S.Autopilot:emote("dance") end
        end)
    end

    -- =========================================================
    -- 11. CONFIGURACOES (Tema, Transparencia, Escala, Wallpapers, Atalhos, Nuvem & SOBRE)
    -- =========================================================
    function Pages.buildConfig(page)
        local subs = UI.createSubTabs(page, { "Aparencia", "Wallpapers", "Atalhos", "Nuvem & Sobre" })
        local cApp, cWp, cKeys, cCloud = subs["Aparencia"], subs["Wallpapers"], subs["Atalhos"], subs["Nuvem & Sobre"]

        local thGrid = UI.createGrid(cApp, 46)
        local function renderThemes()
            for _, c in ipairs(thGrid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            for _, tName in ipairs(Themes.Order or { "Velych Neon", "White Frost" }) do
                local pr = Themes.Presets[tName]
                if pr then
                    local isAct = (S.GetTheme().Name == tName)
                    UI.addGridCard(thGrid, tName, pr.DefaultEffect or "NeonOrbs", isAct and "ATIVO" or "USAR", isAct, function()
                        S.ApplyThemeByName(tName, true)
                        renderThemes()
                    end)
                end
            end
        end
        renderThemes()

        UI.addSection(cApp, "Transparencia, Particulas & Escala")
        UI.addSlider(cApp, "Transparencia Glassmorphism", 8, 72, math.floor((profiles.data.uiOpacity or 0.22) * 100), 2, "%", function(v)
            S.SetGlassOpacity(v / 100)
        end)
        UI.addSlider(cApp, "Escala da Interface", 80, 120, math.floor((profiles.data.uiScale or 1.0) * 100), 5, "%", function(v)
            S.SetUiScale(v / 100)
        end)

        local effList = { "NeonOrbs", "Estrelas", "Neve", "Brasas", "Fogos", "Nenhum" }
        UI.addActionCard(cApp, "Efeito de Particulas", "Pool animado no vidro de fundo", profiles.data.bgEffect or "NeonOrbs", function(_, _, bdg)
            local cur = profiles.data.bgEffect or "NeonOrbs"
            local ni = 1
            for i, e in ipairs(effList) do if e == cur then ni = (i % #effList) + 1 break end end
            local chosen = effList[ni]
            S.SetEffect(chosen)
            bdg.Text = chosen
            notify("Particulas", "Efeito alterado para: " .. chosen, "ok")
        end)

        UI.addActionCard(cApp, "Idioma / Language", "Alterna entre Portugues e Ingles na interface", profiles.data.lang or "PT", function(_, _, bdg)
            profiles.data.lang = (profiles.data.lang == "PT") and "EN" or "PT"
            profiles:save()
            bdg.Text = profiles.data.lang
            notify("Idioma", profiles.data.lang == "PT" and "Portugues selecionado!" or "English selected!", "ok")
        end)

        UI.addSection(cApp, "Elementos Visiveis & Som")
        UI.addToggle(cApp, "Active HUD (Lista de Ativos)", "Pills discretas no canto superior direito", profiles.data.activeHud ~= false, function(v)
            profiles.data.activeHud = v
            profiles:save()
            if S.ActiveList then S.ActiveList.setVisible(v and not S.GetStreamerMode()) end
        end)
        UI.addToggle(cApp, "Watermark (FPS / Ping)", "Barra superior central", profiles.data.watermark ~= false, function(v)
            profiles.data.watermark = v
            profiles:save()
            if S.Watermark then S.Watermark.setVisible(v and not S.GetStreamerMode()) end
        end)
        UI.addToggle(cApp, "Mini-Player Flutuante", "Controles de musica no canto inferior esquerdo", profiles.data.miniPlayer ~= false, function(v)
            profiles.data.miniPlayer = v
            profiles:save()
            if S.MiniPlayer then S.MiniPlayer.setVisible(v) end
        end)
        UI.addToggle(cApp, "Modo Streamer (Ocultar Nick)", "Substitui seu usuario por STREAMER na UI", S.GetStreamerMode(), function(v)
            S.SetStreamerMode(v)
        end)
        UI.addToggle(cApp, "Efeitos Sonoros (UI SFX)", "Clique sutil e som nas notificacoes", profiles.data.uiSfx ~= false, function(v)
            profiles.data.uiSfx = v
            profiles:save()
        end)
        UI.addActionCard(cApp, "Restaurar Configuracoes Padrao", "Volta tema Velych Neon, 22% transparencia e escala 100%", "Restaurar", function()
            S.SetGlassOpacity(0.22)
            S.SetUiScale(1.0)
            S.ApplyThemeByName("Velych Neon", true)
            S.SetEffect("NeonOrbs")
            renderThemes()
            notify("Configuracoes", "Padrao VELYCH restaurado!", "ok")
        end)

        -- WALLPAPERS
        local wpGrid = UI.createGrid(cWp, 48)
        local function renderWallpapers()
            for _, c in ipairs(wpGrid:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            for _, wp in ipairs(Themes.Wallpapers) do
                local isAct = (S.GetWallpaper() == wp.name)
                UI.addGridCard(wpGrid, wp.name, wp.desc, isAct and "ATIVO" or "USAR", isAct, function()
                    S.SetWallpaper(wp.name)
                    renderWallpapers()
                    notify("Wallpaper", wp.name .. " aplicado!", "ok")
                end)
            end
        end
        renderWallpapers()

        -- ATALHOS & AUTO-DESTRUICAO
        for _, kb in ipairs({
            { "ToggleMenu", "Abrir / Ocultar Menu" },
            { "PanicHide", "Tecla de Panico (Esconde Tudo)" },
            { "SelfDestruct", "Auto-Destruicao Completa" },
            { "AutoClick", "Auto Clicker Rapido" },
            { "Fly", "Fly Livre [VIP]" },
            { "Noclip", "Noclip [VIP]" },
            { "PlayerEsp", "ESP Master" }
        }) do
            local _, curName = profiles:getKeybind(kb[1])
            UI.addActionCard(cKeys, kb[2], "Pressione uma tecla apos clicar para redefinir", curName, function(_, _, bdg)
                bdg.Text = "Tecla..."
                S.StartCaptureBind(kb[1], bdg)
            end)
        end
        UI.addActionCard(cKeys, "Auto-Destruicao Agora (Self-Destruct)", "Encerra GUI, ESP, sons e conexoes imediatamente", "Destruir", function()
            S.FullCleanup()
        end)

        -- NUVEM & SOBRE
        UI.addToggle(cCloud, "Auto-Backup na Nuvem", "Salva scripts e configuracoes ao encerrar", profiles.data.autoCloudBackup == true, function(v)
            profiles.data.autoCloudBackup = v
            profiles:save()
        end)
        UI.addActionCard(cCloud, "Salvar Backup na Nuvem Agora", "Envia perfil, temas e scripts para Cloudflare D1", "Enviar >", function()
            local ok, err = cloud.saveCloudConfig(S.Account, S.BuildCloudPayload())
            notify("Nuvem", ok and "Backup salvo na nuvem!" or tostring(err), ok and "ok" or "err")
        end)
        UI.addActionCard(cCloud, "Carregar Backup da Nuvem", "Baixa configuracoes, tema e scripts salvos", "Baixar >", function()
            local ok, data, err = cloud.loadCloudConfig(S.Account)
            if not ok or not data then notify("Nuvem", tostring(err), "warn") return end
            S.ApplyCloudPayload(data)
            renderThemes()
            renderWallpapers()
            notify("Nuvem", "Backup restaurado!", "ok")
        end)

        local cfgBox = UI.addInput(cCloud, "Cole um codigo VELYCH1-... para importar...", true)
        UI.addActionCard(cCloud, "Exportar Codigo VELYCH1", "Gera e copia seu perfil completo", "Exportar", function()
            local code = profiles:exportCode({
                theme = S.GetTheme().Name,
                wallpaper = S.GetWallpaper(),
                bgEffect = profiles.data.bgEffect
            })
            cfgBox.Text = code
            if setclipboard then pcall(setclipboard, code) end
            notify("Exportar", "Codigo VELYCH1 copiado!", "ok")
        end)
        UI.addActionCard(cCloud, "Importar Codigo VELYCH1", "Aplica configuracoes e tema do codigo acima", "Importar", function()
            local okI, metaOrErr = profiles:importCode(cfgBox.Text)
            if not okI then notify("Importar", tostring(metaOrErr), "err") return end
            if type(metaOrErr) == "table" then
                if metaOrErr.theme and Themes.Presets[metaOrErr.theme] then
                    S.ApplyThemeByName(metaOrErr.theme, true)
                end
                if metaOrErr.wallpaper then S.SetWallpaper(metaOrErr.wallpaper) end
                if metaOrErr.bgEffect then S.SetEffect(metaOrErr.bgEffect) end
            end
            notify("Importar", "Configuracoes importadas com sucesso!", "ok")
        end)

        UI.addSection(cCloud, "Sobre o Projeto")
        UI.addInfoCard(
            cCloud,
            "VELYCH  •  BEYOND THE LIMITS",
            "Versao: v" .. tostring(S.Version) .. " Modular Edition\nArquitetura: FrostTokens + ParticlePool + AuthLauncher + VelychAI\nServicos: KeyAuth TLS + Cloudflare Workers + D1",
            "OFICIAL"
        )
    end

    -- =========================================================
    -- 12. ADMIN (Exclusivo para Dono verificado no servidor)
    -- =========================================================
    function Pages.buildAdmin(page)
        local subs = UI.createSubTabs(page, { "Controle", "Online", "Moderacao" })
        local aCtrl, aOn, aMod = subs["Controle"], subs["Online"], subs["Moderacao"]

        UI.addToggle(aCtrl, "Simular Modo Free (Preview)", "Testa bloqueios VIP sem alterar sua licenca real", S.GetPreviewFree(), function(v)
            S.SetPreviewFree(v)
            notify("Admin", v and "Simulando modo Free." or "Privilegios de Dono restaurados.", "ok")
        end)
        local annIn = UI.addInput(aCtrl, "Texto do anuncio global (aparece no site e Hub)...")
        UI.addActionCard(aCtrl, "Atualizar Anuncio Global", "Envia para Worker KV", "Publicar", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "anuncio", { texto = annIn.Text })
            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
        end)
        local radT = UI.addInput(aCtrl, "Nome da musica na Radio Global...")
        local radS = UI.addInput(aCtrl, "Roblox Audio ID ou link direto .mp3...")
        UI.addActionCard(aCtrl, "Tocar na Radio Global", "Dispara musica sincronizada para todos", "Tocar", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "radio", { titulo = radT.Text, fonte = radS.Text })
            notify("Radio", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
        end)
        UI.addActionCard(aCtrl, "Pausar Hub (Manutencao ON)", "Bloqueia novos acessos ate reativacao", "Pausar", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "manutencao", { ativo = true })
            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "warn" or "err")
        end)
        UI.addActionCard(aCtrl, "Liberar Hub (Manutencao OFF)", "Restaura acesso normal", "Liberar", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "manutencao", { ativo = false })
            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
        end)

        local onHolder = Instance.new("Frame")
        onHolder.Size = UDim2.new(1, 0, 0, 0)
        onHolder.AutomaticSize = Enum.AutomaticSize.Y
        onHolder.BackgroundTransparency = 1
        onHolder.ZIndex = 7
        onHolder.Parent = aOn
        local onLay = Instance.new("UIListLayout")
        onLay.Padding = UDim.new(0, 5)
        onLay.Parent = onHolder

        UI.addActionCard(aOn, "Atualizar Lista Online", "Consulta sessoes ativas no Cloudflare D1", "Atualizar >", function()
            local ok, dec, err = cloud.ownerOverview(S.Account)
            if not ok or not dec then notify("Admin", tostring(err), "err") return end
            for _, c in ipairs(onHolder:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            for _, s in ipairs(dec.online or {}) do
                UI.addInfoCard(onHolder, tostring(s.hub_user) .. " (" .. tostring(s.roblox) .. ")", tostring(s.game) .. " • " .. tostring(s.executor), "v" .. tostring(s.version or "?"))
            end
        end)

        local modTarget = UI.addInput(aMod, "Nick ou usuario KeyAuth...")
        UI.addActionCard(aMod, "Banir Usuario", "Bloqueia na Blacklist global", "Banir", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "banir", { alvo = modTarget.Text })
            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "warn" or "err")
        end)
        UI.addActionCard(aMod, "Desbanir Usuario", "Remove da Blacklist global", "Desbanir", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "desbanir", { alvo = modTarget.Text })
            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
        end)
        UI.addActionCard(aMod, "Limpar Chat Privado", "Apaga todas as mensagens do Chat no D1", "Limpar", function()
            local ok, dec, err = cloud.ownerAction(S.Account, "limparchat", {})
            notify("Admin", ok and tostring(dec.message) or tostring(err), ok and "ok" or "err")
        end)
        local jidIn = UI.addInput(aMod, "PlaceId:JobId para teleporte direto...")
        UI.addActionCard(aMod, "Entrar no JobId", "Teleporta voce para a instancia informada", "Ir >", function()
            local pid, jid = jidIn.Text:match("^(%d+):(.+)$")
            if pid and jid then
                universal:queueAutoReinject()
                pcall(function() Util.Services.TeleportService:TeleportToPlaceInstance(tonumber(pid), jid, Util.Services.Players.LocalPlayer) end)
            else
                notify("Admin", "Formato esperado: PlaceId:JobId", "warn")
            end
        end)
    end

    return Pages
end