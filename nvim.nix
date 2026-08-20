# nvim.nix -- LazyVim configuration for NixOS
# Imported by home.nix via `imports = [ ./nvim.nix ];`
{ config, pkgs, ... }:

{
  # ---- Packages needed for LazyVim ----
  home.packages = with pkgs; [
    # CLI tools LazyVim expects
    ripgrep
    fd
    fzf
    lazygit
    tree-sitter        # tree-sitter CLI for compiling parsers

    # Runtimes (needed by some LSP servers and Mason internals)
    python3
    nodejs
    unzip

    # Formatters & linters
    stylua             # Lua formatter
    ruff               # Python linter/formatter

    # ---- Rust toolchain ----
    cargo
    rustc
    rustfmt
    clippy
    rust-analyzer

    # ---- Python LSP ----
    basedpyright
  ];

  # ---- Neovim config files (managed declaratively) ----
  xdg.configFile = {
    # Bootstrap entry point
    "nvim/init.lua".text = ''
      require("config.lazy")
    '';

    # LazyVim + lazy.nvim bootstrap
    "nvim/lua/config/lazy.lua".text = ''
      local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
      if not (vim.uv or vim.loop).fs_stat(lazypath) then
        local lazyrepo = "https://github.com/folke/lazy.nvim.git"
        local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
        if vim.v.shell_error ~= 0 then
          vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
          }, true, {})
          vim.fn.getchar()
          os.exit(1)
        end
      end
      vim.opt.rtp:prepend(lazypath)

      require("lazy").setup({
        spec = {
          { "LazyVim/LazyVim", import = "lazyvim.plugins" },
          { import = "lazyvim.plugins.extras.lang.rust" },
          { import = "lazyvim.plugins.extras.lang.python" },
          { import = "plugins" },
        },
        defaults = {
          lazy = false,
          version = false,
        },
        install = { colorscheme = { "tokyonight", "habamax" } },
        checker = {
          enabled = true,
          notify = false,
        },
        performance = {
          rtp = {
            disabled_plugins = {
              "gzip",
              "tarPlugin",
              "tohtml",
              "tutor",
              "zipPlugin",
            },
          },
        },
      })
    '';

    # Options (loaded before lazy.nvim)
    "nvim/lua/config/options.lua".text = ''
      -- Options are automatically loaded before lazy.nvim startup
      -- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
    '';

    # Keymaps (loaded on VeryLazy)
    "nvim/lua/config/keymaps.lua".text = ''
      -- Keymaps are automatically loaded on the VeryLazy event
      -- Default keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
    '';

    # Autocmds (loaded on VeryLazy)
    "nvim/lua/config/autocmds.lua".text = ''
      -- Autocmds are automatically loaded on the VeryLazy event
      -- Default autocmds: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
    '';

    # Plugin overrides for NixOS compatibility
    "nvim/lua/plugins/nixos.lua".text = ''
      -- NixOS overrides: disable Mason auto-install since all tools come from nixpkgs
      return {
        -- Force-clear Mason's ensure_installed (lang extras try to re-add items)
        {
          "williamboman/mason.nvim",
          opts = function(_, opts)
            opts.ensure_installed = {}
          end,
        },
        -- Prevent mason-lspconfig from auto-installing LSP servers
        {
          "williamboman/mason-lspconfig.nvim",
          opts = function(_, opts)
            opts.ensure_installed = {}
            opts.automatic_installation = false
          end,
        },
        -- Disable hererocks / luarocks since we have python3 from Nix
        {
          "folke/lazy.nvim",
          opts = {
            rocks = {
              enabled = false,
            },
          },
        },
      }
    '';
  };
}
