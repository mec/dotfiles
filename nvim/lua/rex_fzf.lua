-- Run fzf in a Rex pane below Neovim instead of inside it. The pane closes when
-- you pick a result (or press Esc) and Neovim opens the choice. Outside Rex
-- these fall back to fzf-lua.
local M = {}

local running = false

local function in_rex()
  return vim.env.REX_BLOCK and vim.fn.executable("rex") == 1
end

-- run `script` (a shell pipeline ending in fzf) in a Rex pane; call
-- on_choice(line) with the selected line, if any
local function run(script, on_choice)
  if running then return end
  running = true

  local out = vim.fn.tempname()
  local cmd = {
    "rex", "split", "-b", vim.env.REX_BLOCK, "--split=below", "--ratio", "50",
    "-c", vim.fn.getcwd(), "--label", "fzf", "--wait",
    "--", "sh", "-c", script .. " > " .. vim.fn.shellescape(out),
  }

  vim.system(cmd, { text = true }, function(res)
    vim.schedule(function()
      running = false
      local ok, lines = pcall(vim.fn.readfile, out)
      vim.fn.delete(out)
      if ok and lines[1] and lines[1] ~= "" then
        on_choice(lines[1])
      elseif res.code ~= 0 and res.code ~= 1 and res.code ~= 130 then
        -- 1 is fzf's "no match", 130 is Esc
        vim.notify("rex_fzf: " .. (res.stderr or "failed"), vim.log.levels.ERROR)
      end
    end)
  end)
end

-- find files
function M.files()
  if not in_rex() then return require("fzf-lua").files() end
  run(
    "rg --files --hidden --glob '!.git'"
      .. " | fzf --preview 'bat --color=always --theme=base16 --style=numbers {}'",
    function(path) vim.cmd.edit(vim.fn.fnameescape(path)) end
  )
end

-- every line in the project, filtered as you type; opens at the chosen line
function M.grep()
  if not in_rex() then return require("fzf-lua").grep_project() end
  run(
    "rg --with-filename --line-number --no-heading --color=always --smart-case"
      .. " --hidden --glob '!.git' ''"
      .. " | fzf --ansi --delimiter : --nth 3.."
      .. " --preview 'bat --color=always --theme=base16 --style=numbers --highlight-line {2} {1}'"
      .. " --preview-window '+{2}/2'",
    function(line)
      local path, lnum = line:match("^(.-):(%d+):")
      if not path then return end
      vim.cmd.edit(vim.fn.fnameescape(path))
      vim.api.nvim_win_set_cursor(0, { tonumber(lnum), 0 })
      vim.cmd("normal! zz")
    end
  )
end

return M
