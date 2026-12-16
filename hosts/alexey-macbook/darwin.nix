{ user, ... }:
{
  imports = [ ./apps.nix ];

  # Keep this host's nix-darwin compatibility level across baseline updates.
  system.stateVersion = 5;

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = false;
      cleanup = "zap";
    };
  };

  system.defaults.dock = {
    persistent-apps = [
      { app = "/Applications/Brave Browser.app"; }
      { app = "/Applications/Dia.app"; }
      { app = "/Applications/Rider.app"; }
      { app = "/Applications/Visual Studio Code.app"; }
      { app = "/Applications/iTerm.app"; }
      { app = "/Applications/Slack.app"; }
      { app = "/Applications/Telegram.app"; }
      { app = "/Applications/Discord.app"; }
    ];
    persistent-others = [ "/Applications" "${user.home}/Downloads" ];
  };

  spotlight.excludePaths = [ "${user.home}/src" ];

  nix.settings = {
    max-jobs = 12;
    cores = 12;
    trusted-users = [ user.name ];
  };
}
