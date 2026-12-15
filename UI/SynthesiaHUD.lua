-- VELYCH // UI/SynthesiaHUD.lua
-- Visualizador flutuante estilo Synthesia (Falling Notes Neon) sincronizado com o PianoEngine.
return function(Util)
    local Syn = {}

    function Syn.create(screenGui, engine)
        local win = Instance.new("Frame")
        win.Name = "Velych_SynthesiaHUD"
        win.Size = UDim2.new(0, 440, 0, 178)
        win.Position = UDim2.new(0.5, -220, 0, 56)
        win.BackgroundColor3 = Color3.fromRGB(13, 12, 24)
        win.BackgroundTransparency = 0.08
        win.ClipsDescendants = true
        win.Visible = false
        win.Active = true
        win.ZIndex = 65
        win.Parent = screenGui
        Util.corner(win, 12)
        Util.stroke(win, Color3.fromRGB(139, 92, 246), 1.4, 0.18)
        Util.makeDraggable(win, win)

        local hdr = Instance.new("TextLabel")
        hdr.Size = UDim2.new(0.6, 0, 0, 22)
        hdr.Position = UDim2.new(0, 12, 0, 4)
        hdr.BackgroundTransparency = 1
        hdr.Text = "VELYCH SYNTHESIA  •  LIVE"
        hdr.Font = Enum.Font.GothamBlack
        hdr.TextSize = 10
        hdr.TextColor3 = Color3.fromRGB(192, 132, 252)
        hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.ZIndex = 66
        hdr.Parent = win

        local comboLbl = Instance.new("TextLabel")
        comboLbl.Size = UDim2.new(0.38, -12, 0, 22)
        comboLbl.Position = UDim2.new(0.62, 0, 0, 4)
        comboLbl.BackgroundTransparency = 1
        comboLbl.Text = "Notas: 0"
        comboLbl.Font = Enum.Font.GothamBold
        comboLbl.TextSize = 10
        comboLbl.TextColor3 = Color3.fromRGB(52, 211, 153)
        comboLbl.TextXAlignment = Enum.TextXAlignment.Right
        comboLbl.ZIndex = 66
        comboLbl.Parent = win

        local stage = Instance.new("Frame")
        stage.Size = UDim2.new(1, -16, 1, -34)
        stage.Position = UDim2.new(0, 8, 0, 28)
        stage.BackgroundColor3 = Color3.fromRGB(9, 8, 17)
        stage.ClipsDescendants = true
        stage.ZIndex = 66
        stage.Parent = win
        Util.corner(stage, 8)
        Util.stroke(stage, Color3.fromRGB(56, 50, 92), 1, 0.3)

        local noteCount = 0

        local function spawnNote(midi, isBlack)
            if not win.Visible then return end
            noteCount = noteCount + 1
            comboLbl.Text = "Notas: " .. tostring(noteCount)

            local norm = math.clamp((tonumber(midi) or 60) - 36, 0, 60) / 60
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(0, isBlack and 5 or 7, 0, 22)
            bar.Position = UDim2.new(norm, -3, 1, -4)
            bar.BackgroundColor3 = isBlack and Color3.fromRGB(217, 70, 239) or Color3.fromRGB(139, 92, 246)
            bar.BorderSizePixel = 0
            bar.ZIndex = 67
            bar.Parent = stage
            Util.corner(bar, 3)

            Util.tween(bar, 0.95, {
                Position = UDim2.new(norm, -3, 0, -24),
                BackgroundTransparency = 0.65
            }, Enum.EasingStyle.Linear)
            task.delay(0.98, function()
                if bar and bar.Parent then bar:Destroy() end
            end)
        end

        return {
            frame = win,
            spawnNote = spawnNote,
            setVisible = function(v)
                win.Visible = (v == true)
                if not win.Visible then noteCount = 0 end
            end,
            destroy = function()
                if win and win.Parent then win:Destroy() end
            end
        }
    end

    return Syn
end
