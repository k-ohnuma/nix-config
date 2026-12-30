{ ... }:
{
  hostName = "desktop";
  platform = "x86_64-linux";
  hasWslOptions = false;
  stateVersion = "26.11";

  systemdBoot = true;
  canTouchEfiVariables = true;
  efiSysMountPoint = "/boot";
  # The NixOS ESP recorded in hosts/desktop/default.nix (not the Windows ESP).
  espDevice = "/dev/disk/by-uuid/44D8-8DAC";
  rootDevice = "/dev/disk/by-uuid/d4e6c209-46ba-436c-8102-1bedf189f1fb";
  rootFsType = "ext4";
  initrdHasNvme = true;

  gdm = true;
  gnome = true;
  networkmanager = true;
  pipewire = true;
  pipewireAlsa32 = true;
  rtkit = true;
  printing = true;

  inputMethod = true;
  inputMethodType = "ibus";
  mozc = true;
  timeZone = "Asia/Tokyo";
  defaultLocale = "en_US.UTF-8";
  lcTime = "ja_JP.UTF-8";
  xkbLayout = "jp";

  fonts = [
    "noto-fonts-cjk-sans"
    "bizin-gothic-nf-regular"
  ];
  desktopApps = [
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
  docker = true;

  mutableUsers = true;
  userGroups = [
    "docker"
    "networkmanager"
    "wheel"
  ];
  userShell = "fish";
  userDescription = "user";

  hmGhostty = true;
  hmKitty = true;
  hmWezterm = true;
  hmHomeDirectory = "/home/user";
  hmHasNixConfigProfile = false;
}
