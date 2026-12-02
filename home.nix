{ config, lib, ... }:

{
  imports = [
    ./modules/dotfiles.nix
    ./modules/noctalia.nix
    ./modules/packages.nix
    ./modules/theme
  ];

  home.sessionVariables.EDITOR = lib.mkDefault "nvim";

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

    rmpc = {
      enable = lib.mkDefault true;
      config = lib.mkDefault ''
        #![enable(implicit_some)]
        #![enable(unwrap_newtypes)]
        #![enable(unwrap_variant_newtypes)]
        (
            address: "127.0.0.1:6600",
            password: None,
            theme: "dotfiles",
            cache_dir: "${config.xdg.cacheHome}/rmpc",
            volume_step: 5,
            max_fps: 60,
            scrolloff: 2,
            wrap_navigation: true,
            enable_mouse: true,
            enable_config_hot_reload: true,
            status_update_interval_ms: 1000,
            select_current_song_on_change: true,
            browser_song_sort: [Disc, Track, Artist, Title],
            album_art: (
                method: Auto,
                max_size_px: (width: 1200, height: 1200),
                disabled_protocols: [],
                vertical_align: Center,
                horizontal_align: Center,
            ),
        )
      '';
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
