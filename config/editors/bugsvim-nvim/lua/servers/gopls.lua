-- ================================================================================================
-- TITLE : gopls (Go Language Server) LSP Setup
-- LINKS :
--   > docs   : https://go.dev/gopls
--   > github : https://github.com/golang/tools/tree/master/gopls
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('gopls', {
    cmd = { 'gopls' },
    filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
    root_markers = { 'go.work', 'go.mod', '.git' },
    settings = {
      gopls = {
        completeUnimported = true,
        usePlaceholders = true,
        analyses = {
          unusedparams = true,
          unusedwrite = true,
        },
        hints = {
          assignVariableTypes = true,
          compositeLiteralFields = true,
          compositeLiteralTypes = true,
          constantValues = true,
          parameterNames = true,
          rangeVariableTypes = true,
        },
      },
    },
  })
end
