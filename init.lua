-- Set <Space> as the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Basic editor settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.termguicolors = true

-- 1. Bootstrap lazy.nvim (Plugin Manager)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- 2. Install & Configure Plugins
require("lazy").setup({
  -- TELESCOPE + FZF NATIVE (Fuzzy Finder)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      -- Native C FZF extension for blazing-fast fuzzy finding
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({})
      telescope.load_extension("fzf")

      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Fuzzy find files" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Fuzzy grep text in files" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find open buffers" })
    end,
  },

  -- YAZI.NVIM (Yazi file explorer inside Neovim)
  {
    "mikavilpas/yazi.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>-", "<cmd>Yazi<cr>", desc = "Open Yazi at current file" },
      { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Open Yazi in working directory" },
    },
    opts = {
      open_for_directories = true, -- Replaces netrw when opening a folder
    },
  },

  -- TREESITTER (Syntax highlighting & code parsing)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      require("nvim-treesitter").setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })

      -- Install parsers
      local parsers = {
        "lua",
        "vim",
        "vimdoc",
        "bash",
        "python",
        "c",
        "markdown",
      }

      require("nvim-treesitter").install(parsers)

      -- Enable highlighting
      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
  -- VIMTEX (LaTeX support)
  {
    "lervag/vimtex",
    lazy = false, -- VimTeX should not be lazy-loaded
    init = function()
      -- Use Zathura (installed in Step 1) as the PDF viewer
      vim.g.vimtex_view_method = "zathura"
      vim.g.vimtex_compiler_method = "latexmk"
    end,
  },
})
