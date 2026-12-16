{ config, lib, ... }:

let
  cfg = config.brews.hermes;
in
{
  options.brews.hermes.enable = lib.mkEnableOption "the Hermes Agent CLI and Hermes Desktop app";

  systemConfig = lib.mkIf cfg.enable {
    homebrew.brews = [ "hermes-agent" ];
    homebrew.casks = [ "hermes-desktop" ];
  };
}
