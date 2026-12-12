-- VELYCH // UI/MiniPlayer.lua
return function(Util)
    local MiniPlayer = {}

    function MiniPlayer.create(screenGui, THEME, musicPlayer)
        local pill = Instance.new("Frame")
        pill.Name = "Velych_MiniPlayer"
        pill.Size = UDim2.new(0, 280, 0, 38)
        pill.Position = UDim2.new(0, 14, 1, -52)
        pill.BackgroundColor3 = THEME.Bg
        pill.BackgroundTransparency = 0.16
        pill.Active = true
        pill.ZIndex = 55
        pill.Parent = screenGui
        Util.corner(pill, 11)
        local st = Util.stroke(pill, THEME.Border, 1.2, 0.25)

        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.new(0, 16, 0, 16)
        icon.Position = UDim2.new(0, 11, 0.5, -8)
        icon.BackgroundTransparency = 1
        icon.Image = Util.Icons.Music or ""
        icon.ImageColor3 = THEME.Accent2 or THEME.Accent
        icon.ZIndex = 56
        icon.Parent = pill

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -142, 1, 0)
        titleLbl.Position = UDim2.new(0, 33, 0, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = "Sem musica tocando"
        titleLbl.Font = Enum.Font.GothamSemibold
        titleLbl.TextSize = 11
        titleLbl.TextColor3 = THEME.Text
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
        titleLbl.ZIndex = 56
        titleLbl.Parent = pill

        local function makeMiniBtn(txt, xOffset, cb)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(0, 26, 0, 24)
            b.Position = UDim2.new(1, xOffset, 0.5, -12)
            b.BackgroundColor3 = THEME.Card
            b.BackgroundTransparency = 0.2
            b.Text = txt
            b.Font = Enum.Font.GothamBold
            b.TextSize = 11
            b.TextColor3 = THEME.Text
            b.AutoButtonColor = false
            b.ZIndex = 56
            b.Parent = pill
            Util.corner(b, 6)
            b.MouseButton1Click:Connect(cb)
            return b
        end

        local prevBtn = makeMiniBtn("<", -96, function() musicPlayer:prev() end)
        local playBtn = makeMiniBtn(">", -66, function() musicPlayer:togglePause() end)
        local nextBtn = makeMiniBtn(">|", -36, function() musicPlayer:next() end)

        local drag = Util.makeDraggable(pill, pill)

        local function update(track, playing)
            titleLbl.Text = (track and track.title) and tostring(track.title) or "Sem musica tocando"
            playBtn.Text = playing and "||" or ">"
        end

        return {
            frame = pill,
            update = update,
            setVisible = function(v) pill.Visible = v end,
            refreshTheme = function(t)
                pill.BackgroundColor3 = t.Bg
                st.Color = t.Border
                icon.ImageColor3 = t.Accent2 or t.Accent
                titleLbl.TextColor3 = t.Text
                prevBtn.BackgroundColor3 = t.Card
                playBtn.BackgroundColor3 = t.Card
                nextBtn.BackgroundColor3 = t.Card
                prevBtn.TextColor3 = t.Text
                playBtn.TextColor3 = t.Text
                nextBtn.TextColor3 = t.Text
            end,
            destroy = function()
                if drag then drag.destroy() end
                if pill and pill.Parent then pill:Destroy() end
            end
        }
    end

    return MiniPlayer
end