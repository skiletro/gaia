_: {
  requires = ["omp"];

  home-manager = {
    lib,
    pkgs,
    ...
  }: let
    commitMessages = pkgs.writers.writeNu "omp-commit-messages" ''
      let staged = (^git diff --cached --quiet | complete)
      if $staged.exit_code == 0 {
        print --stderr "No staged changes to describe."
        exit 1
      }

      let recent = ((^git log -8 '--pretty=%s' | complete).stdout | str trim)
      let diff = (^git diff --cached --no-color | complete).stdout

      let prompt = ([
        "Generate 5 alternative git commit subject lines for the staged changes below."
        "Rules:"
        "- Conventional Commits format: type(scope): summary (scope optional)."
        "- Imperative mood, lowercase summary, no trailing period, max 72 characters."
        '- Output exactly 5 lines, each starting with "MSG: " followed by the commit subject.'
        "- No other text, numbering, bullets, quotes, or code fences."
        ""
        "Repository style examples:"
        $recent
        ""
        "Staged diff:"
        $diff
      ] | str join "\n")

      let result = ($prompt | ^omp -p --no-session --no-rules --no-context-files --no-skills --no-extensions --no-lsp --no-tools | complete)
      if $result.exit_code != 0 {
        print --stderr "omp failed to generate commit messages."
        exit 1
      }

      let messages = (
        $result.stdout
        | lines
        | where { |line| $line starts-with "MSG: " }
        | each { |line| $line | str replace --regex '^MSG: ' "" | str trim }
        | where { |line| $line != "" }
        | take 5
      )

      if ($messages | is-empty) {
        print --stderr "omp returned no commit messages."
        exit 1
      }

      print ($messages | str join "\n")
    '';
  in {
    programs = {
      git = {
        enable = true;
        ignores = [
          ".DS_Store"
          "**/.DS_Store"
          ".direnv/"
        ];
        settings = {
          user = {
            name = "jamie";
            email = "${"git"}${"@"}${"skilet.ro"}";
          };
          pull.rebase = true;
          push.autoSetupRemote = true;
        };
      };

      lazygit = {
        enable = true;
        settings = {
          gui = {
            nerdFontsVersion = "3";
            spinner.frames = [
              ""
              ""
              ""
              ""
              ""
              ""
            ];
          };
          git.diffRenderers = [
            {
              command = "${lib.getExe pkgs.delta} --dark --paging=never --line-numbers --hyperlinks --hyperlinks-file-link-format=\"lazygit-edit://{path}:{line}\"";
              colorArg = "always";
            }
          ];
          disableStartupPopups = true;
          promptToReturnFromSubprocess = false;
          customCommands = [
            {
              key = "G";
              context = "files";
              description = "Commit with an omp-generated message";
              loadingText = "Generating commit messages...";
              prompts = [
                {
                  type = "confirm";
                  title = "Generate commit messages with omp?";
                  body = "This may take a few seconds.";
                }
                {
                  type = "menuFromCommand";
                  title = "Pick a commit message:";
                  key = "Message";
                  command = "${commitMessages}";
                  filter = "(?P<message>.+)";
                  valueFormat = "{{ .message }}";
                }
                {
                  type = "input";
                  title = "Commit message:";
                  key = "FinalMessage";
                  initialValue = "{{.Form.Message}}";
                }
              ];
              command = "git commit -m {{.Form.FinalMessage | quote}}";
            }
          ];
        };
      };

      gh.enable = true;

      gh-dash.enable = true;
    };

    stylix.targets.lazygit.enable = true;

    home.shellAliases.lg = "lazygit";
  };
}
