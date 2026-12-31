-- mise installs the language servers and formatters, so their versions are locked and shared with agents
return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
}
