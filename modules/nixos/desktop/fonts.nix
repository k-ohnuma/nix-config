{ libx, pkgs, ... }:
{
  fonts.packages = [
    pkgs.noto-fonts-cjk-sans
    pkgs.noto-fonts-cjk-serif
    (pkgs.callPackage (libx.relativeToRoot "pkgs/bizin-gothic-nf.nix") { })
  ];
}
