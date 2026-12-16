{ config, lib, pkgs, ... }:

let
  cfg = config.tools.pi-coding-agent;
  pi = lib.getExe pkgs.pi-coding-agent;
  installerPath = lib.makeBinPath [ pkgs.nodejs_24 pkgs.git ];
in
{
  options.tools.pi-coding-agent = {
    enable = lib.mkEnableOption "the Pi coding agent";

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "npm:@example/pi-tools@1.0.0" "git:github.com/example/pi-tools@v1" ];
      description = ''
        Pi package sources to install with `pi install` at Home Manager
        activation. Use Pi's npm or Git source syntax, or an absolute local path.
        Installs are additive: removing a source from this list or disabling
        the module does not uninstall existing Pi packages.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.pi-coding-agent ];

    home.activation.installPiPlugins = lib.mkIf (cfg.plugins != [ ]) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        (
          cd "$HOME"
          ${lib.concatMapStringsSep "\n" (source: ''
            run ${pkgs.coreutils}/bin/env "PATH=${installerPath}:$PATH" \
              ${pi} install ${lib.escapeShellArg source}
          '') (lib.unique cfg.plugins)}
        )
      ''
    );
  };
}
