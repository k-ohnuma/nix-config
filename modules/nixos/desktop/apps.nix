{ pkgs, userName, ... }:
{
  # Desktop apps installed on the native NixOS host
  # (the counterpart of the Homebrew casks in modules/darwin/apps.nix).
  environment.systemPackages = with pkgs; [
    firefox
    google-chrome
    brave
    slack
    keepassxc
    obsidian
    burpsuite
    zap
    httpie-desktop
  ];

  # The module enables the GNOME xdg-desktop-portal support needed for screen sharing.
  programs.zoom-us.enable = true;

  virtualisation.docker.enable = true;

  users.mutableUsers = true;
  users.users.${userName}.extraGroups = [
    "docker"
    "networkmanager"
  ];
}
