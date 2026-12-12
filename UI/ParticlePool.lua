-- VELYCH // UI/ParticlePool.lua
-- Pool pre-alocado de particulas Glassmorphism (zero GC churn por frame).
return function(Util)
    local ParticlePool = {}

    function ParticlePool.attach(parent, opts)
        local THEME = opts.Theme
        local getModeFn = opts.GetMode or function() return THEME.DefaultEffect or "NeonOrbs" end
        local isEnabledFn = opts.IsEnabled or function() return true end
        local isAliveFn = opts.IsAlive or function() return true end
        local poolSize = opts.Count or 26

        local layer = Instance.new("Frame")
        layer.Name = "Velych_ParticleLayer"
        layer.Size = UDim2.new(1, 0, 1, 0)
        layer.BackgroundTransparency = 1
        layer.ClipsDescendants = true
        layer.ZIndex = opts.ZIndex or 22
        layer.Parent = parent

        local nodes = {}
        for i = 1, poolSize do
            local dot = Instance.new("Frame")
            dot.BorderSizePixel = 0
            dot.Visible = false
            dot.ZIndex = layer.ZIndex
            dot.Parent = layer
            Util.corner(dot, 12)
            nodes[i] = {
                frame = dot,
                x = math.random(5, 95) / 100,
                y = math.random(5, 95) / 100,
                vx = (math.random() - 0.5) * 0.04,
                vy = -(math.random() * 0.05 + 0.02),
                sz = math.random(2, 5),
                phase = math.random() * math.pi * 2,
                speed = math.random(8, 18) / 10,
                tintIdx = (i % 3)
            }
        end

        local activeTheme = THEME
        local rsConn = Util.Services.RunService.RenderStepped:Connect(function(dt)
            if not (isAliveFn() and layer and layer.Parent) then return end
            local mode = getModeFn()
            local show = (mode ~= "Nenhum") and isEnabledFn() and parent.Visible
            layer.Visible = show
            if not show then return end

            local stepDt = math.min(dt, 0.05)
            local now = os.clock()

            for _, n in ipairs(nodes) do
                local f = n.frame
                f.Visible = true
                if mode == "Brasas" then
                    n.y = n.y - (n.speed * 0.08 * stepDt)
                    n.x = n.x + math.sin(now * 2 + n.phase) * 0.015 * stepDt
                    if n.y < -0.04 then n.y = 1.04 n.x = math.random(5, 95) / 100 end
                    f.Size = UDim2.new(0, n.sz, 0, n.sz)
                    f.Position = UDim2.new(math.clamp(n.x, 0.02, 0.98), 0, n.y, 0)
                    f.BackgroundColor3 = (n.tintIdx == 0) and Color3.fromRGB(255, 118, 52) or Color3.fromRGB(255, 195, 74)
                    f.BackgroundTransparency = 0.25 + 0.45 * math.abs(math.sin(now * 2 + n.phase))
                elseif mode == "Fogos" or mode == "Estrelas" then
                    f.Size = UDim2.new(0, math.max(2, n.sz - 1), 0, math.max(2, n.sz - 1))
                    f.Position = UDim2.new(n.x, 0, n.y, 0)
                    local palCol = (n.tintIdx == 0) and activeTheme.Accent
                        or ((n.tintIdx == 1) and (activeTheme.Accent2 or activeTheme.Accent) or Color3.fromRGB(238, 236, 255))
                    f.BackgroundColor3 = palCol
                    f.BackgroundTransparency = 0.28 + 0.62 * (0.5 + 0.5 * math.sin(now * n.speed * 1.4 + n.phase))
                elseif mode == "Neve" then
                    n.y = n.y + (n.speed * 0.07 * stepDt)
                    n.x = n.x + math.sin(now + n.phase) * 0.012 * stepDt
                    if n.y > 1.04 then n.y = -0.04 n.x = math.random(5, 95) / 100 end
                    f.Size = UDim2.new(0, n.sz, 0, n.sz)
                    f.Position = UDim2.new(math.clamp(n.x, 0.02, 0.98), 0, n.y, 0)
                    f.BackgroundColor3 = Color3.fromRGB(242, 248, 255)
                    f.BackgroundTransparency = 0.35 + 0.25 * math.sin(now + n.phase)
                else
                    -- NeonOrbs (padrao VELYCH: orbes flutuantes sutis roxo/violeta/cristal)
                    n.y = n.y + (n.vy * stepDt)
                    n.x = n.x + (n.vx * stepDt)
                    if n.y < -0.05 then n.y = 1.05 n.x = math.random(5, 95) / 100 end
                    if n.x < -0.03 then n.x = 1.03 elseif n.x > 1.03 then n.x = -0.03 end
                    local sz = (n.tintIdx == 0) and (n.sz + 2) or n.sz
                    f.Size = UDim2.new(0, sz, 0, sz)
                    f.Position = UDim2.new(n.x, 0, n.y, 0)
                    f.BackgroundColor3 = (n.tintIdx == 0) and activeTheme.Accent
                        or ((n.tintIdx == 1) and (activeTheme.Accent2 or activeTheme.Accent) or Color3.fromRGB(236, 232, 255))
                    f.BackgroundTransparency = 0.42 + 0.38 * (0.5 + 0.5 * math.sin(now * n.speed + n.phase))
                end
            end
        end)

        return {
            layer = layer,
            refreshTheme = function(t) activeTheme = t end,
            destroy = function()
                if rsConn then pcall(function() rsConn:Disconnect() end) rsConn = nil end
                if layer and layer.Parent then layer:Destroy() end
            end
        }
    end

    return ParticlePool
end