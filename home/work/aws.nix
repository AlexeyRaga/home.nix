{ pkgs, config, lib, ... }:

with lib;

{
  tools.aws = {
    sessions = {
    #   ep = {
    #     sso_start_url = "https://educationperfect.awsapps.com/start";
    #     sso_region = "ap-southeast-2";

    #     profiles = {
    #       test = {
    #         sso_account_id = "327162508743";
    #         sso_role_name = "admin";
    #       };
    #     };
    #   };
    # };
  };
}
