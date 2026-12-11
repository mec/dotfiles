-- Herb language server for HTML+ERB. Linting is on by default; formatting is
-- opt-in per project in .herb.yml.
-- Uses the project's own herb (node_modules), then a global install, and
-- otherwise fetches it with npx (slow the first time, cached after that).
return {
  cmd = function(dispatchers, config)
    local root = config.root_dir or vim.fn.getcwd()
    local local_bin = root .. "/node_modules/.bin/herb-language-server"
    local cmd
    if vim.fn.executable(local_bin) == 1 then
      cmd = { local_bin, "--stdio" }
    elseif vim.fn.executable("herb-language-server") == 1 then
      cmd = { "herb-language-server", "--stdio" }
    else
      cmd = { "npx", "-y", "@herb-tools/language-server", "--stdio" }
    end
    return vim.lsp.rpc.start(cmd, dispatchers, { cwd = root })
  end,
  filetypes = { "eruby" },
  root_markers = { ".herb.yml", "Gemfile", "package.json", ".git" },
}
