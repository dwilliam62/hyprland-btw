-- ================================================================================================
-- TITLE : rust_analyzer LSP Setup
-- LINKS :
--   > github: https://github.com/rust-analyzer/rust-analyzer
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('rust_analyzer', {
    cmd = { 'rust-analyzer' },
    filetypes = { 'rust' },
    root_markers = { 'Cargo.toml', 'rust-project.json', '.git' },
    settings = {
      ['rust-analyzer'] = {
        cargo = { allFeatures = true },
      },
    },
  })
end
