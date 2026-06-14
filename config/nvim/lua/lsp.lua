-- LSP activation (native 0.11+ API) + diagnostics rendering.
-- Server binaries come from pacman/paru — see packages/ — definitions
-- (cmd/filetypes/root markers) come from the nvim-lspconfig data files.
-- Each server is enabled only when its binary exists, so the config also
-- boots cleanly on machines with a partial toolchain (e.g. the Mac).

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

local servers = {
  lua_ls = "lua-language-server", -- this config + nuclear-option development
  bashls = "bash-language-server", -- rice scripts
  fish_lsp = "fish-lsp", -- fish config (AUR)
  pyright = "pyright-langserver", -- boot/font build scripts
  gopls = "gopls",
  rust_analyzer = "rust-analyzer",
  yamlls = "yaml-language-server", -- k8s manifests
  marksman = "marksman", -- markdown notes/READMEs
}

for server, bin in pairs(servers) do
  if vim.fn.executable(bin) == 1 then vim.lsp.enable(server) end
end

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2 },
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  },
})
