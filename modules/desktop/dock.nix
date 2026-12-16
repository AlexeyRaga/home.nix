{ lib, ... }:
{
  system.defaults.dock = {
    # Whether to automatically hide and show the Dock. Default is false.
    autohide = lib.mkDefault false;
    # Sets the speed of the autohide delay. Default is "0.24".
    autohide-delay = lib.mkDefault 0.0;
    # Sets the speed of animation when hiding/showing the Dock. Default is "1.0".
    autohide-time-modifier = lib.mkDefault 1.0;
    # Position of dock. Default is "bottom"; alternatives are "left" and "right".
    orientation = lib.mkDefault "bottom";
    # Whether to make icons of hidden applications translucent. Default is false.
    showhidden = lib.mkDefault true;
    # Show recent applications in the dock. Default is true.
    show-recents = lib.mkDefault false;
    # Show only open applications in the Dock. Default is false.
    static-only = lib.mkDefault false;
    # Size of the icons in the Dock. Default is 64.
    tilesize = lib.mkDefault 32;
  };
}

