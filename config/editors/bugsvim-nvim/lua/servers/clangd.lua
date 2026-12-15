-- ================================================================================================
-- TITLE : clangd (C/C++ Language Server) LSP Setup
-- LINKS :
--   > website: https://clangd.llvm.org/
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('clangd', {
    cmd = {
      'clangd',
      '--offset-encoding=utf-16',
    },
    filetypes = { 'c', 'cpp' },
  })
end
