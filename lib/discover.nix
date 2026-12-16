# Find entry points without importing them. Each caller chooses one scope.
{ lib }:
{ dir
, entrypoint ? "default.nix"
, includeFile ? (_: true)
, exclude ? [ ]
}:
let
  entries = builtins.readDir dir;
in
lib.concatMap
  (name:
    let
      path = dir + "/${name}";
      child = path + "/${entrypoint}";
      type = entries.${name};
    in
    if builtins.elem name ([ "default.nix" "home.nix" ] ++ exclude) then [ ]
    else if type == "directory" && builtins.pathExists child then [ child ]
    else if type == "regular" && lib.hasSuffix ".nix" name && includeFile name then [ path ]
    else [ ])
  (builtins.attrNames entries)
