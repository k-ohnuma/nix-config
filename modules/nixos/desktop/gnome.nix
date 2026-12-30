{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  networking.networkmanager.enable = true;

  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
}
