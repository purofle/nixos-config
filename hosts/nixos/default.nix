{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./base.nix
    ./i18n.nix
    ./font.nix
    ./packages.nix
  ];

  networking.hostName = "nixos";

  boot = {
    kernelParams = [ "pcie_port_pm=off" ];
    loader = {
      grub = {
        enable = true;
        efiSupport = true;
        configurationLimit = 2;
        device = "nodev";
        useOSProber = true;
        default = "saved";
        # SREP 76f1fd7997 (EDK II 202205). Menu patterns are specific to R6CN27WW.
        extraFiles = {
          "EFI/SREP/SREP.efi" = ./srep/SREP.efi;
          "SREP_Config.cfg" = ./srep/SREP_Config.cfg;
        };
        extraEntries = ''
          if [ "$grub_platform" = efi ]; then
            menuentry "SREP - BIOS menus (R6CN27WW)" --id srep-r6cn27ww {
              insmod chain
              search --no-floppy --fs-uuid --set=root 38B8-1C1A
              chainloader /EFI/SREP/SREP.efi
            }
          fi
        '';
      };
      efi = {
        canTouchEfiVariables = true;
      };
    };
  };

  # 指纹识别
  services.fprintd.enable = true;

  # Intel 核显驱动
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 4 * 1024; # 4 GB
    }
  ];
}
