{ config, lib, ... }:

{
  options.brews.orca.enable = lib.mkEnableOption "Orca, the AI coding workspace";

  config = lib.mkIf config.brews.orca.enable {
    homebrew = {
      # taps = [ "stablyai/orca" ];
      # The unqualified `orca` cask is Plotly's Orca, not the IDE.
      casks = [ "stablyai/orca/orca" ];
    };
  };
}
