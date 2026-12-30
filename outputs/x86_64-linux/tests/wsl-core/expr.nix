{
  lib,
  outputs,
  ...
}:
let
  host = outputs.nixosConfigurations.wsl;
  cfg = host.config;
  desktopAppNames = [
    "firefox"
    "google-chrome"
    "brave"
    "slack"
    "zoom"
    "keepassxc"
    "obsidian"
    "burpsuite"
    "zap"
    "httpie-desktop"
  ];
  systemPackageNames = map lib.getName cfg.environment.systemPackages;
  fontNames = map lib.getName cfg.fonts.packages;
in
{
  wslEnable = cfg.wsl.enable;
  wslDefaultUser = cfg.wsl.defaultUser;
  hostName = cfg.networking.hostName;
  userGroups = lib.sort lib.lessThan (lib.unique cfg.users.users.user.extraGroups);
  userShell = lib.getName cfg.users.users.user.shell;
  stateVersion = cfg.system.stateVersion;
  gnome = cfg.services.desktopManager.gnome.enable;
  systemdBoot = cfg.boot.loader.systemd-boot.enable;
  inputMethod = cfg.i18n.inputMethod.enable;
  docker = cfg.virtualisation.docker.enable;
  desktopApps = builtins.filter (n: builtins.elem n systemPackageNames) desktopAppNames;
  bizinFont = builtins.elem "bizin-gothic-nf-regular" fontNames;
}
