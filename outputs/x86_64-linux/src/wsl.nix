{
  inputs,
  lib,
  libx,
  system,
  vars,
  ...
}@args:
let
  hostName = "wsl";
  userName = "user";
  nixConfigRelativePath = "nix/nix-config";

  modules = {
    nixos-modules = [
      inputs.nixos-wsl.nixosModules.default
    ]
    ++ map libx.relativeToRoot [
      "modules/nixos/common"
      "modules/nixos/wsl"
    ];
    home-modules = map libx.relativeToRoot [
      "home/hosts/wsl/${userName}.nix"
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
