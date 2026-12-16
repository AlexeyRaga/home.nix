# This overlay adds packages from flake inputs
# Copy this template to a new .nix file to have it discovered automatically.

self: super: 
let
  inputs = super.inputs or {};
  system = super.system;
in {
  # Example: Add packages from other flake inputs here
  # helix = inputs.helix.packages.${system}.default or super.helix;
  
  # Example: Pin specific packages from stable
  # terraform = inputs.nixpkgs-stable.legacyPackages.${system}.terraform or super.terraform;
}