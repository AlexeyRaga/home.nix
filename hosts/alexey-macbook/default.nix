{ mkMac }:
let
  user = {
    name = "alexey";
    home = "/Users/alexey";
  };
in
{
  Alexeys-MacBook-Pro = mkMac {
    system = "aarch64-darwin";
    inherit user;
    modules = [ ./darwin.nix ];
    homeModules = [ ./home.nix ];
  };
}
