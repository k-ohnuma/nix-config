{ libx, pkgs, ... }:
{
  fonts.packages = [ (pkgs.callPackage (libx.relativeToRoot "pkgs/bizin-gothic-nf.nix") { }) ];
}
