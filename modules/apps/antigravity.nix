{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.brews.antigravity;

in {
  options.brews.antigravity = {
    enable = mkEnableOption "Enable Antigravity - AI assistant from Google";
  };

  config = mkIf cfg.enable {
    homebrew.casks = [ "antigravity-ide" "antigravity-cli" ];
  };
}