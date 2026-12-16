{ lib, ... }:
let
  discover = import ../../lib/discover.nix { inherit lib; };
in
{
  imports = discover { dir = ./.; };
}
