{ config, lib, pkgs, user, ... }:

let
  cfg = config.brews.opencode;
  json = pkgs.formats.json { };
  tools = pkgs.callPackage ./package.nix { };
  plugins = lib.unique cfg.plugins ++ lib.optionals cfg.tools.enable (map (name: "${tools}/opencode-tools-${name}") [
    "quota-service"
    "home"
    "context"
    "ses-tokens"
    "subagent"
    "quota"
    "mcp"
  ]);
in
{
  options.brews.opencode = {
    enable = lib.mkEnableOption "the OpenCode CLI and desktop app";
    tools.enable = lib.mkEnableOption "the aamkye/opencode-tools terminal plugins and quota companion";

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "opencode-example@1.2.0" "github:example/opencode-plugin" ];
      description = ''
        Plugin sources for the local OpenCode server, shared by the CLI and
        desktop app. When plugins are configured, Home Manager owns the global
        opencode/opencode.json file in the XDG config directory. OpenCode itself
        installs and loads the configured packages.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    homebrew.brews = [ "opencode" ];
    homebrew.casks = [ "opencode-desktop" ];

    home-manager.users.${user.name}.xdg.configFile."opencode/opencode.json" = lib.mkIf (plugins != [ ]) {
      source = json.generate "opencode.json" {
        "$schema" = "https://opencode.ai/config.json";
        inherit plugins;
      };
    };
  };
}
