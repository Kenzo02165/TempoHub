return function(Util)
    local MacroMgr = {}
    MacroMgr.__index = MacroMgr

    function MacroMgr.new()
        local self = setmetatable({}, MacroMgr)
        self.recording = false
        self.playing = false
        self.loop = true
        self.speed = 1.0
        self.events = {} -- { { t = sec, kind = "key"|"click", key = KeyCode, down = bool } }
        self._startTick = 0
        self._conns = {}
        self._playId = 0
        self._heldKeys = {}
        return self
    end

    function MacroMgr:startRecording()
        self:stopPlayback()
        self:stopRecording()
        self.events = {}
        self.recording = true
        self._startTick = os.clock()

        local uis = Util.Services.UserInputService
        table.insert(self._conns, uis.InputBegan:Connect(function(inp, gp)
            if not self.recording or gp then return end
            local t = os.clock() - self._startTick
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                table.insert(self.events, { t = t, kind = "key", key = inp.KeyCode, down = true })
            elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local pos = uis:GetMouseLocation()
                table.insert(self.events, { t = t, kind = "click", down = true, x = pos.X, y = pos.Y })
            end
        end))

        table.insert(self._conns, uis.InputEnded:Connect(function(inp, gp)
            if not self.recording or gp then return end
            local t = os.clock() - self._startTick
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                table.insert(self.events, { t = t, kind = "key", key = inp.KeyCode, down = false })
            elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
                local pos = uis:GetMouseLocation()
                table.insert(self.events, { t = t, kind = "click", down = false, x = pos.X, y = pos.Y })
            end
        end))
    end

    function MacroMgr:stopRecording()
        self.recording = false
        for _, c in ipairs(self._conns) do
            pcall(function() c:Disconnect() end)
        end
        self._conns = {}
        return #self.events
    end

    function MacroMgr:startPlayback(onDone)
        if self.recording then self:stopRecording() end
        if #self.events == 0 then return false, "Grave uma macro primeiro." end

        self:stopPlayback()
        self.playing = true
        self._playId = self._playId + 1
        local myId = self._playId
        local vim = Util.Services.VIM

        task.spawn(function()
            repeat
                local lastT = 0
                for _, ev in ipairs(self.events) do
                    if not self.playing or self._playId ~= myId then break end
                    local waitSec = math.max(0, (ev.t - lastT) / math.max(0.2, self.speed))
                    lastT = ev.t
                    if waitSec > 0.005 then task.wait(waitSec) end
                    if not self.playing or self._playId ~= myId then break end

                    if vim then
                        pcall(function()
                            if ev.kind == "key" and ev.key then
                                self._heldKeys[ev.key] = ev.down and true or nil
                                vim:SendKeyEvent(ev.down, ev.key, false, game)
                            elseif ev.kind == "click" then
                                local pos = (ev.x and ev.y) and Vector2.new(ev.x, ev.y) or Util.Services.UserInputService:GetMouseLocation()
                                vim:SendMouseButtonEvent(pos.X, pos.Y, 0, ev.down, game, 1)
                            end
                        end)
                    end
                end
                if self.loop and self.playing and self._playId == myId then
                    task.wait(0.15)
                end
            until (not self.loop) or (not self.playing) or (self._playId ~= myId)

            if self._playId == myId then
                self.playing = false
                if onDone then pcall(onDone) end
            end
        end)

        return true
    end

    function MacroMgr:stopPlayback()
        self.playing = false
        self._playId = self._playId + 1
        local vim = Util.Services.VIM
        if vim then
            for k in pairs(self._heldKeys) do
                pcall(function() vim:SendKeyEvent(false, k, false, game) end)
            end
        end
        self._heldKeys = {}
    end

    function MacroMgr:clear()
        self:stopRecording()
        self:stopPlayback()
        self.events = {}
    end

    function MacroMgr:destroy()
        self:clear()
    end

    return MacroMgr
end
