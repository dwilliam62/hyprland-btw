-- ================================================================================================
-- TITLE : html (HTML Language Server) LSP Setup
-- ABOUT : Language server for HTML markup
-- LINKS :
--   > github: https://github.com/hrsh7th/vscode-langservers-extracted
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('html', {
    cmd = { 'html-languageserver', '--stdio' },
    filetypes = { 'html', 'templ' },
  })
end
