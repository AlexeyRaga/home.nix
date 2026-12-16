{ lib, pkgs, user, ... }:
let
  discover = import ../../lib/discover.nix { inherit lib; };
  darwinFeatures = dir: discover {
    inherit dir;
    includeFile = name: !(lib.hasSuffix ".home.nix" name);
  };
in
{
  documentation.enable = false;
  nixpkgs.hostPlatform = pkgs.system;
  system.primaryUser = user.name;

  # Overlays are now applied in flake.nix before creating pkgs
  # This ensures they're available everywhere consistently

  imports = (darwinFeatures ../../modules/security)
    ++ [ ./apps.nix ]
    ++ (darwinFeatures ../../modules/desktop)
    ++ [ ../../modules/apps ];


  programs.zsh.enable = true;

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };

  environment = {
    shells = [ pkgs.zsh ];
    systemPackages = [ pkgs.nixpkgs-fmt ];
  };

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 5;
  # ids.gids.nixbld = 30000;

  # nixpkgs.config.allowBroken = true;
  nixpkgs.config.allowUnfree = true;

  # set up current user
  users.users.${user.name} = {
    name = user.name;
    home = user.home;
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;

    global.brewfile = true;
    onActivation.cleanup = "zap";
  };

  spotlight.excludePaths = [
    "${user.home}/src"
  ];

  nix = {
    # package = pkgs.nix;
    package = pkgs.nixVersions.latest;

    gc = {
      automatic = true;
      options = "--delete-older-than 60d";
    };

    settings = {
      experimental-features = ["nix-command" "flakes"];
      
      max-jobs = 12;

      # $ sysctl -n hw.ncpu
      cores = 12;
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-tools.cachix.org"
        "https://nix-community.cachix.org"
        "https://devenv.cachix.org"
      ];

      trusted-users = [
        user.name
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


