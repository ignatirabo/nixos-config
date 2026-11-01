# home.nix
{ config, pkgs, lib, cline-pkg, zen-browser, ... }:

let
  orca =
    let
      version = "1.4.245";
      src = pkgs.fetchurl {
        url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
        hash = "sha256-uNwzG8ck3gTasysc79OWlUANoVpTAiBUuXaC7a0f+dg=";
      };
      contents = pkgs.appimageTools.extract { pname = "orca"; inherit version src; };
    in
    pkgs.appimageTools.wrapType2 {
      pname = "orca";
      inherit version src;
      extraInstallCommands = ''
        install -Dm444 ${contents}/orca-ide.desktop $out/share/applications/orca-ide.desktop
        install -Dm444 ${contents}/orca-ide.png $out/share/icons/hicolor/512x512/apps/orca-ide.png
        substituteInPlace $out/share/applications/orca-ide.desktop --replace-fail "Exec=AppRun" "Exec=orca"
      '';
    };
in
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
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
    associations.added."x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
  };

  xdg.configFile."mimeapps.list".force = true;

  # Make fonts installed via home.packages discoverable by fontconfig
  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    chromium
    claude-code
    cline-pkg
    gcc
    gh
    git
    glab
    godot
    moonlight-qt
    orca
    qbittorrent
    sone
    telegram-desktop
    uv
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

  # Ghostty terminal emulator
  programs.ghostty = {
    enable = true;

    settings = {
      theme = "Builtin Tango Dark";

      keybind = [
        "alt+t=new_tab"
        "alt+shift+t=prompt_tab_title"
        "alt+d=new_split:right"
        "alt+shift+d=new_split:down"
      ];
    };
  };

  # Default terminal: $TERMINAL for CLI tools, kdeglobals for Plasma
  home.sessionVariables.TERMINAL = "ghostty";
  home.sessionVariables.UV_PYTHON_PREFERENCE = "only-system";

  home.activation.setDefaultTerminal = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${lib.getExe' pkgs.kdePackages.kconfig "kwriteconfig6"} --file kdeglobals --group General --key TerminalApplication ghostty
    $DRY_RUN_CMD ${lib.getExe' pkgs.kdePackages.kconfig "kwriteconfig6"} --file kdeglobals --group General --key TerminalService com.mitchellh.ghostty.desktop
  '';

  # OpenCode
  programs.opencode = {
    enable = true;

    # Optional: Configure OpenCode settings declaratively
    settings = {
      autoupdate = true;
      mcp.godot-ai = {
        type = "local";
        enabled = true;
        command = [
          "${config.home.profileDirectory}/bin/uvx"
          "--isolated"
          "--no-config"
          "--no-env-file"
          "--no-sources"
          "--no-build"
          "--index-strategy" "first-index"
          "--keyring-provider" "disabled"
          "--index" "https://pypi.org/simple"
          "--default-index" "https://pypi.org/simple"
          "--find-links" "https://pypi.org/simple/godot-ai/"
          "--link-mode" "copy"
          "--from" "godot-ai==4.3.1"
          "godot-ai"
          "attach"
          "--port" "8000"
          "--ws-port" "9500"
        ];
      };
      # You can specify your preferred default models here
      # model = "anthropic/claude-sonnet-4-20250514"; 
    };
  };

  # Let Home Manager manage itself
  programs.home-manager.enable = true;
}


