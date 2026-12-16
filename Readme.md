# macOS Nix configuration

[nix-darwin](https://github.com/LnL7/nix-darwin) is the single entry point. It manages system settings and Homebrew and runs [Home Manager](https://github.com/nix-community/home-manager) for the primary user.

## Installation

1. Install [Nix](https://nixos.org/download.html)
   
   The command line at the time of writing is:
   ```bash
    $ sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
   ```
   but check the page anyway.


2. Create a flake for your Mac using the [shared baseline example](#using-the-shared-baseline). If you fork this repo instead, add your own host under `hosts/` and register it in `flake.nix`; don't apply Alexey's host configuration to your machine.
3. Install [Homebrew](https://brew.sh/) only if your host sets `homebrew.enable = true`. If you add the optional [work profile](./home/work/default.nix), review its 1Password integration before switching.
4. In a Git-backed flake, stage new files with `git add` so Nix can see them. If `darwin-rebuild` is not installed yet, bootstrap it with:
   ```bash
   sudo nix run --extra-experimental-features 'nix-command flakes' github:nix-darwin/nix-darwin#darwin-rebuild -- switch --flake .#work-mac
   ```
   Replace `work-mac` with the name under `darwinConfigurations` in your flake.

## Updating the configuration

Make changes to the configuration files and add them to `git`.
Then run `sudo darwin-rebuild switch --flake .` to switch to the updated configuration.

## Using the shared baseline

This flake exports `lib.mkMac` alongside `darwinConfigurations`. It provides the shared macOS and Home Manager profiles without this profile app selections, Dock pins, wallpaper, Git identity, or work registry. Homebrew is opt-in. This repo host uses the same helper; you can keep your own hosts together in one repo, too. An import doesn't make other files in the source repo private, so keep sensitive settings in a separate private repo.

In your own repo, create `flake.nix`:

```nix
{
  inputs.baseline.url = "github:AlexeyRaga/home.nix";

  outputs = { self, baseline }: {
    darwinConfigurations.work-mac = baseline.lib.mkMac {
      system = "aarch64-darwin";
      user = {
        name = "sam";
        home = "/Users/sam";
      };
      modules = [ ./local.nix ];
      homeModules = [ ./home.nix ];
    };
  };
}
```

Create `local.nix` for nix-darwin settings:

```nix
{
  system.stateVersion = 5;
  system.defaults.dock.autohide = true;
}
```

Create `home.nix` for Home Manager settings:

```nix
{
  home.stateVersion = "26.05";
  home.sessionVariables.EDITOR = "nano";
}
```

Replace the example user, hostname (the `darwinConfigurations` key), and architecture with yours. For an existing installation, keep its current state versions rather than copying the example values. Both module lists are optional, but each host should explicitly set its compatibility versions somewhere in its configuration. To try a local checkout before pushing your baseline changes, replace the GitHub URL with `path:/absolute/path/to/home.nix` (the repo directory).

Commit your `flake.lock` to pin the baseline. When you want to adopt upstream changes, run:

```bash
nix flake update baseline
darwin-rebuild build --flake .#work-mac
sudo darwin-rebuild switch --flake .#work-mac
```

Review the build and lockfile diff before switching. You don't need to merge upstream files into your repo.

## macOS apps

Set `homebrew.enable = true` in your nix-darwin module if you want Homebrew apps. Select and configure apps as shown in [Alexey's app profile](./hosts/alexey-macbook/apps.nix), or list simple Homebrew installs under `brews.apps`. App features are discovered in [`modules/apps/`](./modules/apps), but discovery does not turn on an app's `enable` option.

Keep an app's install and configuration in one feature module. A native nix-darwin module can declare `homebrew.casks` or `homebrew.brews`, use Nix dependencies from `pkgs`, and set user packages, files, defaults, or activation under `home-manager.users.${user.name}`. For an example that uses both Homebrew and Nix dependencies, see [the OpenCode feature](./modules/apps/opencode/default.nix).

Alexey's host opts into Homebrew cleanup with `zap`: removing an app from its generated Brewfile can uninstall it and remove associated data. The baseline doesn't enable cleanup. Compare the Brewfile before switching if your host opts in.

## Your system configuration

Edit shared system policy in the [MacBook profile](./profiles/macbook/default.nix) and shared user settings and packages in [home/default.nix](./home/default.nix) and [home/packages.nix](./home/packages.nix). Put host-specific system, app, and user settings under [`hosts/`](./hosts), or in your own downstream repo.

Feature modules all live under `modules/`, grouped by what they do rather than which backend evaluates them:

- [`modules/apps/`](./modules/apps) - Desktop apps and their installation and setup
- [`modules/desktop/`](./modules/desktop) - Dock, preferences, shortcuts, Spotlight, wallpaper, and plist management
- [`modules/tools/`](./modules/tools) - CLI and development tools
- [`modules/security/`](./modules/security) - Certificates and 1Password integration
- [`modules/work/`](./modules/work) - Modules for the optional work profile

### Discovery conventions

- In `modules/apps/`, `modules/tools/`, and `modules/work/`, add a `.nix` file or a feature directory with a `default.nix`. Apps are native nix-darwin modules; tools and work modules are native Home Manager modules.
- In the mixed `modules/desktop/` and `modules/security/` directories, `.nix` files and directories with `default.nix` are nix-darwin entry points. Use `.home.nix` or a directory with `home.nix` for a Home Manager entry point.
- Discovery is alphabetical within each directory and does not descend into feature directories. Keep supporting files such as `package.nix` alongside the entry point inside a feature directory.
- Drop an overlay into `overlays/` as a `.nix` file or directory with `default.nix`. The example is excluded, and the flake's inputs overlay still runs first.
- Git-track new entry points and supporting files before running with `--flake .`.

## Modules overview

A short overview of modules and what they can download

### Git

`git.nix` module installs and enables `Git and creates a global configuration (username/email/github user name).

It also allows configuring "workspaces": folders that should have their own alterations of git configuration.
For example, email addresses that are used for git commits can be different for private and work-related projects.

Example:

```nix
  tools.git = {
    enable = true;
    userName = "Donald Duck";
    userEmail = "donald.duck@gmail.com";
    githubUser = secrets.github.userName;

    workspaces = {
      "src/work" = {
        user = { email = "donald.duck@bigbank.com"; };
        core = { autocrlf = true; };
      };
      "src/charity" {
        user = { email = "donald.duck@charity-works.net"; };
      };
    };
  };
```

### SecureEnv

`SecureEnv` allows to store secrets securely populating them from password managers (currently only `1Password`) with an ability to export
these secrets as environment variables and ssh keys in ssh-agent.

The reason for not exporting them from password managers directly is that they only keeps a session open for a short period of time,
which means that users will be asked to re-authenticate often.

Instead, secrets are copied to `Keychain` (on MacOS) or `Keyring` (on Linux) and then used to source env variables.
This way secrets are never stored on disk unencrypted but can still be made conveniently available to the user as environment variables.

Example:

```nix
  secureEnv.onePassword = {
    enable = true;
    sessionVariables = {
      # This env variable will be set up for user's session
      GITHUB_TOKEN = {
        account = "my.1password.com";
        vault = "Private";
        item = "Github";
        field = "token";
      };
    };
    sshKeys = {
      # These keys will be set up for SSH
      staging_pem = {
        account = "mycompany.1password.com";
        vault = "Dev - Shared DevOps";
        item = "staging-ssh-key";
        field = "notes";
      };
      test_pem = {
        account = "mycompany.1password.com";
        vault = "Dev - Shared DevOps";
        item = "test-ssh-key";
        field = "notes";
      };
    };
  };

```

**NOTE**: `Secret Store` module will _not_ remove any passwords from `Keychain`/`Keyring`. It will only сopy passwords and update existing ones.

### .NET

`dotnet.nix` module makes .NET SDK available for the machine. It

It also allows configuring extra Nuget sources, which is useful in setups with private nuget repositories.

Example:

```nix
  tools.dotnet = {
    enable = true;
    nugetSources = {
      bigBankGithub = {
        url = "https://nuget.pkg.github.com/BigBank/index.json";
        userName = "%GITHUB_USERNAME%";
        password = "%GITHUB_TOKEN%";
      };
    };
  };
```

### AWS

AWS can be configured via `tools.aws` module.

AWS can have statically defined profiles, and SAML profiles (using Google as ID Provider) such as:

```nix
  tools.aws = {
    enable = true;

    profiles = {
      default = {
        accessKeyId = "AKIAIOSFODNN7EXAMPLE";
        secretAccessKey = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY";
      };
    };

    ssoProfiles = {
      test = {
        sso_start_url = "https://my-company.awsapps.com/start";
        sso_account_id = "123456789012";
        sso_role_name = "admin";
        sso_region = "ap-southeast-2";
        region = "ap-southeast-2";
      };

      prod = {
        sso_start_url = "https://my-company.awsapps.com/start";
        sso_account_id = "210987654321";
        sso_role_name = "admin";
        sso_region = "ap-southeast-2";
        region = "ap-southeast-2";
      };
    };
  };
```

When `ssoProfiles` are defined, an AWS SDK `aws sso login --profile <name>` command can be used to log in to AWS.
