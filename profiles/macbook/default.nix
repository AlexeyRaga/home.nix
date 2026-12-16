{ lib, pkgs, user, ... }:
let
  discover = import ../../lib/discover.nix { inherit lib; };
  darwinFeatures = dir: discover {
    inherit dir;
    includeFile = name: !(lib.hasSuffix ".home.nix" name);
  };
in
{
  documentation.enable = lib.mkDefault false;
  system.primaryUser = user.name;

  imports = (darwinFeatures ../../modules/security)
    ++ (darwinFeatures ../../modules/desktop)
    ++ [ ../../modules/apps ];

  programs.zsh.enable = lib.mkDefault true;

  system.keyboard = {
    enableKeyMapping = lib.mkDefault true;
    remapCapsLockToControl = lib.mkDefault true;
  };

  environment = {
    shells = [ pkgs.zsh ];
    systemPackages = [ pkgs.nixpkgs-fmt ];
  };

  nixpkgs.config.allowUnfree = true;

  # set up current user
  users.users.${user.name} = {
    name = user.name;
    home = user.home;
  };

  homebrew = {
    enableZshIntegration = lib.mkDefault true;
    enableBashIntegration = lib.mkDefault true;
    global.brewfile = lib.mkDefault true;
  };

  nix = {
    # package = pkgs.nix;
    package = pkgs.nixVersions.latest;

    gc = {
      automatic = true;
      options = "--delete-older-than 60d";
    };

    settings = {
      experimental-features = ["nix-command" "flakes"];
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-tools.cachix.org"
        "https://nix-community.cachix.org"
        "https://devenv.cachix.org"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-tools.cachix.org-1:ebBEBZLogLxcCvipq2MTvuHlP7ZRdkazFSQsbs0Px1A="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      ];
    };
  };
}


