# home.nix
{ config, pkgs, lib, cline-pkg, zen-browser, ... }:

{
  imports = [
    ./nvim.nix   # LazyVim / Neovim configuration
  ];

  home.username = "ignatirabo";
  home.homeDirectory = "/home/ignatirabo";

  # This should generally match the stateVersion in your configuration.nix
  home.stateVersion = "26.05";

  # Set Zen as the default browser
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
      "x-scheme-handler/about" = "zen-beta.desktop";
      "x-scheme-handler/unknown" = "zen-beta.desktop";
    };
  };

  # Make fonts installed via home.packages discoverable by fontconfig
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    chromium
    claude-code
    cline-pkg
    gcc
    git
    moonlight-qt
    qbittorrent
    sone
    telegram-desktop
    vlc

    # Nerd Font for terminal icons (lazyvim, starship, etc.)
    nerd-fonts.droid-sans-mono
  ];

  # Kitty terminal emulator
  programs.kitty = {
    enable = true;

    font = {
      name = "DroidSansM Nerd Font";
      size = 14;
    };

    settings = {
      background_opacity = "0.9";
      cursor_shape = "beam";
      confirm_os_window_close = 0;
    };

    extraConfig = ''
      allow_remote_control yes
    '';
  };

  # OpenCode
  programs.opencode = {
    enable = true;

    # Optional: Configure OpenCode settings declaratively
    settings = {
      autoupdate = true;
      # You can specify your preferred default models here
      # model = "anthropic/claude-sonnet-4-20250514"; 
    };
  };

  # Let Home Manager manage itself
  programs.home-manager.enable = true;
}


