#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
version=${1:-$(curl -fsSL https://pypi.org/pypi/headroom-ai/json | jq -er '.info.version')}
[[ "$version" =~ ^[0-9][0-9A-Za-z.+-]*$ ]] || { echo "Invalid version: $version" >&2; exit 1; }

export HEADROOM_UPDATE_ROOT="$(cd ../../../.. && pwd)"
export HEADROOM_UPDATE_VERSION="$version"
export HEADROOM_UPDATE_HASH="sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
system=$(nix eval --impure --raw --expr builtins.currentSystem)
expression='let
  root = builtins.getEnv "HEADROOM_UPDATE_ROOT";
  flake = builtins.getFlake ("path:" + root);
  pkgs = flake.inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
in pkgs.callPackage (builtins.toPath (root + "/home/modules/tools/headroom-ai/package.nix")) {
  version = builtins.getEnv "HEADROOM_UPDATE_VERSION";
  wheelHashes.${builtins.currentSystem} = builtins.getEnv "HEADROOM_UPDATE_HASH";
}'

log=$(mktemp)
tmp=$(mktemp ./package.nix.XXXXXX)
trap 'rm -f "$log" "$tmp"' EXIT

# An intentionally wrong hash makes Nix report the actual wheel-directory hash.
if nix build --impure --no-link --expr "($expression).wheels" 2> "$log"; then
  echo "Expected a hash mismatch from Nix" >&2
  exit 1
fi
cat "$log" >&2
hash=$(sed -n 's/^[[:space:]]*got:[[:space:]]*\(sha256-[^[:space:]]*\).*$/\1/p' "$log")
[[ -n "$hash" ]] || exit 1

# Verify the full package before changing its pin.
export HEADROOM_UPDATE_HASH="$hash"
nix build --impure --no-link --expr "$expression"
sed -E \
  -e "s|^(  version \\? ).*|\1\"$version\",|" \
  -e "s|^(    $system = ).*|\1\"$hash\";|" \
  package.nix > "$tmp"
mv "$tmp" package.nix
printf 'Updated package.nix: version=%s, %s=%s\n' "$version" "$system" "$hash"
