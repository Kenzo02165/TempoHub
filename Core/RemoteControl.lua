-- VELYCH // Core/RemoteControl.lua
-- Controle Remoto pelo Celular (Web <-> Roblox via Cloudflare Worker /remote/state).
return function(Util)
    local Remote = {}
    Remote.__index = Remote

    function Remote.new(S)
        local self = setmetatable({}, Remote)
        self.S = S
        self.enabled = false
        self.lastCmdId = ""
        return self
    end

    function Remote:setEnabled(v)
        self.enabled = (v == true)
        if not self.enabled then return end
        task.spawn(function()
            local base = (Util.Config and Util.Config.RelayUrl) or "https://tempohub-log.pvkis-pdc.workers.dev"
            while self.enabled and self.S.Alive() do
                local lp = Util.Services.Players and Util.Services.Players.LocalPlayer
                local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                local ping = 0
                pcall(function() if lp and lp.GetNetworkPing then ping = math.floor(lp:GetNetworkPing() * 1000 + 0.5) end end)

                local res = Util.requestJson({
                    Url = base .. "/remote/state",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = {
                        user = self.S.Account and self.S.Account.username or "kenzo",
                        game = self.S.Detected and self.S.Detected.gameName or "Roblox",
                        ping = ping,
                        hp = hum and math.floor(hum.Health) or 0,
                        song = (self.S.PianoEngine and self.S.PianoEngine.currentSong and self.S.PianoEngine.currentSong.title) or "Nenhuma",
                        fly = self.S.Universal and self.S.Universal.fly == true,
                        noclip = self.S.Universal and self.S.Universal.noclip == true,
                        esp = self.S.Visuals and self.S.Visuals.cfg.enabled == true,
                        autoclick = self.S.Universal and self.S.Universal.autoClick == true
                    }
                })

                if type(res) == "table" and type(res.cmd) == "table" and res.cmd.id and res.cmd.id ~= self.lastCmdId then
                    self.lastCmdId = tostring(res.cmd.id)
                    local action = tostring(res.cmd.action or "")
                    pcall(function()
                        if action == "fly" then self.S.Universal:setFly(not self.S.Universal.fly)
                        elseif action == "noclip" then self.S.Universal:setNoclip(not self.S.Universal.noclip)
                        elseif action == "esp" then self.S.Visuals.cfg.enabled = not self.S.Visuals.cfg.enabled
                        elseif action == "autoclick" then self.S.Universal:setAutoClick(not self.S.Universal.autoClick)
                        elseif action == "fps_boost" then self.S.Universal:applyFpsBoost()
                        elseif action == "piano_stop" and self.S.PianoEngine then self.S.PianoEngine:stop()
                        elseif action == "piano_shuffle" and self.S.PlaySongByObj and #self.S.SongLibrary.Songs > 0 then
                            local pick = self.S.SongLibrary.Songs[math.random(1, #self.S.SongLibrary.Songs)]
                            if pick then self.S.PlaySongByObj(pick) end
                        elseif action == "smartnav_player" and self.S.SmartNav then
                            self.S.SmartNav:goToNearestPlayer(self.S.Notify)
                        elseif action == "chat" and type(res.cmd.text) == "string" and res.cmd.text ~= "" then
                            local msg = tostring(res.cmd.text):sub(1, 180)
                            local tcs = game:GetService("TextChatService")
                            local ch = tcs and tcs:FindFirstChild("TextChannels") and tcs.TextChannels:FindFirstChild("RBXGeneral")
                            if ch then
                                pcall(function() ch:SendAsync(msg) end)
                            else
                                local rs = game:GetService("ReplicatedStorage")
                                local ev = rs:FindFirstChild("DefaultChatSystemChatEvents")
                                local say = ev and ev:FindFirstChild("SayMessageRequest")
                                if say then pcall(function() say:FireServer(msg, "All") end) end
                            end
                        elseif action == "rejoin" then
                            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
                        end
                        if self.S.Notify then self.S.Notify("Controle Remoto", "Comando do celular: " .. action, "ok") end
                    end)
                end
                task.wait(2.5)
            end
        end)
    end

    return Remote
end
