#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
repo=eugeniughelbur/obsidian-second-brain
commit=$(curl -fsSL "https://api.github.com/repos/$repo/commits/${1:-HEAD}")
rev=$(jq -er '.sha' <<< "$commit")
date=$(jq -er '.commit.committer.date[:10]' <<< "$commit")

source=$(nix store prefetch-file --unpack --json \
  "https://github.com/$repo/archive/$rev.tar.gz")
hash=$(jq -er '.hash' <<< "$source")
path=$(jq -er '.storePath' <<< "$source")
version=$(sed -n 's/^version = "\([^"]*\)"/\1/p' "$path/pyproject.toml")
version="$version-unstable-$date"

tmp=$(mktemp ./package.nix.XXXXXX)
trap 'rm -f "$tmp"' EXIT
sed -E \
  -e "s|^(  version = ).*|\1\"$version\";|" \
  -e "s|^(    rev = ).*|\1\"$rev\";|" \
  -e "s|^(    hash = ).*|\1\"$hash\";|" \
  package.nix > "$tmp"
mv "$tmp" package.nix
printf 'Updated package.nix:\n  version = %s\n  rev = %s\n  hash = %s\n' "$version" "$rev" "$hash"
