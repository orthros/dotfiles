{ config, lib, ... }:

{
  imports = [
    ./modules/dotfiles.nix
    ./modules/noctalia.nix
    ./modules/packages.nix
    ./modules/theme
  ];

  programs = {
    direnv = {
      enable = lib.mkDefault true;
      nix-direnv.enable = lib.mkDefault true;
    };

    nh = {
      enable = lib.mkDefault true;
      flake = lib.mkDefault "${config.home.homeDirectory}/.config/home-manager";
      clean = {
        enable = lib.mkDefault true;
        extraArgs = lib.mkDefault "--keep 5 --keep-since 7d";
      };
    };

    zellij = {
      enable = lib.mkDefault true;
      layouts.default = lib.mkDefault ''
        layout {
            default_tab_template {
                children
                pane size=1 borderless=true {
                    plugin location="zellij:tab-bar"
                }
                pane size=1 borderless=true {
                    plugin location="zellij:status-bar"
                }
            }
        }
      '';
    };

    # Let Home Manager install and manage itself.
    home-manager.enable = true;
  };

  # Enable XDG base directory support (~/.config, ~/.local/share, etc.)
  xdg.enable = true;
}
