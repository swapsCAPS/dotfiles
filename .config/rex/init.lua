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
