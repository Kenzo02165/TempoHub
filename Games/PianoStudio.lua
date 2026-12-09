return function(ctx)
    local UI, page, engine, notify = ctx.UI, ctx.Page, ctx.Engine, ctx.Notify

    UI.addActionCard(page, "Preset: Concerto Expressivo", "Chord Roll 16ms • Sustain 95% • Rubato 8ms", "Aplicar >", function()
        engine.chordRollMs = 16
        engine.sustainScale = 0.95
        engine.humanizeMs = 8
        notify("Piano Studio", "Preset Concerto Expressivo aplicado.", "ok")
    end)

    UI.addActionCard(page, "Preset: Virtuoso Rapido", "Chord Roll 6ms • Sustain 80% • Rubato 2ms", "Aplicar >", function()
        engine.chordRollMs = 6
        engine.sustainScale = 0.80
        engine.humanizeMs = 2
        notify("Piano Studio", "Preset Virtuoso Rapido aplicado.", "ok")
    end)

    UI.addActionCard(page, "Preset: Precisao Mecanica", "Roll 0ms • Sustain 88% • Rubato 0ms", "Aplicar >", function()
        engine.chordRollMs = 0
        engine.sustainScale = 0.88
        engine.humanizeMs = 0
        notify("Piano Studio", "Preset Precisao Mecanica aplicado.", "ok")
    end)
end
