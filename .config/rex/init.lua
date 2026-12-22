-- Rex config, migrated from ~/.tmux.conf and ~/.config/wezterm/wezterm.lua

-- tmux (prefix ctrl+f)
rex.bind("ctrl+f>f", "pane.send_key", { key = "ctrl+f" })
rex.bind("ctrl+f>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+f>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+f>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+f>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+f>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+f>t", "pane.split", { direction = "down" })
rex.bind("ctrl+f>ctrl+f", "pane.focus_next")
rex.bind("ctrl+f>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+f>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+f>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+f>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+f>shift+=", "client.tab.new")

-- tmux bind -r: repeat mode (ctrl+f r enters; enter/escape leaves)
rex.mode("repeat", { exclusive = true })
rex.bind("ctrl+f>r", "client.mode.enter", { name = "repeat" })
rex.bind("repeat/enter", "client.mode.exit")
rex.bind("repeat/escape", "client.mode.exit")
rex.bind("repeat/shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("repeat/shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("repeat/shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("repeat/shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("repeat/h", "pane.focus", { direction = "left" })
rex.bind("repeat/j", "pane.focus", { direction = "down" })
rex.bind("repeat/k", "pane.focus", { direction = "up" })
rex.bind("repeat/l", "pane.focus", { direction = "right" })

-- Workflows
-- "home": a tab in ~/code with cx on top (65%) and a shell below (35%).
-- Run it with ctrl+f then w, "Open Home" in the palette, or `rex do home`.
rex.action{
  name  = "home",
  title = "Open Home",
  run   = function(ctx, args)
    local shell = "com.superlogical.terminal.shell"
    local dir = os.getenv("HOME") .. "/code"
    local w, err = rex.session.new_window{
      window_label = "home",
      layout = rex.layout.vertical(0.65,
        -- Typed into a normal shell, so the cx alias resolves and the pane
        -- keeps a shell after cx exits.
        rex.layout.block{ flavor = shell, options = { cwd = dir, initial_input = "cx\n" } },
        rex.layout.block{ flavor = shell, options = { cwd = dir } }),
    }
    if err ~= nil then error(err, 0) end
    return { window_id = w.window_id }
  end,
}
rex.bind("ctrl+f>w", "home")
