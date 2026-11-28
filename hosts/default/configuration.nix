{
  pkgs,
  inputs,
  lib,
  ...
}: {
  imports = [
    ./hardware-configuration.nix

    inputs.home-manager.nixosModules.default

    # Truly modular (I guess...)
    ../../modules/system/audio/default.nix
    ../../modules/system/dm/default.nix
    ../../modules/system/networking/default.nix
    ../../modules/system/wm/default.nix
    ../../modules/system/graphics/default.nix
    ../../modules/system/services/default.nix
    ../../modules/system/programs/default.nix

    # Not truly modular
    # On purpose (I'm lazy mate)
    ../../modules/system/securities/pam.nix
    ../../modules/system/themes/fonts.nix
  ];

  boot = {
    # Bootloader.
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;

    initrd.luks.devices."luks-9addd389-4e0e-408d-be35-702214e2f5de".device = "/dev/disk/by-uuid/9addd389-4e0e-408d-be35-702214e2f5de";
    kernelParams = ["module_blacklist=mt7921e"];
    kernelModules = ["uinput"];
  };

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
  };

  # Set your time zone.
  time.timeZone = "Asia/Jakarta";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "id_ID.UTF-8";
      LC_IDENTIFICATION = "id_ID.UTF-8";
      LC_MEASUREMENT = "id_ID.UTF-8";
      LC_MONETARY = "id_ID.UTF-8";
      LC_NAME = "id_ID.UTF-8";
      LC_NUMERIC = "id_ID.UTF-8";
      LC_PAPER = "id_ID.UTF-8";
      LC_TELEPHONE = "id_ID.UTF-8";
      LC_TIME = "id_ID.UTF-8";
    };
  };

  # RTKit
  security.rtkit.enable = true;

  hardware = {
    # Xbox Gamepad
    xone.enable = true;
    # xpadneo.enable = true;

    # opentabletdriver needs this.
    uinput.enable = true;

    # Drawing Tablet
    opentabletdriver = {
      enable = true;
      daemon.enable = true;
      blacklistedKernelModules = [
        # Just some examples from the docs.
        "hid-uclogic"
        "wacom"
      ];
    };
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.erine = {
    isNormalUser = true;
    description = "Erine Moira";
    extraGroups = ["networkmanager" "wheel" "docker" "kvm" "dialout"];
    packages = with pkgs; [
      signal-desktop
      vesktop
    ];
    shell = pkgs.nushell;
  };

  home-manager = {
    extraSpecialArgs = {inherit inputs;};
    users = {
      "erine" = import ./home.nix;
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix = {
    extraOptions = ''
      trusted-users = root erine
    '';
    daemonIOSchedClass = "idle";
    daemonCPUSchedPolicy = "idle";
    settings = {
      experimental-features = ["nix-command" "flakes"];
      cores = 4;
      max-jobs = 2;
    };
  };

  # Paket
  environment.systemPackages = with pkgs; [
    zathura
    supergfxctl
    mako
    motrix
    drawio
    gale
    blender
    audacity

    scrcpy
    android-tools

    pavucontrol
    crosspipe

    # Input test thingy
    evtest
    wev

    # Keyring and stuff
    gnome-keyring
    gcr_4

    # Productivity, I guess
    libreoffice
    obsidian
    obsidian-export

    # Image things
    feh
    gimp3-with-plugins
    rapidraw
    krita
    inkscape
    aseprite

    # Browser
    vivaldi

    # Video thing
    kdePackages.kdenlive
    vlc

    # CLI/TUI
    wl-clipboard # Clipboard for Wayland
    zoxide # Better <cd>
    cbonsai # Bonsai tree
    yazi # File manager
    lm_sensors
    bunbun # VERY CUTE!
    peaclock # Clock
    cava # Audio Visualizer
    inputs.curd.packages."${stdenv.hostPlatform.system}".default # Watch anime
    nurl # Generate nix fetcher url
    nix-tree # Interactively browse dependency graphs of Nix derivations
    nix-output-monitor
    fd
    rclone

    # Watch anime together online.
    ani-cli
    syncplay

    # Coding Stuff
    devenv

    dotnet-sdk
    python3

    omnisharp-roslyn
    vscode-langservers-extracted

    nodejs_22
    bun

    # Games
    mindustry-wayland
    inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.osu-lazer-bin
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Uh, gaming utilities
    mangohud
    protonup-ng
    bottles
  ];

  environment = {
    variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
    sessionVariables = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
    };
  };

  # Docker
  virtualisation.docker = {
    enable = true;
  };

  # Polkit
  security.polkit.enable = true;

  netSetup.protonvpn.enable = true;
  svcs = {
    tailscale.enable = true;
    asusd.enable = true;
    actual.enable = true;
  };
  progs.obs = {
    enable = true;
    cudaSupport = true;
    virtualCamera = true;
  };
  graphics = {
    opengl.enable = true;
    cpu = "intel";
    nvidia = {
      vaapiEnable = true;
      stable.enable = true;
    };
  };

  systemd.services.nix-daemon.serviceConfig = {
    Nice = lib.mkForce 15;
    CPUWeight = 5;
    CPUQuota = "70%";
    IOWeight = 5;
    MemoryHigh = "3072M";
    MemoryMax = "4096M";
  };

  services.upower.enable = true;

  nixpkgs.overlays = [
    (final: prev: {
      ani-cli = prev.ani-cli.overrideAttrs (_: {
        version = "4.14";
        src = prev.fetchFromGitHub {
          owner = "pystardust";
          repo = "ani-cli";
          rev = "6803b8a15faafa41cb79271e9a4f7f9c70a53651";
          hash = "sha256-OyCKDN89sBz59+3JncMDyNOq8UMqqjara+A0Owo3oko=";
        };
        postInstall = ''
          wrapProgram $out/bin/ani-cli \
          --prefix PATH : ${prev.lib.makeBinPath [
            prev.curl
            prev.openssl
            prev.fzf
            prev.mpv
            prev.ffmpeg
            prev.aria2
            prev.yt-dlp
          ]}
        '';
      });
    })
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?
}
