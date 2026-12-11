-- Make the column guides and cursor line just off the background, by blending
-- the background a few percent towards the text colour. Recalculated whenever a
-- colour scheme loads, so it works with any theme, dark or light.
local M = {}

local GROUPS = { "ColorColumn", "CursorLine" }

-- blend two 0xRRGGBB colours; amount 0 gives `from`, 1 gives `to`
local function blend(from, to, amount)
  local function channel(c, shift) return math.floor(c / 2 ^ shift) % 256 end
  local result = 0
  for _, shift in ipairs({ 16, 8, 0 }) do
    local a, b = channel(from, shift), channel(to, shift)
    result = result + math.floor(a + (b - a) * amount + 0.5) * 2 ^ shift
  end
  return result
end

local function apply(amount)
  local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
  if not (normal.bg and normal.fg) then return end
  local subtle = blend(normal.bg, normal.fg, amount)
  for _, group in ipairs(GROUPS) do
    vim.api.nvim_set_hl(0, group, { bg = subtle })
  end
end

-- opts.amount: how far towards the text colour, 0 to 1 (default 0.06)
function M.setup(opts)
  local amount = (opts and opts.amount) or 0.06
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("subtle_highlights", { clear = true }),
    callback = function() apply(amount) end,
  })
  apply(amount)
end

return M
