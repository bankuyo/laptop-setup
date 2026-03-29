#!/usr/bin/env zsh

# Define the Neovim config directory
NVIM_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

echo "Applying Neovim 0.11+ LSP configuration to $NVIM_CONFIG_DIR..."

# Create the necessary directory structure (idempotent)
mkdir -p "$NVIM_CONFIG_DIR/lua/plugins"

# 1. Create the main init.lua
cat << 'EOF' > "$NVIM_CONFIG_DIR/init.lua"
-- Set leader key before lazy.nvim is loaded
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load plugins from lua/plugins/init.lua
require("lazy").setup("plugins")
EOF

# 2. Create the plugins configuration file
cat << 'EOF' > "$NVIM_CONFIG_DIR/lua/plugins/init.lua"
return {
  -- 1. neo-tree.nvim
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", 
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require("neo-tree").setup({
        close_if_last_window = true,
      })
      vim.keymap.set('n', '<leader>e', ':Neotree toggle<CR>', { desc = 'Toggle Neo-tree' })
      vim.keymap.set('n', '<leader>p', ':Neotree reveal<CR>', { desc = 'Reveal Neo-tree' })
    end
  },

  -- 2. telescope.nvim
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Find files' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Live grep' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Find buffers' })
    end
  },

  -- 3. toggleterm.nvim (with floating lazygit configuration)
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    config = function()
      require("toggleterm").setup({
        direction = "float",
        float_opts = { border = "curved" },
      })

      local Terminal = require('toggleterm.terminal').Terminal
      local lazygit = Terminal:new({
        cmd = "lazygit",
        dir = "git_dir",
        direction = "float",
        float_opts = { border = "curved" },
        on_open = function(term)
          vim.cmd("startinsert!")
          vim.api.nvim_buf_set_keymap(term.bufnr, "n", "q", "<cmd>close<CR>", {noremap = true, silent = true})
        end,
      })

      function _G._lazygit_toggle()
        lazygit:toggle()
      end

      vim.keymap.set("n", "<leader>lg", "<cmd>lua _lazygit_toggle()<CR>", { noremap = true, silent = true, desc = "Toggle Lazygit" })
    end
  },

  -- 4. diffview.nvim
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("diffview").setup({})
      vim.keymap.set('n', '<leader>dv', ':DiffviewOpen<CR>', { desc = 'Open Diffview' })
      vim.keymap.set('n', '<leader>dc', ':DiffviewClose<CR>', { desc = 'Close Diffview' })
    end
  },

  -- 5. nvim-lspconfig (UPDATED FOR NEOVIM 0.11+)
  {
    "neovim/nvim-lspconfig",
    config = function()
      -- Default keymaps for LSP
      vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to definition' })
      vim.keymap.set('n', 'K', vim.lsp.buf.hover, { desc = 'Hover documentation' })
      vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = 'Rename symbol' })
      vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code action' })

      -- Native Neovim 0.11+ LSP setup
      vim.lsp.config('ts_ls', {})
      vim.lsp.enable('ts_ls')

      vim.lsp.config('gopls', {})
      vim.lsp.enable('gopls')
    end
  }
}
EOF

echo "Setup complete! Open Neovim and the deprecation error will be gone."
