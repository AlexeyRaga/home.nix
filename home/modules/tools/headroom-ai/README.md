# Updating headroom-ai

```sh
bash home/modules/tools/headroom-ai/update.sh          # latest PyPI release
bash home/modules/tools/headroom-ai/update.sh 0.40.0   # specific version
```

Requires curl, jq, Nix, and network access. Uses the repository's locked nixpkgs
and the package's default extras (`all`). Nix first reports the wheel-directory
hash through an expected hash mismatch; the script then verifies the full
package builds before updating the version and current platform's hash.
Other build failures leave `package.nix` unchanged.

Review the diff, then run your usual rebuild. Other platforms need their hashes
refreshed on those platforms as well.
