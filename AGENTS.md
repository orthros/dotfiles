# Repository Agent Instructions (`dotfiles`)

These instructions apply specifically to work in the `dotfiles` repository and complement the global user instructions (`config/agents/AGENTS.md`).

## Architecture & Repository Layout

* **`flake.nix`**: Defines inputs (`nixpkgs`, `home-manager`, `vim-config`), the `default` `homeConfiguration` (`orthros`), `homeManagerModules.default`, `formatter` (`nixfmt-tree`), and `checks` (`default` activation package build and `lint` check derivation).
* **`home.nix`**: Root Home Manager module entry point importing `./modules/*` and configuring `nh`, `home-manager`, and `xdg`.
* **`modules/dotfiles.nix`**: Symlinks root dotfiles (`home.file`), explicit XDG configurations (`xdg.configFile`), GnuPG configs, and global AI agent instructions/skills (`dotfiles.agentInstructionsFile`, `dotfiles.extraAgentInstructions`, `dotfiles.agentSkills`).
* **`modules/noctalia.nix`**: Configures the Noctalia Wayland desktop shell, synchronized Sway/Hyprland/Umbriel configurations, and per-output scaling (`dotfiles.desktop.outputScale`).
* **`modules/packages.nix`**: Declarative user packages installed via `home.packages` (`dotfiles.jujutsu.enable` gates `pkgs.jujutsu`).
* **`modules/theme/`**: Unified palette system (`presets.nix` and `default.nix`). Renders `@token@` templates from `config/` and layers them onto static base configurations.
* **`config/`**: Source configuration files and `@token@` templates.

## Nix, Home Manager & Dotfiles Best Practices

1. **No Hardcoded Nix Store Paths in Runtime Configs**:
   * Do **not** bake `/nix/store/...` paths (e.g., via `lib.getExe` or package interpolation) into user-facing runtime configuration files (Sway, Hyprland, Umbriel, tmux, Zellij, Zsh, etc.) for binaries that are installed in the user profile or system `PATH`.
   * Invoke binaries by their bare command name (e.g., `noctalia`, `alacritty`, `hyprctl`, `umbriel`) so running sessions immediately pick up updated binaries from `PATH` after `nh home switch` without requiring a compositor or session restart.
   * **Exceptions**: Build-time derivation commands (such as `pkgs.runCommand` validators like `${lib.getExe pkgs.umbriel} config validate` or `sass`) and Home Manager activation/onChange hooks where `PATH` is minimal.

2. **Explicit File Mapping (No Wholesale Directory Symlinks)**:
   * Map individual files explicitly in `xdg.configFile` or `home.file` (e.g., `"alacritty/alacritty.toml".source = ...`) rather than symlinking entire top-level tool directories unless recursive linking is strictly intended. This prevents read-only Nix store symlinks from blocking tools that write runtime state, cache, or lockfiles into their config directories.
   * If an application must mutate its own config file at runtime (such as `btop.conf`), manage it via a `home.activation` script rather than a read-only `xdg.configFile` symlink.

3. **Unified Theme System (`modules/theme`)**:
   * Never hardcode hex color values directly in individual tool configs when adding or updating themes.
   * Use the `@token@` template mechanism in `modules/theme/default.nix` (`renderTemplate`) or reference `config.dotfiles.theme.<color>` in Nix modules so all palette presets (`cherry-blossom`, `night`, `storm`, `moon`, `storm-neon`) remain synchronized.

4. **Desktop & Compositor Parity**:
   * When modifying keybindings, window rules, output scaling, or session commands in `modules/noctalia.nix` or `config/sway/config`, keep Sway, Hyprland, and Umbriel configurations synchronized unless a feature is specific to one compositor.
   * Umbriel configuration changes in `modules/noctalia.nix` are validated at build time via `umbriel config validate`.

5. **Downstream Override Hygiene**:
   * Because `homeManagerModules.default` is consumed by external flake configurations, use `lib.mkDefault` on options or file sources that downstream hosts may override, and provide clean `options.dotfiles.*` toggles where appropriate.

## Linting, Formatting & Verification

Always run the repository checks via `just` (or `nix`) before concluding any change:

* **Format Nix files**:
  ```bash
  just fmt
  ```
* **Run all linters and build checks**:
  ```bash
  just check
  ```
  `just check` (`nix flake check`) builds the full Home Manager activation package and runs the `lint` derivation, which enforces:
  * **Nix**: `nixfmt --check`, `statix check`, and `deadnix --fail` across `flake.nix`, `home.nix`, `modules/*.nix`, and `modules/theme/*.nix`.
  * **Shell**: `shellcheck` on `config/motd/99-custom`, `config/vlock/vlockrc`, and `config/zsh/{aliases,functions,git-utils.sh,path}`, plus `zsh -n` syntax validation across all Zsh files.
  * **Python**: `ruff check` and `ruff format --check` on `config/waybar/mediaplayer.py`.
  * **Config Syntax**: `tomllib` validation on TOML files (`config/alacritty/*.toml`, `config/herdr/config.toml`, `config/jj/config.toml`, `config/mise/config.toml`) and JSONC validation on `config/waybar/config.jsonc`.
  * **When adding new scripts or TOML/JSONC/Nix files**: Register them in the `checks.${system}.lint` block in `flake.nix` so they are continuously validated.

## Commit Message Convention

* Format change descriptions with a bracketed scope prefix matching the repository history:
  ```text
  [<scope>]: <concise summary in imperative mood>
  ```
  Examples: `[noctalia]: ...`, `[theme, waybar]: ...`, `[zsh]: ...`.
