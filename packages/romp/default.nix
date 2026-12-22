{
  lib,
  stdenv,
  sources,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  alsa-lib,
  dbus,
  fontconfig,
  libGL,
  libpulseaudio,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  udev,
  vulkan-loader,
  wayland,
  ...
}: let
  runtimeLibraries = [
    alsa-lib
    dbus
    fontconfig
    libGL
    libpulseaudio
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    libxrender
    udev
    vulkan-loader
    wayland
  ];
in
  stdenv.mkDerivation {
    inherit (sources.romp) pname version src;

    nativeBuildInputs = [
      autoPatchelfHook
      dpkg
      makeWrapper
    ];

    buildInputs = [stdenv.cc.cc.lib] ++ runtimeLibraries;

    autoPatchelfIgnoreMissingDeps = ["libsteam_api.so"];

    unpackCmd = "dpkg-deb -x $curSrc .";
    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      install -Dm755 opt/romp/romp $out/libexec/romp/romp
      install -Dm755 opt/romp/romp-runner $out/libexec/romp/romp-runner
      cp -r opt/romp/shaders $out/libexec/romp/shaders

      install -Dm644 usr/share/applications/romp.desktop \
        $out/share/applications/romp.desktop
      install -Dm644 usr/share/icons/hicolor/256x256/apps/romp.png \
        $out/share/icons/hicolor/256x256/apps/romp.png
      install -Dm644 usr/share/metainfo/io.github.rompemu.romp.metainfo.xml \
        $out/share/metainfo/io.github.rompemu.romp.metainfo.xml
      install -Dm644 usr/share/doc/romp/LICENSE $out/share/licenses/romp/LICENSE

      makeWrapper $out/libexec/romp/romp $out/bin/romp \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibraries}
      makeWrapper $out/libexec/romp/romp-runner $out/bin/romp-runner \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibraries}

      runHook postInstall
    '';

    meta = {
      description = "Native player for games from your RomM library";
      homepage = "https://github.com/RompEmu/RomP";
      license = lib.licenses.gpl3Plus;
      platforms = ["x86_64-linux"];
      mainProgram = "romp";
    };
  }
