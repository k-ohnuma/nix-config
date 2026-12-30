{ pkgs, ... }:
{
  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "en_US.UTF-8";

  # Add Mozc as an input source in GNOME Settings after the first login.
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = [ pkgs.ibus-engines.mozc ];
  };

  # Carried over from the installer's configuration (JIS keyboard).
  services.xserver.xkb = {
    layout = "jp";
    variant = "";
  };
}
