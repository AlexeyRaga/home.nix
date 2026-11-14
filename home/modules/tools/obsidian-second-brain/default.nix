{ config, lib, pkgs, ... }:

let
  cfg = config.tools.obsidian-second-brain;
  installSkills = directory: {
    "${directory}" = {
      source = "${pkgs.callPackage ./package.nix {
        corePath = "${config.home.homeDirectory}/${directory}/obsidian-core";
      }}/skills";
      # Link individual files: uv needs writable directories for .venv and
      # caches, and other independently installed skills must coexist here.
      recursive = true;
    };
  };
in {
  options.tools.obsidian-second-brain = {
    enable = lib.mkEnableOption "Obsidian second brain skills and dependencies";

    vaultPath = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/Obsidian/SecondBrain";
      defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/Obsidian/SecondBrain"'';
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
      (lib.mkIf cfg.claudeCode.enable (installSkills ".claude/skills"))
      (lib.mkIf cfg.codex.enable (installSkills ".agents/skills"))
    ];
  };
}
