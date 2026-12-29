{ lib, outputs, ... }:
{
  userHasBizin = builtins.elem "bizin-gothic-nf-regular" (
    map lib.getName outputs.darwinConfigurations.user.config.fonts.packages
  );
}
