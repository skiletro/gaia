{lib, ...}: {
  requires = ["starship"];

  home-manager = {
    programs = {
      nushell = {
        enable = true;
        extraConfig =
          #nu
          ''
            $env.config = {
              show_banner: false
              completions: {
                external: {
                  enable: true
                }
              }
              highlight_resolved_externals: true
            };
          '';
        loginFile.text =
          # nu
          ''
            ulimit -n 10240 # increase file descriptor limit
          '';
        loadSessionVariables = true;
      };

      nix-your-shell = {
        enable = true;
        enableNushellIntegration = true;
      };

      carapace = {
        enable = true;
        enableNushellIntegration = true;
      };
    };

    stylix.targets.nushell.enable = true;

    home = {
      shell.enableNushellIntegration = true;
      shellAliases = {
        vf = "ssh -p 2200 git.warm.vodka";
        n = "nix";
      };
    };
  };

  nixos = {pkgs, ...}: {
    programs.bash.interactiveShellInit =
      # bash
      ''
        if [ "$TERM" != "dumb" ] && [ -z "$BASH_EXECUTION_STRING" ] && [ "$SHLVL" -le "1" ]; then
          exec ${lib.getExe pkgs.nushell}
        fi
      '';
  };
}
