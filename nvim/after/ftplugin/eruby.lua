-- ERB Lint only where the project's bundle has it; elsewhere `bundle exec
-- erb_lint` fails and ALE's erblint handler errors on the output
local lockfile = vim.fs.find("Gemfile.lock", { upward = true, path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)) })[1]
if lockfile and vim.fn.join(vim.fn.readfile(lockfile), "\n"):find("erb_lint", 1, true) then
  vim.b.ale_linters = { "erblint", "cspell" }
end

-- ERB: format with Herb on save, when the project has Herb's formatter on
local buf = vim.api.nvim_get_current_buf()
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("herb_format_" .. buf, { clear = true }),
  buffer = buf,
  callback = function()
    local herb = vim.lsp.get_clients({ bufnr = buf, name = "herb_ls", method = "textDocument/formatting" })
    if #herb > 0 then
      vim.lsp.buf.format({ bufnr = buf, name = "herb_ls", timeout_ms = 2000 })
    end
  end,
})
