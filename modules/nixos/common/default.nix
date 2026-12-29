{
  hostName,
  pkgs,
  userName,
  ...
}:
{
  imports = [ ../../base ];

  networking.hostName = hostName;

  users.users.${userName} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
}
