{ config, lib, pkgs, ... }:

let
  cfg = config.tools.obsidian-second-brain;
  installSkills = client: directory:
    let
      isCodex = client == "codex";
      corePath = if isCodex then
        "${config.xdg.dataHome}/obsidian-second-brain/codex/obsidian-core"
      else "${config.home.homeDirectory}/${directory}/obsidian-core";
      skills = pkgs.callPackage ./package.nix {
        inherit corePath;
      };
    in {
      "${directory}${lib.optionalString isCodex "/obsidian-second-brain"}" = {
        source = "${skills}/skills";
        # Codex follows folder symlinks, but skips symlinked SKILL.md files.
        # Link the entire bundle for Codex; keep Claude's flat skill layout.
        recursive = !isCodex;
      };
    } // lib.optionalAttrs isCodex {
      "${corePath}" = {
        source = "${skills}/skills/obsidian-core";
        # uv needs writable directories for its project environment.
        recursive = true;
      };
    };
in {
  options.tools.obsidian-second-brain = {
    enable = lib.mkEnableOption "Obsidian second brain skills and dependencies";

    vaultPath = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/Documents/Obsidian/SecondBrain";
      defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/Documents/Obsidian/SecondBrain"'';
      description = "Absolute vault path exported as OBSIDIAN_VAULT_PATH. The vault is managed separately from Nix.";
    };

    claudeCode.enable = lib.mkEnableOption "Obsidian second brain skills for Claude Code";
    codex.enable = lib.mkEnableOption "Obsidian second brain skills for Codex";
  };

  config = lib.mkIf cfg.enable {
    assertions = [{
      assertion = lib.hasPrefix "/" cfg.vaultPath;
      message = "tools.obsidian-second-brain.vaultPath must be an absolute path (no ~ or shell variables).";
    }];

    home.packages = [ pkgs.ripgrep pkgs.uv pkgs.python313 pkgs.git ];
    home.sessionVariables.OBSIDIAN_VAULT_PATH = cfg.vaultPath;

    home.file = lib.mkMerge [
      (lib.mkIf cfg.claudeCode.enable (installSkills "claude" ".claude/skills"))
      (lib.mkIf cfg.codex.enable (installSkills "codex" ".agents/skills"))
    ];
  };
}
