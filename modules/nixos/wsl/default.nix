{ userName, ... }:
{
  wsl = {
    enable = true;
    defaultUser = userName;
  };

  system.stateVersion = "26.05";
}
