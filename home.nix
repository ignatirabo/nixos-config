# home.nix
{ config, pkgs, lib, cline-pkg, ... }:

{
  home.username = "ignatirabo";
  home.homeDirectory = "/home/ignatirabo";

  # This should generally match the stateVersion in your configuration.nix
  home.stateVersion = "26.05"; 

  # Set Zen as the default browser
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen.desktop";
      "x-scheme-handler/http" = "zen.desktop";
      "x-scheme-handler/https" = "zen.desktop";
      "x-scheme-handler/about" = "zen.desktop";
      "x-scheme-handler/unknown" = "zen.desktop";
    };
  };

  home.packages = with pkgs; [
    cline-pkg 
    git
  ];

  # Let Home Manager manage itself
  programs.home-manager.enable = true;
}
