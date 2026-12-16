# Obsidian second brain

This Home Manager module is discovered by [`modules/tools/default.nix`](../default.nix), which is imported by [`home/default.nix`](../../../home/default.nix).
The machine configuration enables both clients in `home/default.nix`:

```nix
tools.obsidian-second-brain = {
  enable = true;
  claudeCode.enable = true;
  codex.enable = true;
  # Optional; defaults to "${config.home.homeDirectory}/Documents/Obsidian/SecondBrain".
  vaultPath = "/Users/alexey/Documents/Obsidian/SecondBrain";
};
```

The client flags default to false and can be enabled independently. Claude Code
gets personal skills in `~/.claude/skills`; Codex gets a linked bundle in
`~/.agents/skills/obsidian-second-brain`
(other agents supporting that shared directory can also discover them).
Only the upstream Agent Skills command bundle is installed, including its shared
`obsidian-core` toolkit. Claude-specific hooks, MCP servers, calendar integration,
and scheduled maintenance are outside this module.

`vaultPath` must be an absolute string, not a Nix path literal: the vault contains
mutable personal data and should not be copied into the Nix store. Home Manager
exports it as `OBSIDIAN_VAULT_PATH`. Open a new shell after switching and launch
the client there to inherit it. The module does not create or initialize a vault;
open/create it in Obsidian, then use the `obsidian-init` skill to bootstrap it.

Runtime tools are ripgrep, uv, Python 3.13, and Git. Python dependencies are resolved
by uv on first use, which requires network access. Skills use absolute helper
paths so they work outside the vault directory. Codex gets a whole-directory
bundle link because it skips file-level `SKILL.md` symlinks. Its writable helper
project lives under `~/.local/share/obsidian-second-brain/codex/obsidian-core`
(relative to `xdg.dataHome` when customized). Claude keeps individual file links
in writable skill directories. In both cases uv can create `.venv` alongside
the shared toolkit.
Existing manually installed skills at the same paths may need to be moved aside
before Home Manager activation; unrelated skills coexist with this installation.

The upstream source revision and hash are pinned in `package.nix`. Update both
together when upgrading. Builds use the upstream `agent-skills` adapter and retain
its Python dependency lock file.

To update to the latest upstream commit, run from the config repository:

```sh
bash modules/tools/obsidian-second-brain/update.sh
```

The script resolves upstream HEAD to a commit, reads the version from that
commit's `pyproject.toml`, computes the unpacked Nix source hash, and updates only
`version`, `rev`, and `hash` in `package.nix`. It requires curl, jq, Nix, and
network access. It does not rebuild or activate the configuration.
Optionally pass a tag, branch, or commit:

```sh
bash modules/tools/obsidian-second-brain/update.sh <ref>
```

Review the diff, then run your usual Darwin rebuild. The version includes the commit
date because the default follows development commits between releases.
