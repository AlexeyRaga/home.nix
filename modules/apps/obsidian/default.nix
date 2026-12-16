{ config, lib, pkgs, user, ... }:
let
  cfg = config.brews.obsidian;
  obsidian = "/Applications/Obsidian.app/Contents/MacOS/obsidian-cli";
  configureVault = name: vault:
    let
      wanted = pkgs.writeText "obsidian-${name}-plugins" (
        lib.concatMapStrings (id: "${id}\n") (lib.sort builtins.lessThan (lib.unique vault.plugins))
      );
    in ''
      (
        set -e
        cd ${lib.escapeShellArg vault.path}
        if [ ! -d .obsidian ]; then
          echo "Obsidian: vault configuration missing in $PWD" >&2
          exit 1
        fi
        bundle_file=".obsidian/plugins.nix.bundle"
        # Nothing to do for an unconfigured vault, including on first activation.
        if [ ! -s ${wanted} ] && [ ! -s "$bundle_file" ]; then
          exit 0
        fi
        while IFS= read -r plugin; do
          if [ -f ".obsidian/plugins/$plugin/main.js" ]; then
            $DRY_RUN_CMD ${lib.escapeShellArg obsidian} plugin:enable "id=$plugin" filter=community
          else
            $DRY_RUN_CMD ${lib.escapeShellArg obsidian} plugin:install "id=$plugin" enable
          fi
          # The CLI may report errors on stdout with a successful exit status.
          if [ -z "''${DRY_RUN_CMD:-}" ]; then
            test -f ".obsidian/plugins/$plugin/main.js"
            ${pkgs.jq}/bin/jq -e --arg id "$plugin" 'index($id) != null' \
              .obsidian/community-plugins.json > /dev/null
          fi
        done < ${wanted}

        if [ -f "$bundle_file" ]; then
          while IFS= read -r plugin; do
            # Only remove IDs previously recorded by this module.
            case "$plugin" in ""|*[!a-zA-Z0-9_-]*) continue ;; esac
            if ! ${pkgs.gnugrep}/bin/grep -Fxq -- "$plugin" ${wanted}; then
              $DRY_RUN_CMD ${lib.escapeShellArg obsidian} plugin:uninstall "id=$plugin"
              if [ -z "''${DRY_RUN_CMD:-}" ]; then
                test ! -f ".obsidian/plugins/$plugin/main.js"
              fi
            fi
          done < "$bundle_file"
        fi
        $DRY_RUN_CMD ${pkgs.coreutils}/bin/cp ${wanted} "$bundle_file"
        $DRY_RUN_CMD ${pkgs.coreutils}/bin/chmod u+w "$bundle_file"
      )
    '';
in {
  options.brews.obsidian = {
    enable = lib.mkEnableOption "Obsidian and declarative community plugins";
    vaults = lib.mkOption {
      default = {};
      description = "Existing registered vaults to configure using Obsidian's CLI. Enable the CLI in Settings > General and keep Obsidian running during activation.";
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          path = lib.mkOption {
            type = lib.types.strMatching "/.*";
            description = "Absolute vault path. The CLI targets the vault through its working directory.";
          };
          plugins = lib.mkOption {
            type = lib.types.listOf (lib.types.strMatching "[A-Za-z0-9_-]+");
            default = [];
            description = "Community plugin IDs to install and enable. Removing a managed ID uninstalls it through Obsidian, including its settings. Manually installed plugins are preserved.";
          };
        };
      });
    };
  };

  config = lib.mkIf cfg.enable {
    homebrew.casks = [ "obsidian" ];

    assertions = [{
      assertion = let paths = map (v: v.path) (builtins.attrValues cfg.vaults);
        in builtins.length paths == builtins.length (lib.unique paths);
      message = "brews.obsidian.vaults must use distinct vault paths.";
    }];

    home-manager.users.${user.name} = { lib, ... }: {
      home.activation.configureObsidian = lib.hm.dag.entryAfter [ "writeBoundary" ]
        (lib.concatStringsSep "\n" (lib.mapAttrsToList configureVault cfg.vaults));
    };
  };
}
