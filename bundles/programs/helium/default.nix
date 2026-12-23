{
  lib,
  inputs,
  ...
}: {
  nixos = {pkgs, ...}: {
    imports = [inputs.helium.nixosModules.default];

    nixpkgs.overlays = [inputs.helium.overlays.default];

    programs.helium = {
      enable = true;
      # Sandboxes with a private /tmp (e.g. Steam's pressure-vessel) cannot reach
      # Chromium's SingletonSocket in /tmp, so opening a link starts a second
      # Helium instance on the same profile. Keep the socket under $HOME.
      package = pkgs.helium.overrideAttrs (old: {
        postFixup =
          (old.postFixup or "")
          + ''
            mv "$out/bin/helium" "$out/bin/.helium-launcher"
            cat > "$out/bin/helium" <<'EOF'
            #!${pkgs.runtimeShell} -e
            export TMPDIR="$HOME/.cache/helium"
            ${pkgs.coreutils}/bin/mkdir -p -m 700 "$TMPDIR"
            exec ${placeholder "out"}/bin/.helium-launcher "$@"
            EOF
            chmod +x "$out/bin/helium"
          '';
      });
      flags = [
        "--ozone-platform-hint=auto"
        "--enable-features=WaylandUnscaledTouchpadScrolling"
      ];
    };
  };

  home-manager = {
    xdg.mimeApps.defaultApplications = lib.genAttrs [
      "text/html"
      "application/x-mswinurl"
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/about"
      "x-scheme-handler/unknown"
    ] (_: "helium.desktop");
  };
}
