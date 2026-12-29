{
  config,
  pkgs,
  pkgs-unstable,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    "video=Virtual-1:5120x2880@60"
  ];
  boot.initrd.kernelModules = [ "virtio_gpu" ];
  console.keyMap = "pl2";

  environment.systemPackages = with pkgs; [
    htop
    spice
    spice-vdagent
    mesa-demos
    vulkan-tools
  ];

  home-manager.extraSpecialArgs = { inherit pkgs-unstable; };

  networking = {
    hostName = "nixos-vm";
    networkmanager.enable = true;
  };
  nixpkgs.config.allowUnfree = true;

  hardware = {
    graphics.enable = true;
    enableRedistributableFirmware = true;
  };

  i18n = {
    defaultLocale = "pl_PL.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "pl_PL.UTF-8";
      LC_IDENTIFICATION = "pl_PL.UTF-8";
      LC_MEASUREMENT = "pl_PL.UTF-8";
      LC_MONETARY = "pl_PL.UTF-8";
      LC_NAME = "pl_PL.UTF-8";
      LC_NUMERIC = "pl_PL.UTF-8";
      LC_PAPER = "pl_PL.UTF-8";
      LC_TELEPHONE = "pl_PL.UTF-8";
      LC_TIME = "pl_PL.UTF-8";
    };
  };

  services = {
    displayManager.autoLogin = {
      enable = true;
      user = "kpf";
    };
    openssh.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

    };
    printing.enable = true;
    pulseaudio.enable = false;

    xserver = {
      enable = true;

      displayManager.gdm.enable = true;
      desktopManager.gnome.enable = true;
      videoDrivers = [ "modesetting" ];

      xkb = {
        layout = "pl";
        variant = "";
      };
    };
    qemuGuest.enable = true;
    spice-vdagentd.enable = true;
    kanata = {
      enable = true;
      keyboards = {
        vm-keyboard = {
          extraDefCfg = "process-unmapped-keys yes";
          devices = [
            "/dev/input/by-path/pci-0000:00:04.0-usb-0:3:1.0-event-kbd"
          ];
          config = builtins.readFile ./kanata-vm-keyboard.kdb;
        };
      };
    };
  };
  security.rtkit.enable = true;
  programs.zsh.enable = true;

  users.users.kpf = {
    isNormalUser = true;
    description = "Kamil";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      #  thunderbird
    ];
    shell = pkgs.zsh;
  };

  system.stateVersion = "25.05";

  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;
  time.timeZone = "Europe/Warsaw";
}
