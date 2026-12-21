-- vim-test "rex" strategy: run tests in a Rex pane below Neovim, reusing it
-- between runs, and moving focus there so results are visible immediately.
-- Outside Rex it falls back to Neovim's own terminal.
local rex_test_block = nil

local function rex(args)
  return vim.system(vim.list_extend({ "rex" }, args), { text = true }):wait()
end

-- splits a new, focused pane below the anchor
local function open_pane(anchor)
  local res = rex({
    "split", "-b", anchor, "--split=below", "--ratio", "30",
    "-c", vim.fn.getcwd(), "--label", "tests", "--json",
  })
  local ok, data = pcall(vim.json.decode, res.stdout or "")
  local id = ok and type(data) == "table" and data.block_ids and data.block_ids[1]
  -- never fall back to sending into Neovim's own pane
  if res.code ~= 0 or not id or id == anchor then
    vim.notify("vim-test: couldn't open a Rex pane: " .. (res.stderr or ""), vim.log.levels.ERROR)
    return nil
  end
  return id
end

local function close_pane()
  if rex_test_block then
    rex({ "block", "close", rex_test_block })
    rex_test_block = nil
  end
end

local function strategy(cmd)
  local anchor = vim.env.REX_BLOCK
  if not anchor or vim.fn.executable("rex") == 0 then
    return vim.fn["test#strategy#neovim"](cmd)
  end

  -- reuse the pane if it's still open (focusing it); open a new one otherwise
  if not rex_test_block or rex({ "block", "inspect", rex_test_block }).code ~= 0 then
    rex_test_block = open_pane(anchor)
    if not rex_test_block then return end
  else
    rex({ "focus", rex_test_block })
  end

  rex({ "send", "-b", rex_test_block, cmd })
  rex({ "send-key", "-b", rex_test_block, "enter" })
end

return { strategy = strategy, close_pane = close_pane }
