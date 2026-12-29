-- Rex config, migrated from ~/.tmux.conf and ~/.config/wezterm/wezterm.lua

-- tmux (prefix ctrl+f)
rex.bind("ctrl+f>f", "pane.send_key", { key = "ctrl+f" })
rex.bind("ctrl+f>shift+h", "pane.resize", { amount = 5, direction = "left" })
rex.bind("ctrl+f>shift+j", "pane.resize", { amount = 5, direction = "down" })
rex.bind("ctrl+f>shift+k", "pane.resize", { amount = 5, direction = "up" })
rex.bind("ctrl+f>shift+l", "pane.resize", { amount = 5, direction = "right" })
rex.bind("ctrl+f>ctrl+f", "pane.focus_next")
rex.bind("ctrl+f>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+f>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+f>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+f>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+f>shift+=", "tab_new_stratus_aware") -- defined under Stratus below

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

-- Stratus: in a dispatch session ("🌐 <slug>"), a new tab opens
-- `stratus ssh` into that session's environment instead of a local shell.
-- The env is found in dispatch's state file (env id -> Rex session id);
-- failing that, the slug is used as the env name (dispatch renames envs to it).
local STRATUS_PREFIX = "🌐 "
local DISPATCH_STATE = os.getenv("HOME") .. "/.local/state/dispatch/envs.json"

local function stratus_env_for(session_id, label)
  local f = io.open(DISPATCH_STATE, "r")
  if f ~= nil then
    local ok, state = pcall(rex.json.decode, f:read("*a"))
    f:close()
    if ok and type(state) == "table" then
      for env_id, rec in pairs(state) do
        if type(rec) == "table" and rec.session_id == session_id then return env_id end
      end
    end
  end
  if label ~= nil and label:sub(1, #STRATUS_PREFIX) == STRATUS_PREFIX then
    return label:sub(#STRATUS_PREFIX + 1)
  end
  return nil
end

-- The Stratus env behind the current session, or nil outside dispatch sessions.
local function stratus_env_here(ctx)
  local view = rex.session.view{}
  local label = view and view.label
  if not (label and label:sub(1, #STRATUS_PREFIX) == STRATUS_PREFIX) then return nil end
  return stratus_env_for(ctx.session_id, label)
end

-- Typed into a local shell, so ~/.local/bin is on PATH and the terminal
-- falls back to a local prompt when ssh exits or the env is stopped.
local function stratus_shell(env)
  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = { initial_input = "stratus ssh '" .. env .. "'\n" },
  }
end

rex.action{
  name  = "tab_new_stratus_aware",
  title = "New Tab (SSH into Stratus env in dispatch sessions)",
  run   = function(ctx, args)
    local env = stratus_env_here(ctx)
    if not env then
      rex.client.queue("client.tab.new")
      return
    end
    local w, err = rex.session.new_window{ window_label = "ssh", layout = stratus_shell(env) }
    if err ~= nil then error(err, 0) end
    return { window_id = w.window_id }
  end,
}
rex.bind("cmd+t", "tab_new_stratus_aware")

local SPLIT = {
  right = { "horizontal", "after" }, left = { "horizontal", "before" },
  down  = { "vertical", "after" },   up   = { "vertical", "before" },
}

rex.action{
  name  = "split_stratus_aware",
  title = "Split Pane (SSH into Stratus env in dispatch sessions)",
  args  = { direction = "string" },
  run   = function(ctx, args)
    local dir = args and args.direction or "right"
    local env = SPLIT[dir] and ctx.block_id and stratus_env_here(ctx)
    if not env then
      rex.client.queue("pane.split", { direction = dir })
      return
    end
    local r, err = rex.session.new_split{
      anchor_id = ctx.block_id,
      direction = SPLIT[dir][1],
      side      = SPLIT[dir][2],
      layout    = stratus_shell(env),
      focus     = true,
    }
    if err ~= nil then error(err, 0) end
    return r
  end,
}
for key, dir in pairs{
  ["ctrl+f>shift+\\"] = "right", ["ctrl+f>t"] = "down",
  ["cmd+d"] = "right", ["shift+cmd+d"] = "down",
  ["shift+cmd+right"] = "right", ["shift+cmd+left"] = "left",
  ["shift+cmd+down"] = "down", ["shift+cmd+up"] = "up",
} do
  rex.bind(key, "split_stratus_aware", { direction = dir })
end
