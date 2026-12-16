{ config, lib, pkgs, ... }:

let
  cfg = config.tools.omp;
  omp = lib.getExe' cfg.package "omp";
  installerPath = lib.makeBinPath [ pkgs.git ];
in
{
  options.tools.omp = {
    enable = lib.mkEnableOption "the Oh My Pi coding agent";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.omp;
      defaultText = lib.literalExpression "pkgs.omp";
      description = "The Oh My Pi package to install.";
    };

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "@example/omp-tools@1.0.0" "github:example/omp-tools#v1" ];
      description = ''
        Plugin sources to install with `omp plugin install` at Home Manager
        activation. Use OMP's npm or Git source syntax, or an absolute local path.
        Installs are additive: removing a source from this list or disabling
        the module does not uninstall existing OMP plugins.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    home.activation.installOmpPlugins = lib.mkIf (cfg.plugins != [ ]) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        (
          cd "$HOME"
          ${lib.concatMapStringsSep "\n" (source: ''
            run ${pkgs.coreutils}/bin/env "PATH=${installerPath}:$PATH" \
              ${omp} plugin install ${lib.escapeShellArg source}
          '') (lib.unique cfg.plugins)}
        )
      ''
    );
  };
}
