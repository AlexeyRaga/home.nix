inputs:
{ system
, user
, modules ? [ ]
, homeModules ? [ ]
}:
let
  inherit (inputs) nixpkgs nix-darwin home-manager;
  args = { inherit inputs user; };
  pkgs = import nixpkgs {
    inherit system;
    overlays = [ (_final: _prev: { inherit inputs; }) ]
      ++ (import ../overlays { inherit (nixpkgs) lib; });
    config.allowUnfree = true;
  };
in
nix-darwin.lib.darwinSystem {
  inherit pkgs;
  specialArgs = args;
  modules = [
    ../profiles/macbook
    home-manager.darwinModules.home-manager
    {
      nixpkgs.hostPlatform = system;
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.extraSpecialArgs = args;
      home-manager.users.${user.name}.imports = [ ../home ] ++ homeModules;
    }
  ] ++ modules;
}
