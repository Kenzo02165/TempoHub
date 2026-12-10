-- TempoHub v3.5 // Gravador de Piano (converte teclas tocadas em VP Sheet)
return function(Util)
    local PianoRecorder = {}
    PianoRecorder.__index = PianoRecorder

    local KEY_TO_VP = {
        [Enum.KeyCode.One] = { "1", "!" }, [Enum.KeyCode.Two] = { "2", "@" },
        [Enum.KeyCode.Three] = { "3", "3" }, [Enum.KeyCode.Four] = { "4", "$" },
        [Enum.KeyCode.Five] = { "5", "%" }, [Enum.KeyCode.Six] = { "6", "^" },
        [Enum.KeyCode.Seven] = { "7", "7" }, [Enum.KeyCode.Eight] = { "8", "*" },
        [Enum.KeyCode.Nine] = { "9", "(" }, [Enum.KeyCode.Zero] = { "0", "0" },
        [Enum.KeyCode.Q] = { "q", "Q" }, [Enum.KeyCode.W] = { "w", "W" },
        [Enum.KeyCode.E] = { "e", "E" }, [Enum.KeyCode.R] = { "r", "r" },
        [Enum.KeyCode.T] = { "t", "T" }, [Enum.KeyCode.Y] = { "y", "Y" },
        [Enum.KeyCode.U] = { "u", "u" }, [Enum.KeyCode.I] = { "i", "I" },
        [Enum.KeyCode.O] = { "o", "O" }, [Enum.KeyCode.P] = { "p", "P" },
        [Enum.KeyCode.A] = { "a", "a" }, [Enum.KeyCode.S] = { "s", "S" },
        [Enum.KeyCode.D] = { "d", "D" }, [Enum.KeyCode.F] = { "f", "f" },
        [Enum.KeyCode.G] = { "g", "G" }, [Enum.KeyCode.H] = { "h", "H" },
        [Enum.KeyCode.J] = { "j", "J" }, [Enum.KeyCode.K] = { "k", "k" },
        [Enum.KeyCode.L] = { "l", "L" }, [Enum.KeyCode.Z] = { "z", "Z" },
        [Enum.KeyCode.X] = { "x", "x" }, [Enum.KeyCode.C] = { "c", "C" },
        [Enum.KeyCode.V] = { "v", "V" }, [Enum.KeyCode.B] = { "b", "B" },
        [Enum.KeyCode.N] = { "n", "n" }, [Enum.KeyCode.M] = { "m", "m" }
    }

    function PianoRecorder.new()
        local self = setmetatable({}, PianoRecorder)
        self.recording = false
        self.notes = {}
        self._conn = nil
        self._start = 0
        return self
    end

    function PianoRecorder:start()
        self:stop()
        self.notes = {}
        self.recording = true
        self._start = os.clock()
        local uis = Util.Services.UserInputService
        self._conn = uis.InputBegan:Connect(function(inp, gp)
            if not self.recording or gp or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local pair = KEY_TO_VP[inp.KeyCode]
            if not pair then return end
            local shift = uis:IsKeyDown(Enum.KeyCode.LeftShift) or uis:IsKeyDown(Enum.KeyCode.RightShift)
            table.insert(self.notes, {
                t = os.clock() - self._start,
                ch = shift and pair[2] or pair[1]
            })
        end)
    end

    function PianoRecorder:stop()
        self.recording = false
        if self._conn then
            pcall(function() self._conn:Disconnect() end)
            self._conn = nil
        end
        return self:toVpSheet(), #self.notes
    end

    function PianoRecorder:toVpSheet()
        if #self.notes == 0 then return "" end
        local tokens = {}
        local i = 1
        local lastT = self.notes[1].t
        while i <= #self.notes do
            local t0 = self.notes[i].t
            local gap = t0 - lastT
            if #tokens > 0 then
                if gap > 0.75 then table.insert(tokens, "|")
                elseif gap > 0.35 then table.insert(tokens, "-") end
            end
            local chord = { self.notes[i].ch }
            local j = i + 1
            while j <= #self.notes and (self.notes[j].t - t0) < 0.045 do
                table.insert(chord, self.notes[j].ch)
                j = j + 1
            end
            if #chord > 1 then
                table.insert(tokens, "[" .. table.concat(chord) .. "]")
            else
                table.insert(tokens, chord[1])
            end
            lastT = t0
            i = j
        end
        return table.concat(tokens, " ")
    end

    function PianoRecorder:destroy()
        self:stop()
    end

    return PianoRecorder
end
