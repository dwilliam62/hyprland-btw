{
  config,
  pkgs,
  inputs,
  lib,
  userName,
  ...
}: let
  rofiLegacyMenu = import ./config/scripts/rofi-legacy.menu.nix {inherit pkgs;};
  DropTerminal = import ./config/scripts/DropTerminal.nix {inherit pkgs;};
  configMenu = import ./config/scripts/config-menu.nix {inherit pkgs;};
  keybindsMenu = import ./config/scripts/keybinds.nix {inherit pkgs;};
  hyprlandChangeLayout = import ./config/scripts/hyprland-change-layout.nix {inherit pkgs;};
  hyprlandCycleWindow = import ./config/scripts/hyprland-cycle-window.nix {inherit pkgs;};
  noctaliaMsg = import ./config/scripts/noctalia-msg.nix {inherit pkgs;};
  sessionLogout = import ./config/scripts/session-logout.nix {inherit pkgs;};
  rebuildScript = import ./config/scripts/rebuild.nix {inherit pkgs;};
  updateScript = import ./config/scripts/update.nix {inherit pkgs;};
  rebuildBootScript = import ./config/scripts/rebuild-boot.nix {inherit pkgs;};
  updateBootScript = import ./config/scripts/update-boot.nix {inherit pkgs;};
