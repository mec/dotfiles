-- TFLint for Terraform, run as a language server. Install it from TFLint's own
-- Homebrew tap: brew install --cask terraform-linters/tap/tflint
-- Without it, nothing starts.
return {
  cmd = { "tflint", "--langserver" },
  filetypes = { "terraform" },
  root_markers = { ".tflint.hcl", ".terraform", ".git" },
}
