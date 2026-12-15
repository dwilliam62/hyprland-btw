-- Get default LSP capabilities
local default_capabilities = vim.lsp.protocol.make_client_capabilities()

-- Merge with blink.cmp capabilities
local capabilities = require('blink.cmp').get_lsp_capabilities(default_capabilities)

-- Apply shared capabilities to all LSP servers (NeoVim 0.11+)
vim.lsp.config('*', { capabilities = capabilities })

-- Language Server Protocol (LSP)
require 'servers.lua_ls'()
require 'servers.pyright'()
require 'servers.ts_ls'()
require 'servers.tailwindcss'()
require 'servers.clangd'()
require 'servers.bashls'()
require 'servers.rust_analyzer'()
require 'servers.html'()
require 'servers.cssls'()
require 'servers.nil_ls'()
require 'servers.hyprls'()
require 'servers.gopls'()
require 'servers.zls'()

-- Enable lsp servers
vim.lsp.enable {
  'lua_ls',
  'ts_ls',
  'tailwindcss',
  'clangd',
  'bashls',
  'rust_analyzer',
  'pyright',
  'html',
  'cssls',
  'nil_ls',
  'hyprls',
  'gopls',
  'zls',
}
