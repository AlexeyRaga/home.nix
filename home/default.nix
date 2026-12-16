/* Main user-level configuration */
{ lib, pkgs, ... }:
let
  discover = import ../lib/discover.nix { inherit lib; };
  homeFeatures = dir: discover {
    inherit dir;
    entrypoint = "home.nix";
    includeFile = lib.hasSuffix ".home.nix";
  };
in
{
  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Flakes are not standard yet, but widely used, enable them.
  xdg.configFile."nix/nix.conf".text = ''
      experimental-features = nix-command flakes
  '';

  imports = [ ./packages.nix ]
    ++ (homeFeatures ../modules/security)
    ++ (homeFeatures ../modules/desktop)
    ++ [ ../modules/tools ];

  home.sessionVariables.EDITOR = lib.mkDefault "vim";

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    # fonts
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
    nerd-fonts.fantasque-sans-mono
  ];

  programs = {
    lazygit.enable = true;
    bat.enable = true;
    navi.enable = true;
    jq.enable = true;
    htop.enable = true;
    bottom.enable = true;
    vim.enable = true;

    broot.enable = true; # better tree

    skim = {
      enable = true;
    };

    eza = {
      enable = true;
      extraOptions = [
        "--group-directories-first"
        "--header"
      ];
    };

    yazi = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
      enableNushellIntegration = true;
      settings = {
        manager = {
          show_hidden = true;
          sort_dir_first = true;
        };
      };
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
      config.global.log_filter = ''^(loading|using nix|error|deny|allow).*$'';
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
    };

    lf.enable = true;
  };

  tools = {
    skim.enable = lib.mkDefault true;

    # Comparable to jq / yq, but supports JSON, YAML, TOML, XML and CSV with zero runtime dependencies.
    dasel = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    enableNushellIntegration = true;
    settings = {
      format = "$all$shell$shlvl$character";
      battery.disabled = true;
      dotnet.disabled = true;
      c.disabled = true;
      package.disabled = true;
      nodejs.disabled = true;

      directory = {
        style = "fg:31";
        repo_root_style= "bold fg:31";
        truncation_symbol = "../";
        truncation_length = 10;
        truncate_to_repo = false;
      };

      aws = { 
        symbol = "☁️ ";
        region_aliases = {
          ap-southeast-2 = "au";
          ca-central-1 = "ca";
        };
      };

      shell = {
        disabled = false;
        bash_indicator = "bash";
        zsh_indicator = "";
        format = "[$indicator]($style)";
        style = "white bold";
      };

      nix_shell = {
        format = "via [$symbol$state]($style) ";
        symbol = "❄️ ";
      };

      shlvl = {
        disabled = false;
        symbol = "↕️";
        format = "[\\($shlvl\\)]($style)";
      };
    };
  };

  programs.nushell = {
    enable = true;
    loadSessionVariables = true;
    plugins = with pkgs.nushellPlugins; [
      # hcl
      query
      polars
      # highlight
      # semver
    ];
  };

  programs.bash = {
    enable = true;
  };

  ### ZSH (TODO: Maybe Mmve to a module?)
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    # history.extended = true;

    # this is to workaround zsh syntax highlighting slowness on copy/paste
    # https://github.com/zsh-users/zsh-syntax-highlighting/issues/295#issuecomment-214581607
    initContent = lib.mkOrder 1050 ''
      zstyle ':bracketed-paste-magic' active-widgets '.self-*'
    '';

    shellAliases = {
      whereis = "function _whereis() { which \"$1\" | xargs realpath; }; _whereis";
    };

    oh-my-zsh = {
      enable = true;
      plugins = [
        "aws"
        "dirhistory"
        "docker-compose"
        "git-extras"
        "git"
        "gitfast"
        "gh"
        "z"
      ];
      # theme = "robbyrussell";
    };
  };

  targets.darwin.defaults = {
    NSGlobalDomain = {
      AppleShowAllExtensions = true; 

      InitialKeyRepeat = 20;
      KeyRepeat = 2;
    };

    "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };

    "com.apple.driver.AppleBluetoothMultitouch.mouse" = {
      MouseButtonMode = "TwoButton";
    };
  };
}
