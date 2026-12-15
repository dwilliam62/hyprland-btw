-- ================================================================================================
-- TITLE : globals
-- ABOUT : Setting up our global and local leader
-- ================================================================================================

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Perl remote plugins are not used; disable the optional provider so
-- :checkhealth does not warn about the missing Neovim::Ext Perl module.
vim.g.loaded_perl_provider = 0
