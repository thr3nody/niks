{
  config,
  lib,
  ...
}: {
  options = {
    audio.pipewire.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enables pipewire.";
    };
  };
  config = lib.mkIf config.audio.pipewire.enable {
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # evaluation warning: `services.pipewire.jack.enable` is deprecated,
      # because it introduces global impurity via `LD_LIBRARY_PATH`.
      # Use the `pw-jack` wrapper from `pipewire.jack` where necessary instead.
      # jack.enable = true;
      extraConfig.pipewire.adjust-sample-rate = {
        "context.properties" = {
          "default.clock.rate" = 48000;
          "default.allowed-rates" = [44100 48000 96000 192000];
          "default.clock.quantum" = 1024;
          "default.clock.min-quantum" = 512;
          "default.clock.max-quantum" = 2048;
        };
      };
      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
      wireplumber.enable = true;
    };
  };
}
