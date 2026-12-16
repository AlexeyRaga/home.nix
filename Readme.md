# macOS Nix configuration

[nix-darwin](https://github.com/LnL7/nix-darwin) is the single entry point. It manages system settings and Homebrew and runs [Home Manager](https://github.com/nix-community/home-manager) for the primary user.

## Installation

1. Install [Nix](https://nixos.org/download.html)
   
   The command line at the time of writing is:
   ```bash
    $ sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install)
   ```
   but check the page anyway.


2. (MacOS only) Install [Homebrew](https://brew.sh/)
   ```
   $ /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

3. Clone this repository as your local `~/.nixpkgs` or,better, have your own fork.</br>

4. :exclamation: Edit `flake.nix` and **specify your own user details**.

5. :warning: Work config ([home/work/default.nix](./home/work/default.nix)) requires some passwords to be found in `1Password`. Review the config and update if needed. 

6. Add your changes to `git`:
   ```bash
    $ git add .
   ```
   Annoyingly Nix flakes only include files tracked by Git, so be sure to add every file you want to be included in your configuration.

7. Switch the profile:
   ```bash
    $ sudo nix run --extra-experimental-features 'nix-command flakes' nix-darwin/master#darwin-rebuild -- switch --flake .
   ```

At this point everything should be installed and the environment should be ready to rock.
Restart the shell if you haven't paid attention to the prompt :)

After your first successfful switch, you should be able to use just
```bash
$ sudo darwin-rebuild switch --flake .
```

## Updating the configuration

Make changes to the configuration files and add them to `git`.
Then run `sudo darwin-rebuild switch --flake .` to switch to the updated configuration.

## macOS apps

Use [profiles/macbook/apps.nix](./profiles/macbook/apps.nix) to select and configure apps, or list simple Homebrew installs under `brews.apps`. App features are discovered in [`modules/apps/`](./modules/apps), but discovery does not turn on an app's `enable` option.

Keep an app's install and configuration in one feature module. A native nix-darwin module can declare `homebrew.casks` or `homebrew.brews`, use Nix dependencies from `pkgs`, and set user packages, files, defaults, or activation under `home-manager.users.${user.name}`. For an example that uses both Homebrew and Nix dependencies, see [the OpenCode feature](./modules/apps/opencode/default.nix).

Homebrew cleanup is set to `zap`: removing an app from the generated Brewfile can uninstall it and remove associated data. Compare the Brewfile before switching after changes to app imports.

## Your system configuration

Set system policy in the [MacBook profile](./profiles/macbook/default.nix) and app selection in its [app profile](./profiles/macbook/apps.nix). Edit user settings and packages in [home/default.nix](./home/default.nix) and [home/packages.nix](./home/packages.nix).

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
