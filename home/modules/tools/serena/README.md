# Updating Serena

From the configuration repository:

```sh
bash home/modules/tools/serena/update.sh         # latest PyPI release
bash home/modules/tools/serena/update.sh 2.0.0   # specific version
```

Requires curl, jq, Nix, and network access. The script uses the repository's
locked nixpkgs, builds the Python wheel download with a placeholder hash, then
uses Nix's reported hash to verify the full package builds. Only after that does
it update the version and current platform's wheel hash in `package.nix`.
The initial hash-mismatch error is expected. Other build failures leave the
package definition unchanged.

Review the diff and run your usual rebuild to activate. Hashes are platform
specific; if you add other platforms, refresh their hashes there too.
