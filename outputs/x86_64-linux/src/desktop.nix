{
  inputs,
  lib,
  libx,
  system,
  vars,
  ...
}@args:
let
  hostName = "desktop";
  userName = "user";
  nixConfigRelativePath = "nix/nix-config";

  modules = {
    nixos-modules = map libx.relativeToRoot [
      "modules/nixos/common"
      "modules/nixos/desktop"
      "hosts/desktop"
    ];
    home-modules = map libx.relativeToRoot [
      "home/hosts/desktop/${userName}.nix"
    ];
  };

  systemArgs =
    modules
    // args
    // {
      inherit
        hostName
        inputs
        lib
        libx
        system
        userName
        nixConfigRelativePath
        vars
        ;
    };
in
{
  nixosConfigurations.${hostName} = libx.nixosSystem systemArgs;
}
