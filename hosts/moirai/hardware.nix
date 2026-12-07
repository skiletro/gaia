{
  inputs,
  lib,
  ...
}: {
  nixos = {
    modulesPath,
    pkgs,
    ...
  }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
      inputs.nixos-apple-silicon.nixosModules.apple-silicon-support
      inputs.asahix.nixosModules.default
    ];

    hardware.asahi = {
      enable = true;
      extractPeripheralFirmware = true;
      avd = {
        enable = true;
        vaapi-support = true;
        codecs = ["all"];
      };
      peripheralFirmwareDirectory = pkgs.requireFile {
        name = "vendorfw";
        hashMode = "recursive";
        hash = "sha256-SzAb/GNueE4DKx3FPfgp6QxXjrnT+tocu0Hz6WsUcvI=";
        message = "Please run 'nix-store --add-fixed sha256 --recursive /boot/vendorfw' to add the firmware.";
      };
      # nix hash path --algo sha256 /boot/vendorfw
    };

    users.users.jamie.extraGroups = ["video"];

    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video %S/class/backlight/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w %S/class/backlight/%k/brightness"
    '';

    # Asahi power defaults: PCIe L1.1/L1.2 substates where both ends support
    # them, and no top-clock floor for realtime threads. Kept before sysinit
    # so power-profiles-daemon's profile handlers see these as the baseline.
    systemd.services.asahi-power-defaults = {
      description = "Apple silicon power defaults";
      wantedBy = ["sysinit.target"];
      before = ["sysinit.target" "shutdown.target"];
      conflicts = ["shutdown.target"];
      unitConfig.DefaultDependencies = false;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        echo powersupersave > /sys/module/pcie_aspm/parameters/policy || true
        ${pkgs.procps}/bin/sysctl -q -w kernel.sched_util_clamp_min_rt_default=0
      '';
    };

    networking.networkmanager = {
      enable = lib.mkForce true;
      wifi.backend = lib.mkForce "iwd";
    };

    boot = {
      extraModprobeConfig = ''
        options hid_apple iso_layout=1
      '';
      loader.efi.canTouchEfiVariables = lib.mkForce false;
      # The 476 MiB ESP also holds the Asahi boot chain (~128 MiB). The
      # limine installer copies a new generation's kernel + initrd (~95 MiB)
      # before pruning old ones, so 2 retained generations peak at ~285 MiB
      # of kernels; 3 would peak at ~380 MiB and ENOSPC on a kernel bump.
      loader.limine.maxGenerations = lib.mkForce 2;
      initrd = {
        availableKernelModules = ["usb_storage"];
        kernelModules = [];
        luks.devices."crypted".device = "/dev/disk/by-uuid/37cf79ca-1c79-4b61-a9d5-a3f8e2741673";
      };
      kernelPackages = lib.mkForce pkgs.linuxPackages_asahi-fairydust;
      kernelModules = [];
      extraModulePackages = [];
    };

    # cryptsetup luksOpen /dev/nvme0n1p5 cryptroot
    # mount -o subvol=@ /dev/mapper/cryptroot /mnt
    # mount -o subvol=@home /dev/mapper/cryptroot /mnt/home
    # mount -o subvol=@nix /dev/mapper/cryptroot /mnt/nix
    # mount /dev/nvme0n1p4 /mnt/boot
    # nixos-enter
    fileSystems = {
      "/" = {
        device = "/dev/mapper/crypted";
        fsType = "btrfs";
        options = ["subvol=@"];
      };
      "/boot" = {
        device = "/dev/disk/by-uuid/81C6-1501";
        fsType = "vfat";
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };
      "/home" = {
        device = "/dev/mapper/crypted";
        fsType = "btrfs";
        options = ["subvol=@home"];
      };
      "/nix" = {
        device = "/dev/mapper/crypted";
        fsType = "btrfs";
        options = ["subvol=@nix"];
      };
      "/.swapvol" = {
        device = "/dev/mapper/crypted";
        fsType = "btrfs";
        options = ["subvol=@swap"];
      };
    };

    swapDevices = [
      {
        device = "/.swapvol/swapfile";
      }
    ];
  };
}
