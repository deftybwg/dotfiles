Step 1: Install System Dependencies on Kali

Before configuring Neovim, install the underlying CLI tools, compilers, and LaTeX packages that these plugins rely on:
Bash

`sudo apt update`

# 1. Core build tools, search tools (for Telescope & fuzzy finding), and LaTeX tools (for VimTeX)
`sudo apt install -y git curl build-essential cmake ripgrep fd-find fzf zathura latexmk texlive-latex-recommended`

Install the Latest Neovim

Kali's default apt repository sometimes carries an older version of Neovim, which can break Treesitter or yazi.nvim. Installing the official prebuilt binary ensures you get the latest version:
   
```
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
rm nvim-linux-x86_64.tar.gz
```
```
# Add Neovim to your PATH (change ~/.zshrc to ~/.bashrc if you use bash)
echo 'export PATH="$PATH:/opt/nvim-linux-x86_64/bin"' >> ~/.zshrc
source ~/.zshrc
```
Install Yazi (the terminal file manager)

yazi.nvim is a wrapper, so the yazi binary must be installed on your system first. You can add Yazi's official APT repo:

```
sudo mkdir -p /usr/share/keyrings
curl -fsSL https://yazi-rs.github.io/builds/yazi-keyring.gpg | sudo tee /usr/share/keyrings/yazi-keyring.gpg >/dev/null
echo 'deb [signed-by=/usr/share/keyrings/yazi-keyring.gpg] https://yazi-rs.github.io/builds/ stable main' | sudo tee /etc/apt/sources.list.d/yazi.list >/dev/null
sudo apt update && sudo apt install -y yazi
```
Step 2: Set Up init.lua with lazy.nvim & Your Plugins

Create your Neovim config directory and init.lua file:
Bash
```
mkdir -p ~/.config/nvim
nvim ~/.config/nvim/init.lua
```
Paste the following configuration into ~/.config/nvim/init.lua.

Note on the fuzzy finder: Telescope is a fuzzy finder itself, and pairing it with telescope-fzf-native.nvim compiles a native C sorter so fuzzy searching across huge directories is instantaneous.
   
```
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
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "lua", "vim", "vimdoc", "bash", "python", "c", "markdown" },
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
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
```
Step 3: Launch & Verify

    Save and quit Neovim (:wq), then reopen it with nvim.

    lazy.nvim will automatically pop up, download all the plugins, compile telescope-fzf-native, and install Treesitter parsers.

    Once it finishes, run :checkhealth inside Neovim to verify there are no missing dependencies.

Quick Keybinding Cheatsheet

(Assuming <leader> is your Space bar)

    Space + ff: Fuzzy find files by name (Telescope + FZF).

    Space + fg: Live fuzzy search text inside files (Ripgrep + Telescope).

    Space + -: Open Yazi in a floating window at your current file's directory.

    :VimtexCompile (or \ll inside a .tex file): Compile LaTeX and open the live-updating PDF in Zathura.

(Tip: Make sure your terminal emulator in Kali—like QTerminal, Kitty, or Alacritty—is using a Nerd Font so icons in Telescope and Yazi render cleanly instead of showing boxes.)
