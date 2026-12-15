-- ================================================================================================
-- TITLE : lua_ls (Lua Language Server) LSP Setup
-- LINKS :
--   > github: https://github.com/LuaLS/lua-language-server
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('lua_ls', {
    cmd = { 'lua-language-server' },
    settings = {
      Lua = {
        diagnostics = {
          globals = { 'vim', 'hl' },
        },
        workspace = {
          library = {
            vim.fn.expand '$VIMRUNTIME/lua',
            vim.fn.expand '$XDG_CONFIG_HOME' .. '/nvim/lua',
            vim.fn.expand '$HOME/.config/hypr',
          },
        },
      },
    },
  })
end
