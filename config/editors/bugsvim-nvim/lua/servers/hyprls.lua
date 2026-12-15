-- ================================================================================================
-- TITLE : hyprls (Hyprland Language Server) LSP Setup
-- ABOUT : Language server for Hyprland window manager configuration
-- LINKS :
--   > github: https://github.com/hyprwm/hyprland-protocols
-- ================================================================================================

--- @return nil
return function()
  vim.lsp.config('hyprls', {
    cmd = { 'hyprls' },
    filetypes = { 'hyprland' },
  })
end
