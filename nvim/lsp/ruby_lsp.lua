-- Ruby LSP (gem install ruby-lsp). Also runs RuboCop diagnostics and
-- formatting when the project's bundle includes rubocop.
return {
  cmd = { "ruby-lsp" },
  filetypes = { "ruby", "eruby" },
  root_markers = { "Gemfile", ".git" },
}
