{
  description = "Home-manager darwin config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    
    nix-darwin.url = "github:LnL7/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    devenv.url = "github:cachix/devenv/v2.0.4";
    devenv.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs:
    let
      mkMac = import ./lib/mkMac.nix inputs;
    in
    {
      lib.mkMac = mkMac;
      darwinConfigurations = import ./hosts/alexey-macbook { inherit mkMac; };
    };
}
