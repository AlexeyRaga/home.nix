{
  nix.registry.ep = {
    from = {
      type = "indirect";
      id = "ep";
    };
    to = {
      type = "git";
      url = "ssh://git@github.com/educationperfect/ep-nix";
    };
  };

  # Keep this host's Home Manager compatibility level across baseline updates.
  home.stateVersion = "26.05";
  home.wallpaper.file = ../../home/config/wallpaper/drwho-best.jpeg;

  tools = {
    aws.enable = true;
    dotnet.enable = true;

    git = {
      enable = true;
      userName = "Alexey Raga";
      userEmail = "alexey.raga@gmail.com";
      githubUser = "AlexeyRaga";
      workspaces."src/ep" = {
        user = {
          email = "alexey.raga@educationperfect.com";
          name = "AlexeyRaga";
        };
        core.autocrlf = "input";
      };
    };

    headroom-ai.enable = true;
    omp.enable = true;
    pi-coding-agent = {
      enable = true;
      plugins = [
        "npm:pi-subagents"
        "npm:pi-web-access"
        "npm:@fenlyin/pi-subscription-usage"
        "npm:@narumitw/pi-goal"
        "npm:pi-polish"
        "npm:pi-btw"
        "npm:@narumitw/pi-statusline"
      ];
    };

    obsidian-second-brain = {
      enable = true;
      claudeCode.enable = true;
      codex.enable = true;
    };

    serena.enable = true;
  };
}
