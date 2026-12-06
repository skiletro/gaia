# EACv2 redo guide — the runtime steps this file cannot express.
#
# Declaratively covered here: the CachyOS-signed systemd-boot + kernel,
# lockdown + sig_enforce and the easyanticheat_eos service on every
# boot, and the depmod metadata Nyx's Arch-style module tree lacks. Two
# things are runtime-only; redo them after a firmware reset or on a
# fresh install:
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
# Health check (every boot is an EAC boot):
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
    # Easy Anti-Cheat v2, always on. The nyx module only offers EAC as a
    # specialisation, so this re-declares its recipe at base level: the
    # CachyOS-signed systemd-boot and kernel, the lockdown command line,
    # and the easyanticheat_eos socket service on every boot.
    boot.loader.systemd-boot.enable = true;
    systemd.package = pkgs.systemd_cachyos-eac;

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
    # a CachyOS-signed one.
    boot.kernelPackages = pkgs.linuxPackages_cachyos-eac-bin;

    # EAC v2 boot requirements, on the command line of every boot (what
    # the nyx module put on its specialisation): lockdown integrity,
    # enforced module signatures, IOMMU without passthrough, no kexec.
    boot.kernelParams = [
      "lockdown=integrity"
      "module.sig_enforce=1"
      "intel_iommu=on"
      "iommu.passthrough=0"
      "sysctl.kernel.kexec_load_disabled=1"
    ];
    security.lsm = lib.mkForce ["landlock" "lockdown" "yama" "integrity" "bpf"];

    # Fail evaluation loudly if the kernel stops meeting EAC v2.
    assertions = let
      kernelConfig = config.boot.kernelPackages.kernel.config;
      missing =
        builtins.filter
        (opt: !kernelConfig.isYes opt)
        [
          "EFI_STUB"
          "MODULES"
          "MODULE_SIG"
          "KEXEC_CORE"
          "SECURITYFS"
          "SECURITY_LOCKDOWN_LSM"
          "SECURITY_LANDLOCK"
          "SECURITY_YAMA"
          "INTEGRITY"
          "BPF_LSM"
        ];
    in [
      {
        assertion = missing == [];
        message = "The EAC kernel must enable ${lib.concatMapStringsSep ", " (opt: "CONFIG_${opt}") missing}.";
      }
      {
        assertion = kernelConfig.isYes "INTEL_IOMMU" || kernelConfig.isYes "AMD_IOMMU";
        message = "The EAC kernel must enable CONFIG_INTEL_IOMMU or CONFIG_AMD_IOMMU.";
      }
      {
        assertion = kernelConfig.isEnabled "TCG_TPM";
        message = "The EAC kernel must enable CONFIG_TCG_TPM.";
      }
    ];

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

    # easyanticheat_eos: an abstract-namespace socket that an
    # EAC-protected game connects to; systemd then starts the service
    # binary a game installed at /usr/local/bin. NIX_LD lets the FHS
    # binary run on NixOS, and polkit lets non-sandboxed installers
    # elevate via pkexec.
    security.polkit = {
      enable = true;
      enablePkexecWrapper = true;
    };
    programs.nix-ld = {
      enable = true;
      libraries = [pkgs.systemd pkgs.stdenv.cc.cc.lib];
    };
    # The installer (pkexec-elevated, non-sandboxed launchers) writes its
    # binary and vendor unit drop-ins to these directories.
    systemd.tmpfiles.rules = [
      "d /usr/local/bin 0755 root root -"
      "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"
    ];
    systemd.sockets.easyanticheat_eos = {
      wantedBy = ["sockets.target"];
      socketConfig.ListenSequentialPacket = "@easyanticheat_eos";
    };
    systemd.services.easyanticheat_eos = {
      description = "Easy Anti-Cheat (Epic Online Services)";
      requires = ["easyanticheat_eos.socket"];
      startLimitIntervalSec = 10;
      startLimitBurst = 20;
      unitConfig.ConditionPathExists = "/usr/local/bin/easyanticheat_eos";
      environment = {
        EAC_MODE_SERVICE = "1";
        NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
        NIX_LD_LIBRARY_PATH = lib.makeLibraryPath [pkgs.systemd pkgs.stdenv.cc.cc.lib];
      };
      serviceConfig = {
        ExecStart = "/usr/local/bin/easyanticheat_eos";
        Type = "notify";
        NonBlocking = true;
        TimeoutStartSec = 10;
      };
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
