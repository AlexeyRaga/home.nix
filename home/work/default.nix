{ lib, pkgs, ... }:
let
  discover = import ../../lib/discover.nix { inherit lib; };
in
{
  imports = [ ./aws.nix ./ep-registry.nix ] ++ discover { dir = ../../modules/work; };

  home = {
    sessionVariables = {
    };
  };

  home.packages = [
    pkgs.github-copilot-cli
  ];

  tools.dotnet = {
    nugetSources = {
      # "ep-github" = {
      #   url = "https://nuget.pkg.github.com/EducationPerfect/index.json";
      #   userName = "%EP_NUGET_SOURCE_USER%";
      #   password = "%EP_NUGET_SOURCE_PASS%";
      # };
    };
  };

  secureEnv.onePassword = {
    enable = true;
    sessionVariables = {
      # EP_NUGET_SOURCE_PASS = {
      #   account = "educationperfect.1password.com";
      #   vault = "Employee";
      #   item = "Github Token";
      #   field = "password";
      #   required = true; # Critical for work development
      # };
    };
  };
}
