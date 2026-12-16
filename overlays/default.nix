{ lib }:
let
  discover = import ../lib/discover.nix { inherit lib; };
in
map import (discover { dir = ./.; exclude = [ "example.nix" ]; })
