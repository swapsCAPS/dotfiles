-- Ctrl+h/j/k/l moves between Rex panes, and between Neovim splits
-- when Neovim has focus (same as the Kitty + vim-kitty-navigator setup).
local terminal = "com.superlogical.terminal"
local vims = { nvim = true, vim = true, vi = true, view = true }

local function in_vim(ctx)
  local p = rex.block.call(terminal, "process", { block_id = ctx.block_id })
  return p ~= nil and p.foreground ~= nil and vims[p.foreground.name] == true
end

for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+" .. key, function(ctx)
    if in_vim(ctx) then
      return false -- let the key through to Neovim
    end
    rex.session.focus_direction{ direction = dir }
    return true
  end)
end

-- Shift+Cmd+O opens a file path shown in the focused pane, such as one
-- Claude Code just mentioned, in Neovim in a split to the right. With more
-- than one path on screen it asks which, newest first. "path:42" opens at
-- line 42.
local home = os.getenv("HOME") or ""

local function is_file(path)
  local f = io.open(path, "r")
  if f == nil then return false end
  f:close()
  local d = io.open(path .. "/.", "r") -- only opens when path is a directory
  if d ~= nil then d:close() return false end
  return true
end

local function terminal_cwd(block_id)
  local r = rex.block.call(terminal, "pwd", { block_id = block_id })
  if r == nil or r.pwd == nil then return home end
  local path = r.pwd:gsub("^file://[^/]*", "")
  path = path:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)
  return path
end

local function resolve(token, cwd)
  if token:sub(1, 2) == "~/" then return home .. token:sub(2) end
  if token:sub(1, 1) == "/" then return token end
  return cwd .. "/" .. token
end

local function paths_on_screen(block_id, cwd)
  local screen = rex.block.call(terminal, "format", {
    block_id = block_id, trim = true, unwrap = true,
    area = { from = { tag = "active", x = 0, y = 0 } },
  })
  local lines = {}
  for line in (screen.content or ""):gmatch("[^\n]+") do table.insert(lines, line) end

  local found, seen = {}, {}
  for i = #lines, 1, -1 do
    for token in lines[i]:gmatch("[%w%._%-~/+@:]+") do
      token = token:gsub("[%.:,]+$", "")
      local name, line = token:match("^(.-):(%d+)$")
      if name == nil then name, line = token:match("^(.-):(%d+):%d+$") end
      if name == nil then name = token end
      if not name:find("://", 1, true) and (name:find("/", 1, true) or name:find(".", 2, true)) then
        local path = resolve(name, cwd)
        if not seen[path] and is_file(path) then
          seen[path] = true
          table.insert(found, { path = path, shown = name, line = line })
        end
      end
    end
  end
  return found
end

-- Focus can't be set from inside the action: the app moves it back to the
-- pane the action ran from once the action returns, and a queued pane.focus
-- runs before the app knows about the new split. So the new pane focuses
-- itself once its shell is up, then becomes nvim.
local focus_then_nvim = 'rex focus "$REX_BLOCK" >/dev/null 2>&1; exec nvim "$@"'

local function open_in_nvim(ctx, file, cwd)
  local command = { "sh", "-c", focus_then_nvim, "nvim", file.path }
  if file.line then
    command = { "sh", "-c", focus_then_nvim, "nvim", "+" .. file.line, file.path }
  end
  rex.session.new_split{
    anchor_id = ctx.block_id,
    direction = "horizontal",
    side      = "after",
    layout    = rex.layout.block{
      flavor  = "com.superlogical.terminal.shell",
      -- interactive: Homebrew (rex, nvim) is only on PATH via ~/.zshrc
      options = { command = command, cwd = cwd, interactive = true },
    },
  }
end

rex.action{
  name     = "open_path_in_nvim",
  title    = "Open Path from Pane in Neovim…",
  keywords = "vim nvim edit file path open claude",
  run      = function(ctx)
    local cwd = terminal_cwd(ctx.block_id)
    local files = paths_on_screen(ctx.block_id, cwd)

    if #files == 0 then
      local typed = rex.ui.input{ title = "No file paths on screen. Open which file?", value = cwd .. "/" }
      if typed == nil or typed == "" then return end
      files = { { path = resolve(typed, cwd) } }
    end

    local file = files[1]
    if #files > 1 then
      local items = {}
      for i, f in ipairs(files) do
        local shown = f.shown
        if f.line then shown = shown .. ":" .. f.line end
        table.insert(items, { id = tostring(i), title = shown, icon = "document" })
      end
      local picked = rex.ui.pick{ title = "Open in Neovim", placeholder = "Filter paths", items = items }
      if picked == nil then return end
      file = files[tonumber(picked)]
    end

    open_in_nvim(ctx, file, cwd)
  end,
}

rex.bind("shift+cmd+o", "open_path_in_nvim")
