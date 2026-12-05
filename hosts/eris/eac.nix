# EACv2 redo guide — the runtime steps this file cannot express.
#
# Declaratively covered here: the CachyOS-signed systemd-boot + kernel in
# every entry, the `eac` specialisation (lockdown, sig_enforce, the
# easyanticheat_eos socket/service) as the unattended default, and the
# depmod metadata Nyx's Arch-style module tree lacks. Two things are
# runtime-only; redo them after a firmware reset or on a fresh install:
#
# 1) Secure Boot enrollment (one-time, physical access):
#      firmware: enable TPM/fTPM and IOMMU, then clear the PK (Setup Mode)
#      sudo sbctl create-keys
#      sudo sbctl enroll-keys -m --yes-this-might-brick-my-machine
#      sudo enroll-cachyos-eac   # CachyOS EAC CA into db; idempotent
#      sudo nixos-rebuild boot --install-bootloader --flake .#eris
#      reboot, then: bootctl status   # "Secure Boot: enabled (user)"
#
# 2) EAC service binary (sandboxed launchers cannot install it; re-fetch
#    when a game update demands a newer build — the URL is rolling):
#      curl -fL https://modules-cdn.eac-prod.on.epicgames.com/service/linux_x64/easyanticheat_eos_setup -o /tmp/easyanticheat_eos_setup
#      sudo install -m 0755 /tmp/easyanticheat_eos_setup /usr/local/bin/easyanticheat_eos
#      sudo systemctl reset-failed easyanticheat_eos.socket easyanticheat_eos.service  # only if trigger-limit-hit
#
# Health check on a booted eac entry:
#      uname -r                                       # *-cachyos-eac
#      cat /sys/kernel/security/lockdown               # [integrity]
#      cat /sys/module/module/parameters/sig_enforce  # Y
#      systemctl is-active easyanticheat_eos.socket   # active
#      tail ~/.cache/com.epicgames.easyanticheat/service.log   # when a game refuses
#
# Recovery: if enrollment ever blocks booting, disable Secure Boot in the
# firmware; every entry boots again and this config is unaffected.
{lib, ...}: {
  nixos = {
    config,
    pkgs,
    ...
  }: {
    # Easy Anti-Cheat v2 (Chaotic-Nyx cachyos-eac): CachyOS-signed
    # systemd-boot + an `eac` specialisation with the signed kernel,
    # lockdown cmdline, and the easyanticheat_eos socket service.
    chaotic.cachyos-eac.enable = true;

    # The signed loader occupies EFI/BOOT/BOOTX64.EFI, which Limine also
    # claims; only this host leaves Limine (core default stays for others).
    boot.loader.limine.enable = lib.mkForce false;

    # 512 MiB ESP budget: a generation costs ~80 MiB (16 MiB kernel +
    # 64 MiB initrd), and the installer garbage-collects before writing,
    # so five generations peak near 400 MiB with comfortable slack.
    # Limine-era files in /boot/limine are not pruned automatically and
    # must be removed once, by hand.
    boot.loader.systemd-boot.configurationLimit = 5;

    # sd-boot's default "keep" trusts the firmware's video mode, which
    # this board selects wrong; "max" picks the highest available mode.
    boot.loader.systemd-boot.consoleMode = "max";

    # Signed daily kernel: once Secure Boot is enforced, the firmware
    # rejects unsigned NixOS-built kernels, so every generation must boot
    # a CachyOS-signed one. Identical to the specialisation's mkDefault,
    # so every boot entry boots the same signed kernel.
    boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;

    # Nyx's repack ships the CachyOS module tree Arch-style: no depmod
    # metadata, because Arch generates it via pacman hooks. nixpkgs'
    # module aggregator only regenerates metadata when extraModulePackages
    # force a real merge, and eris has none, so the stock tree is
    # kmod-unresolvable and the initrd module closure fails on its very
    # first entry. Rebuild the indexes next to the pristine kernel tree;
    # the kernel itself stays the nyx-cache binary untouched.
    system.modulesTree = let
      kernel = config.boot.kernelPackages.kernel;
    in
      lib.mkForce ([
          (pkgs.runCommand "cachyos-eac-module-metadata-${kernel.version}" {
              nativeBuildInputs = [pkgs.kmod];
            } ''
              mkdir -p "$out/lib/modules/${kernel.modDirVersion}"
              for entry in "${kernel}/lib/modules/${kernel.modDirVersion}"/*; do
                ln -s "$entry" "$out/lib/modules/${kernel.modDirVersion}/$(basename "$entry")"
              done
              depmod -b "$out" -a "${kernel.modDirVersion}"
            '')
        ]
        ++ config.boot.extraModulePackages);

    # Make the eac specialisation the unattended default: a sort key
    # lexicographically before the base's "nixos" puts its newest entry
    # first in the menu, and sd-boot boots the first entry unless told
    # otherwise. The base entry stays in the menu as the fallback.
    specialisation.eac.configuration = {
      boot.loader.systemd-boot.sortKey = "eac";
    };

    environment.systemPackages = with pkgs; [
      # keep-sorted start
      heroic # native build: the flatpak sandbox cannot reach the host EAC service
      linux_cachyos-eac-bin.enroll # provides `enroll-cachyos-eac`: appends the CachyOS EAC CA to the UEFI db via sbctl
      sbctl
      # keep-sorted end
    ];
  };
}
