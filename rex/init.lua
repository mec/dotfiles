-- Rex config (linked to ~/.config/rex by install.sh).
-- Reload after editing with: rex config reload

-- Pane mode, like Vim's Ctrl-W: ctrl+space enters it, then
--   h/j/k/l            focus the pane left/down/up/right
--   shift+h/j/k/l      move the current pane left/down/up/right
--   s                  split, with the new pane below (like Vim's Ctrl-W s)
--   ctrl+c             close the current pane
--   escape/ctrl+space  leave pane mode
-- It stays on until you leave, so you can press keys in a row; it's exclusive,
-- so other keys don't reach the terminal while it's on.
rex.mode("pane", { exclusive = true })
rex.bind("ctrl+space", "client.mode.enter", { name = "pane" })
rex.bind("pane/ctrl+space", "client.mode.exit")
rex.bind("pane/escape", "client.mode.exit")
rex.bind("pane/s", "pane.split", { direction = "down" })
rex.bind("pane/ctrl+c", "pane.close")

local directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(directions) do
  rex.bind("pane/" .. key, "pane.focus", { direction = direction })
  rex.bind("pane/shift+" .. key, "pane.move", { direction = direction })
end
