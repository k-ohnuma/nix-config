{ ... }:
{
  wslEnable = true;
  wslDefaultUser = "user";
  hostName = "wsl";
  userGroups = [ "wheel" ];
  userShell = "fish";
  stateVersion = "26.05";
  gnome = false;
  systemdBoot = false;
  inputMethod = false;
  docker = false;
  desktopApps = [ ];
  bizinFont = false;
}
