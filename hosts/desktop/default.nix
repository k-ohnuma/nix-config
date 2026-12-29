# Host-specific settings for the dual-boot NixOS desktop.
# Settings carried over from the installer's /etc/nixos/configuration.nix
# that this repository's shared modules do not define.
{ userName, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  # The ESP is mounted at /boot (the default efiSysMountPoint) on nvme0n1p5,
  # which is separate from the Windows ESP on nvme0n1p1.
  # NixOS ESP PARTUUID: e7451ff5-fcf1-46ef-9327-b88066e63768
  # (Windows Boot Manager lives on PARTUUID 3ec035db-7eef-48bc-a9b2-e28f2a1f14a9.)
  # Check this before the first switch (see README).

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ja_JP.UTF-8";
    LC_IDENTIFICATION = "ja_JP.UTF-8";
    LC_MEASUREMENT = "ja_JP.UTF-8";
    LC_MONETARY = "ja_JP.UTF-8";
    LC_NAME = "ja_JP.UTF-8";
    LC_NUMERIC = "ja_JP.UTF-8";
    LC_PAPER = "ja_JP.UTF-8";
    LC_TELEPHONE = "ja_JP.UTF-8";
    LC_TIME = "ja_JP.UTF-8";
  };

  services.printing.enable = true;
  security.rtkit.enable = true;
  services.pipewire.alsa.support32Bit = true;

  users.users.${userName}.description = "user";

  # Must stay at the value of the initial install. Do not change.
  system.stateVersion = "26.11";
}
