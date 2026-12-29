{
  lib,
  outputs,
  ...
}:
let
  host = outputs.nixosConfigurations.desktop;
  cfg = host.config;
  user = cfg.users.users.user;
  hm = cfg.home-manager.users.user;
  esp = cfg.boot.loader.efi.efiSysMountPoint;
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
  hostName = cfg.networking.hostName;
  platform = host.pkgs.stdenv.hostPlatform.system;
  hasWslOptions = host.options ? wsl;
  stateVersion = cfg.system.stateVersion;

  systemdBoot = cfg.boot.loader.systemd-boot.enable;
  canTouchEfiVariables = cfg.boot.loader.efi.canTouchEfiVariables;
  efiSysMountPoint = esp;
  espDevice = cfg.fileSystems.${esp}.device;
  rootDevice = cfg.fileSystems."/".device;
  rootFsType = cfg.fileSystems."/".fsType;
  initrdHasNvme = builtins.elem "nvme" cfg.boot.initrd.availableKernelModules;

  gdm = cfg.services.displayManager.gdm.enable;
  gnome = cfg.services.desktopManager.gnome.enable;
  networkmanager = cfg.networking.networkmanager.enable;
  pipewire = cfg.services.pipewire.enable;
  pipewireAlsa32 = cfg.services.pipewire.alsa.support32Bit;
  rtkit = cfg.security.rtkit.enable;
  printing = cfg.services.printing.enable;

  inputMethod = cfg.i18n.inputMethod.enable;
  inputMethodType = cfg.i18n.inputMethod.type;
  mozc = builtins.elem "ibus-mozc" (map lib.getName cfg.i18n.inputMethod.ibus.engines);
  timeZone = cfg.time.timeZone;
  defaultLocale = cfg.i18n.defaultLocale;
  lcTime = cfg.i18n.extraLocaleSettings.LC_TIME or null;
  xkbLayout = cfg.services.xserver.xkb.layout;

  fonts = builtins.filter (n: builtins.elem n fontNames) [
    "noto-fonts-cjk-sans"
    "bizin-gothic-nf-regular"
  ];
  desktopApps = builtins.filter (n: builtins.elem n systemPackageNames) desktopAppNames;
  docker = cfg.virtualisation.docker.enable;

  mutableUsers = cfg.users.mutableUsers;
  userGroups = lib.sort lib.lessThan (lib.unique user.extraGroups);
  userShell = lib.getName user.shell;
  userDescription = user.description;

  hmGhostty = hm.programs.ghostty.enable;
  hmKitty = hm.programs.kitty.enable;
  hmWezterm = hm.programs.wezterm.enable;
  hmHomeDirectory = hm.home.homeDirectory;
  hmHasNixConfigProfile = hm.home.sessionVariables ? NIX_CONFIG_PROFILE;
}
