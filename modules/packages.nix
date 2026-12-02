{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.dotfiles.jujutsu.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Whether to install the nixpkgs jujutsu package (disable on machines that provide an external/internal jj binary).";
  };

  config = {
    # Packages to install in the user profile via Home Manager.
    # Add or uncomment CLI tools, development dependencies, and applications here.
    home.packages =
      (with pkgs; [
        # Basic CLI utilities & modern replacements
        bandwhich # Per-process/connection network bandwidth monitor
        bat # Syntax-highlighted cat replacement
        btop # Resource monitor (replaces htop)
        cliphist # CLipboard history
        cyme # Modern USB bus & topology viewer (replaces lsusb)
        difftastic # Structural AST diff tool
        dix # Fast Nix closure diff tool
        duf # Modern df replacement
        dust # Modern du replacement
        eza # Modern ls replacement
        fastfetch # System information fetcher
        fd # Modern find replacement
        fzf # Command-line fuzzy finder (replaces peco)
        glow # Terminal markdown renderer
        jq # Command-line JSON processor
        just # Command runner for project workflows
        mergiraf # Structural AST merge tool
        mise # Polyglot tool version & environment manager
        nerd-fonts.blex-mono # IBM Plex Mono Nerd Font
        nerd-fonts.fira-code # Fira Code Nerd Font
        nh # Nix CLI helper
        nil # Nix language server
        nix-melt # Ranger-like viewer for flake.lock
        nix-output-monitor # Pretty Nix build output monitor (nom)
        nix-tree # Interactive Nix dependency tree browser
        nixd # Nix language server
        nvd # Nix/NixOS package version diff tool
        procs # Modern process viewer with tree & socket mapping (replaces ps)
        ripgrep # Modern grep replacement
        tio # Serial device I/O tool
        tmux # Terminal multiplexer
        tree # Directory tree listing
        unzip # ZIP archive extractor
        viddy # Modern watch command
        yazi # Terminal file explorer
        zoxide # Smarter cd command
      ])
      ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux (
        with pkgs;
        [
          alacritty # GPU-accelerated terminal emulator
          brightnessctl # Backlight brightness control for Sway
          libnotify # Desktop notification CLI (notify-send)
          pavucontrol # PulseAudio / PipeWire volume control GUI for Waybar
          playerctl # MPRIS media player controller (used by Waybar custom/media)
          rofi # Application launcher (Mod+D)
          sway-contrib.grimshot # Wayland screenshot helper
          wireplumber # PipeWire session manager CLI (wpctl)
          wl-clipboard # Wayland clipboard utilities (wl-copy/wl-paste)
        ]
      )
      ++ lib.optionals config.dotfiles.jujutsu.enable [
        pkgs.jujutsu # Git-compatible VCS
      ];
  };
}
