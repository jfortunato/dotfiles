require('config.plugins')
require('config.theme')
require('config.lsp')
require('config.nvim-cmp')

-- Start treesitter for all filetypes
local ts_group = vim.api.nvim_create_augroup("treesitter_autostart", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = ts_group,
  pattern = "*",
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    -- Use nvim-treesitter indentation: https://github.com/nvim-treesitter/nvim-treesitter#indentation
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- Filetype alias: reuse bash parser for zsh
vim.treesitter.language.register("bash", "zsh")
