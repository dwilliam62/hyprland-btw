-- ================================================================================================
-- TITLE : cssls (CSS Language Server) LSP Setup
-- ABOUT : Language server for CSS stylesheets
-- LINKS :
--   > github: https://github.com/hrsh7th/vscode-langservers-extracted
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('cssls', {
    cmd = { 'css-languageserver', '--stdio' },
    filetypes = { 'css', 'scss', 'less' },
  })
end