in {
  imports = [
    ./config/terminals/alacritty.nix
    ./config/editors/bugsvim.nix # bugsvim NeoVIM config
    ./config/cli/atuin.nix # Atuin shell history
    ./config/cli/cava.nix # Audio visualize Dracula theme (others in file)
    ./config/yazi/default.nix # TUI File Manager
    ./config/terminals/ghostty.nix # Ghostty and ghostty-bg
    ./config/cli/git.nix #config git settings AND username/EMail
    ./config/cli/htop.nix # htop monitor
    ./config/cli/btop.nix # btop monitor
    ./config/cli/freebuff-cli.nix # freebuff coding agent (npm launcher)
    ./config/terminals/kitty.nix #kitty term and kitty-bg (background in kitty)
    ./config/mangowc.nix # Mango (mangowm) compositor config
    ./config/noctalia.nix # Noctalia QuickShell wiring (fronm ddubsos)
    ./config/overview.nix # Quickshell-overview workspace preview
    ./config/terminals/wezterm.nix # Wezterm terminal
    ./config/editors/vscode.nix # w/plugins and nero hyprland theme
    ./config/zsh.nix # Cfg zsh from @justaguylinux
    # Build and install gh0stzk/st (st-graphics) on rebuilds
    ./config/terminals/st-gh0stzk.nix
    ######################################################################
    # These are two alternate nvim configs
    # Nixvim is now nearly idendtical to bugsvim
    # In future I will most likely switch to nixvim
    #./config/editors/nixvim.nix # Nixvim NeoVIM config
    #./config/editors/nvf.nix # nvf alternate NVIM config
    ######################################################################
  ];
  home = {
    username = lib.mkDefault userName;
    homeDirectory = lib.mkDefault "/home/${userName}";
    stateVersion = "25.11";
    sessionVariables = {
      GTK_THEME = "Adwaita:dark";
      #GTK_THEME = "Dracula";
    };
    packages = [
      rofiLegacyMenu
      DropTerminal
      configMenu
      keybindsMenu
      hyprlandChangeLayout
      hyprlandCycleWindow
      noctaliaMsg
      sessionLogout
      rebuildScript
      updateScript
      rebuildBootScript
      updateBootScript
    ];
  };

  programs = {
    # Desktop-notification update checks; bar wiring is left to each project.
    freebuff-cli.enable = true;

    neovim = {
      enable = false; # HM's Neovim stays off; the config comes from bugsvim.nix
      defaultEditor = true;
    };
    bash = {
      enable = true;
      shellAliases = {
        ll = "eza -la --group-dirs-first --icons";
        v = "nvim";
      };
      # The block below is for commands that should run every time a terminal starts.
      initExtra = ''
        # Source the personal file for all interactive shell sessions
        if [ -f ~/.bashrc-personal ]; then
         source ~/.bashrc-personal
        fi
      '';
      # NOTE: Do not auto-start a compositor from profileExtra. greetd sources
      # /etc/profile and $HOME/.profile before exec'ing the selected session
      # command, so an `exec start-hyprland` here hijacks every login session
      # (including Mango) and makes logout/login always land in Hyprland.
      # Session selection is handled by the greetd/Noctalia greeter instead.
    };

    #  Enables seemless zoxide integration
    zoxide = {
      enable = true;
      enableZshIntegration = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      options = [
        "--cmd cd"
      ];
    };

    eza = {
      enable = true;
      icons = "auto";
      enableBashIntegration = true;
      enableZshIntegration = true;
      enableFishIntegration = true;
      git = true;
      extraOptions = [
        "-all"
        "--group-directories-first"
        "--no-quotes"
        "--header" # Show header row
        "--git-ignore"
        "--classify" # append indicator (/, *, =, @, |)
        "--hyperlink" # make paths clickable in some terminals
      ];
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Adwaita-dark";
    };
  };

  # GTK theme configuration
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "al-beautyline";
    };
    gtk3.extraConfig = {
      "gtk-application-prefer-dark-theme" = 1;
    };
    gtk4 = {
      theme = config.gtk.theme;
      extraConfig = {
        "gtk-application-prefer-dark-theme" = 1;
      };
    };
  };

  # Warp AppImage launcher entry and wrapper.
  #
  # ~/.local/bin/warp wraps the AppImage to strip stray %U/%u tokens that some
  # desktop launchers forward literally, and provides a stable CLI command.
  home.file.".local/bin/warp" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      # Strip any stray %U or %u passed by desktop launchers
      args=()
      for arg in "$@"; do
        if [ "$arg" != "%U" ] && [ "$arg" != "%u" ]; then
          args+=("$arg")
        fi
      done
      exec "$HOME/AppImages/Warp-x86_64.AppImage" "''${args[@]}"
    '';
  };

  # Managed directly under XDG_DATA_HOME (~/.local/share/applications), which
  # takes precedence over XDG_DATA_DIRS. This is deliberate: the Warp AppImage
  # self-installs its own warp.desktop into ~/.local/share/applications and
  # rewrites it on launch, which can point the launcher at a stale/extracted
  # path. Owning the file declaratively (a read-only store symlink) stops that
  # and pins the entry to the stable wrapper/AppImage path, so replacing
  # ~/AppImages/Warp-x86_64.AppImage with a new version keeps the menu working.
  home.file.".local/share/applications/warp.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Version=1.0
    Name=Warp
    GenericName=TerminalEmulator
    Comment=Warp Terminal
    Exec=${config.home.homeDirectory}/.local/bin/warp
    TryExec=${config.home.homeDirectory}/AppImages/Warp-x86_64.AppImage
    Icon=${config.home.homeDirectory}/AppImages/.icons/warp.png
    Terminal=false
    Categories=System;TerminalEmulator;
    Keywords=shell;prompt;command;commandline;cmd;
    StartupWMClass=dev.warp.Warp
    MimeType=x-scheme-handler/warp;
  '';

  # Seed wallpapers
  home.activation.seedWallpapers = lib.hm.dag.entryAfter ["writeBoundary"] ''
    set -eu
    SRC=${./config/wallpapers}
    DEST="$HOME/Pictures/Wallpapers"
    mkdir -p "$DEST"
    # Copy each file only if it doesn't already exist
    find "$SRC" -maxdepth 1 -type f -print0 | while IFS= read -r -d $'\0' f; do
      bn="$(basename "$f")"
      if [ ! -e "$DEST/$bn" ]; then
        cp "$f" "$DEST/$bn"
      fi
    done
  '';

  # Link local icon theme
  home.file.".local/share/icons/al-beautyline".source = ./config/local.icons/al-beautyline;

  # Migrate away from the legacy layout where ~/.config/hypr was a
  # whole-directory symlink into the read-only Nix store. The declaration below
  # uses `recursive = true`, which needs a real, writable directory at
  # ~/.config/hypr. If the stale symlink is left in place, Home Manager's link
  # generation traverses it into the store and aborts the whole activation with
  # "Read-only file system". Drop that stale link before linking so the
  # transition is automatic. Only a symlink that resolves into the Nix store is
  # removed; a real directory or a user-owned symlink is left untouched.
  home.activation.removeStaleHyprLink = lib.hm.dag.entryBefore ["linkGeneration"] ''
    hyprPath="$HOME/.config/hypr"
    if [[ -L "$hyprPath" ]]; then
      hyprTarget="$(readlink -f "$hyprPath" || true)"
      case "$hyprTarget" in
        /nix/store/*)
          run rm -f -- "$hyprPath"
          ;;
      esac
    fi
  '';

  # Config apps
  # recursive so the generated Noctalia config below can coexist with the
  # symlinked tree (a plain directory symlink cannot be written into).
  home.file.".config/hypr" = {
    source = ./config/hypr;
    recursive = true;
  };
  # Noctalia config with the real home directory substituted for @HOME@.
  home.file.".config/hypr/noctalia/config.toml".source = pkgs.replaceVars ./config/noctalia/noctalia-config.toml {
    HOME = config.home.homeDirectory;
  };
  home.file.".config/waybar".source = ./config/waybar;
  home.file.".config/fastfetch".source = ./config/fastfetch;
  home.file.".config/foot".source = ./config/terminals/foot;
  home.file.".bashrc-personal".source = ./config/.bashrc-personal;
  home.file.".zshrc-personal".source = ./config/.zshrc-personal;
  home.file.".config/tmux/tmux.conf".source = ./config/terminals/tmux.conf;
  home.file.".config/starship.toml".source = ./config/starship.toml;
  home.file.".config/rofi/legacy.config.rasi".source = ./config/rofi/legacy.config.rasi;
  home.file.".config/rofi/legacy-rofi.jpg".source = ./config/rofi/legacy-rofi.jpg;
  home.file.".config/rofi/config-menu.rasi".source = ./config/rofi/config-menu.rasi;
  home.file.".config/swaync/images".source = ./config/swaync/images;
}
