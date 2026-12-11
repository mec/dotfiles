-- Stylelint for CSS/SCSS, using the project's stylelint and config.
-- Uses a global stylelint-lsp if installed, otherwise fetches it with npx.
return {
  cmd = vim.fn.executable("stylelint-lsp") == 1
      and { "stylelint-lsp", "--stdio" }
    or { "npx", "-y", "stylelint-lsp", "--stdio" },
  filetypes = { "css", "scss" },
  root_markers = {
    ".stylelintrc", ".stylelintrc.json", ".stylelintrc.yml", ".stylelintrc.yaml",
    ".stylelintrc.js", "stylelint.config.js", "stylelint.config.mjs", "package.json", ".git",
  },
}
