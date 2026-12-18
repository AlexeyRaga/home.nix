{ config, lib, pkgs, user, ... }:

{
  brews.apps = {
    casks = [
      "1password"
      "brave-browser" # better chrome
      "discord"
      "dropbox"
      "google-chrome"
      "hiddenbar"
      "iina" # modern video player
      "jetbrains-toolbox"
      "intellij-idea"
      "datagrip"
      "licecap" # animated screenshots
      "notion"
      "notion-calendar"
      "postman"
      "hoppscotch" # postman alternative
      "rider"
      "shottr" # screenshot tool
      "slack"
      "sublime-text"
      "telegram"
      "vlc"
      "warp" # AI-enabled terminal
      "zoom"
      "mitmproxy"
      "thebrowsercompany-dia" # web browser with AI
      "zed"
      "dockdoor"
      "logi-options+"
    ];

    brews = [
      "mas" # Required for masApps installations
    ];
  };

  brews.hermes.enable = true;
  brews.orca.enable = true;

  brews.opencode = {
    enable = true;
    plugins = [
      "oh-my-opencode-slim@3.0.9"
      "@tarquinen/opencode-dcp@3.2.2"
      "@slkiser/opencode-quota@6.3.0"
    ];
    tools.enable = true;
  };

  brews.obsidian = {
    enable = true;
    vaults.second-brain = {
      path = "${user.home}/Documents/Obsidian/SecondBrain";
      # Community plugin IDs to install and enable.
      plugins = [
        "callout-studio"
        "cmdr"
        "datacore"
        "folder-notes"
        "kanban-action-planner"
        "mermaid-tools"
        "notebook-navigator"
        "obsidian-auto-link-title"
        "obsidian-excalidraw-plugin"
        "obsidian-git"
        "obsidian-icon-folder"
        "obsidian-importer"
        "obsidian-kanban"
        "obsidian-minimal-settings"
        "obsidian-style-settings"
        "obsidian42-brat"
        "omnisearch"
        "pretty-properties"
        "tasknotes"
        "templater-obsidian"
        "url-into-selection"
      ];
    };
  };

  brews.vscode = {
    enable = true;
    extensions = [
        "amazonwebservices.aws-toolkit-vscode"
        "arrterian.nix-env-selector"
        "authzed.spicedb-vscode"
        "bbenoist.Nix"
        "bierner.markdown-mermaid"
        "coolbear.systemd-unit-file"
        "donjayamanne.githistory"
        "eamodio.gitlens"
        "giltho.comby-vscode"
        "GraphQL.vscode-graphql-syntax"
        "GraphQL.vscode-graphql"
        "hashicorp.terraform"
        "haskell.haskell"
        "Ionide.Ionide-fsharp"
        "jnoortheen.nix-ide"
        "JozefChmelar.compare"
        "kmoritak.vscode-mermaid-snippets"
        "ms-azuretools.vscode-docker"
        "ms-dotnettools.csdevkit"
        "ms-dotnettools.csharp"
        "ms-dotnettools.vscode-dotnet-runtime"
        "ms-vscode-remote.remote-containers"
        "ms-vscode.makefile-tools"
        "ms-CopilotStudio.vscode-copilotstudio"
        "PKief.material-icon-theme"
        "redhat.vscode-yaml"
        "streetsidesoftware.avro"
        "vscode-icons-team.vscode-icons"
        "yzhang.markdown-all-in-one"
        "TheNuProjectContributors.vscode-nushell-lang"
        "DrBlury.protobuf-vsc"
        "anthropic.claude-code"
        "mechatroner.rainbow-csv"
    ];
  };

  brews.input-source-pro = {
    enable = true;
  };

  brews.rancher = {
    enable = true;
    hostResolver = false;
  };

  brews.iterm2 = {
    enable = true;
    theme = "catppuccin-mocha";
    browserPlugin = {
      enable = true;
      name = "Browser"; # optional, defaults to "Browser"
      shortcut = "B";   # optional, defaults to "Ctrl+Option+B"
    };
  };

  brews.rectangle = {
    enable = true;
    shortcuts = {
      maximize    = "ctrl+option+return";
      restore     = "ctrl+option+delete";
      leftHalf    = "ctrl+option+left";
      rightHalf   = "ctrl+option+right";
      topHalf     = "ctrl+option+up";
      bottomHalf  = "ctrl+option+down";
    };
  };

  brews.boring-notch.enable = true;
  brews.raycast.enable = true;
  
  brews.ice.enable = true;
  brews.meetingbar.enable = true;

  brews.claude = {
    enable = true;
    enableGithubMCP = false;
  };
}
