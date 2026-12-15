-- ================================================================================================
-- TITLE : nil_ls (Nix Language Server) LSP Setup
-- ABOUT : Language server for Nix package manager
-- LINKS :
--   > github: https://github.com/oxalica/nil
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('nil_ls', {
    cmd = { 'nil' },
    filetypes = { 'nix' },
  })
end
