# CHANGELOG for Hyprland-btw project

## Started: 11/17/25

## Author: Don Williams (ddubs)

## Inspired by: Tony,btw YouTube Video. (See README.md)

#### Hyprland-btw v0.6.0

- Added:
  - `mango-toml-rehearsal` flake check (`checks.x86_64-linux`)
    - Runs `tests/mango-toml-rehearsal.sh` from `nix flake check`
    - Provides bash, coreutils, diffutils, findutils, gawk, grep, sed and
      python3 to the sandbox so the rehearsal can parse the TOMLs, render the
      config with `mango -p` and exercise the merge behaviour

- Updated:
  - `bugsvim` synced to upstream NeoVim 0.13-compatible revision (`b59910f`)
    - Upstream commits `054f261` ("Added NVIM v13.x compatibility and
      improvements", tested on NeoVim 0.13.0 and 0.12.6/0.12.7) and `b59910f`
      ("Fixed checkhealth errors"); `config/editors/bugsvim-nvim/` is now
      identical to upstream `nvim/` (`diff -rq` shows no differences)
    - `lua/config/autocmds.lua`: the `TextYankPost` highlight checks
      `vim.fn.has('nvim-0.13')` and calls `vim.hl.hl_op` on NeoVim 0.13+,
      keeping `vim.hl.on_yank` on 0.12, so the deprecated 0.13 call is gone
      without breaking 0.12
    - `lua/servers/init.lua`: shared LSP capabilities are set once with
      `vim.lsp.config('*', { capabilities = capabilities })`; all 13 server
      modules (`bashls`, `clangd`, `cssls`, `gopls`, `html`, `hyprls`,
      `lua_ls`, `nil_ls`, `pyright`, `rust_analyzer`, `tailwindcss`, `ts_ls`,
      `zls`) no longer take a `capabilities` argument and load as
      `require 'servers.<name>()'`
    - `lua/plugins/nvim-lspconfig.lua`: the duplicate `vim.diagnostic.config`
      setup is removed; the remaining setup stays in `lua/config/lazy.lua`
    - `lua/plugins/snacks.lua` and `lua/config/lazy.lua`: `vim.loop` replaced
      by `vim.uv`
    - `lua/config/globals.lua`: `vim.g.loaded_perl_provider = 0` disables the
      unused Perl provider, so `:checkhealth` no longer warns about the
      missing `Neovim::Ext` module
    - `.luacheckrc`: added the `dd` and `bt` globals; formatting-only changes
      in `blink-cmp.lua`, `markdown-preview.lua`, `markdown.lua`, `noice.lua`,
      `nvim-dap.lua` and `utils/diagnostics.lua`
    - New upstream content this repo did not have yet: Go and Zig support
      (`lua/servers/gopls.lua`, `lua/servers/zls.lua`, the `zig` treesitter
      parser, `goimports`/`gofmt` and `zigfmt` formatters, the `golangci-lint`
      linter)
    - `config/editors/bugsvim.nix`: added a Home Manager assertion for NeoVim
      0.12+; `pkgs.neovim` stays unpinned, so a nixpkgs bump from 0.12.7 to
      0.13.x needs no change in this module
    - `config/editors/bugsvim.nix`: installs the toolchain the new config calls
      (`gopls`, `zls`, `go`, `zig`, `gotools`, `golangci-lint`, `rustc`,
      `cargo`)
    - Upstream also raised its documented minimum to 0.12 in `README*.md`,
      `INSTALL*.md`, `WARP.md` and the ten `installers/install-*.sh` scripts;
      those files are not bundled in this repo
    - Verified: `stylua --check lua/` and `luacheck lua/` pass in
      `config/editors/bugsvim-nvim/` (40 files, 0 warnings, 0 errors) and
      `alejandra --check config/editors/bugsvim.nix` passes, and `nix eval` of
      `home.activation.bugsvimSetup.data` for `hyprland-btw-vm` succeeds;
      starting NeoVim with the new config was not tested
    - Not touched: `config/editors/nixvim.nix` still calls deprecated
      `vim.hl.on_yank` for NeoVim 0.13
  - `HYPRBTW` is `0.6.0` in `config/hypr/lua/env.lua`, `config/mangowc/env.toml`
    and `config/mangowc/autostart.sh`
  - `config/scripts/config-menu.nix` also probes `$PWD`, so it finds the
    checkout when the session was started outside `~/hyprland-btw`
  - `.gitignore` covers `install_*.log`, `result`/`result-*` and
    `hosts/*/hardware.nix.backup.*`
  - `AGENTS.md` points the pinned Neovim input at `nixos-26.05`
  - Stale comments in `home.nix` (the active editor is bugsvim, not nixvim)
    and `configuration.nix` (zram percentage, duplicate `allowUnfree` note)

- Fixed:
  - SUPER+SHIFT+comma called `nocalia-msg`, which does not exist; the bind now
    calls `noctalia-msg settings-toggle`
  - SUPER+S ran `snip`, which is not installed; it now runs
    `hyprshot -m output -o ~/Pictures/Screenshots`
  - `config/scripts/noctalia-msg.nix` captured `$?` after `fi`, where it is
    always 0, so a failed `noctalia msg` was reported as success and the
    remaining displays were never tried; each failure is now recorded in its
    `else` branch
  - `config/scripts/session-logout.nix` used
    `pkill -x "Hyprland|mango"`; `pkill -x` has no alternation, so the fallback
    killed nothing - it now runs one `pkill -x` per compositor
  - `install.sh` could not match `hostName = lib.mkDefault "..."`, so the
    generated host name was never written; the pattern now allows the
    `lib.mkDefault` wrapper and the replacement keeps group 1, so the
    `networking.hostName = ` prefix survives
  - `config/cli/btop.nix` pointed the theme at `/usr/share/btop/themes`, which
    does not exist on NixOS; it now uses `${pkgs.btop}/share/btop/themes`
  - `config/terminals/wezterm.nix` assigned `config.font`/`config.font_size`
    twice, discarding the Maple Mono fallback list; the duplicate and the
    unused `is_nvidia_gpu()` helper are gone

#### Hyprland-btw v0.5.9

- Added:
  - overlay for nixpkgs cargo build change 
    -waiting for upstream to catch up w/changes 
 - switched to waybar from nixokgs vs. source 
   - No long build time 
   - Default is Noctalia shell 
   - waybar 15.0 vs. 16.0 from source

#### Hyprland-btw v0.5.8

- Added:
  - `rebuild-boot` and `update-boot` helper scripts
    - `config/scripts/rebuild-boot.nix` and `config/scripts/update-boot.nix`, both registered in `home.nix`
    - Same flake discovery and same `nh`-or-`nixos-rebuild` fallback as `rebuild`/`update`, but they call `nh os boot` / `nixos-rebuild boot`, so the new generation is made the boot default instead of being activated in the running session
    - No `systemd-machined` pre-flight, unlike `rebuild`/`update`: `boot` activates nothing in the running session, so the socket activation conflict cannot happen
    - Written for changes that should land on the next reboot, e.g. a login manager or driver change
  - `freebuff-cli` is now a portable Home Manager module, shared with the
    NixOS-Hyprland and ddubsos flakes
    - `programs.freebuff-cli.{enable,notifications.enable,checkForUpdates.enable,checkForUpdates.interval}`
    - Update checks cache the npm `latest` answer for six hours and warn on
      launch when the downloaded binary is behind; `FREEBUFF_CLI_CACHE_TTL`
      overrides the TTL in seconds (`0` disables it)
    - `--update` drops the npx cache entry and the downloaded binary, then
      reruns the launcher so it re-downloads the current release
    - `-h/--help` documents the wrapper's own flags instead of forwarding to
      freebuff, and `--upgrade` is accepted as an alias for `--update`; the
      update and `--version` paths drain the terminal's pending OSC 11 colour
      reply so it cannot leak into the next prompt
    - `--check` prints both versions, `--status` prints one JSON line for a bar,
      and `--notify` raises one desktop notification per published version
    - `freebuff-cli-check` systemd user timer every four hours replaces
      `freebuff-cache-warm`; it runs `--notify`, or `--check` when notifications
      are disabled

- Updated:
  - `README.md` repository layout tree lists the two new scripts
  - The Mango `HYPRBTW` copies in `config/mangowc/env.toml` and `config/mangowc/autostart.sh` were still on `0.5.7`
  - `home.nix` enables `programs.freebuff-cli`, so update checks surface as desktop
    notifications

- Removed:
  - The Noctalia `tordex/stdout` freebuff widget and its `[plugins]` entry
    - `config/noctalia/noctalia-config.toml` is back to the stock bar
    - Updates arrive as desktop notifications; `--status` is still available for
      a Noctalia or Waybar module that wants to poll it

- Fixed:
  - `tectonic` cannot build on nixpkgs 26.11 and later, aborting `nh os switch`
    - nixpkgs 26.11 made `rustPlatform.cargoSetupHook` export
      `AWS_LC_SYS_USE_SYSTEM=1`, `ZSTD_SYS_USE_PKG_CONFIG=1`,
      `OPENSSL_NO_VENDOR=1` and similar variables for every Rust build
      (release note `rl-2611`, `pkgs/build-support/rust/hooks/cargo-setup-hook.sh`),
      so crates are expected to link the Nixpkgs libraries instead of their
      bundled copies
      - A package that does not add `pkg-config` plus the matching library to
        its build inputs then panics in a build script
      - `tectonic` 0.17.0, installed by `config/editors/bugsvim.nix`, does:
        `AWS_LC_SYS_USE_SYSTEM=1 requires a system-installed AWS-LC, but none was found.`
        from `aws-lc-sys` 0.42.0
      - The same class of failure hits other Rust packages on 26.11, e.g.
        `below`, `proxmox-backup-client` and `syswatch` fail with
        `Can't probe for zstd in pkg-config` from `zstd-sys` - none of those are
        installed here, so `tectonic` is the only package this repo has to opt out
    - `modules/overlays.nix` now sets `dontCargoUseSystemLibs = true` (the
      documented opt-out) on `tectonic-unwrapped`, so the crate builds its
      bundled AWS-LC again
    - Harmless on the currently locked nixpkgs (`13e5376`, 26.11.20261104),
      which has no `cargoUseSystemLibs` in its hook and ignores the flag
    - Temporary workaround - drop once nixpkgs fixes the package
  - `waybar` was compiled from source on every rebuild, where it failed
    - The locked nixpkgs-unstable has `waybar` 0.16.0, which has no binary-cache
      entry here, so `nh os switch` built it locally instead of substituting it
    - `modules/overlays.nix` now takes the prebuilt `waybar` 0.15.0 from the
      existing `nixpkgs-stable` input, so `config/packages.nix` keeps its plain
      `waybar` entry and nothing is compiled locally
    - Temporary pin - drop it once unstable's waybar is fixed, or once its
      cache entry exists again

#### Hyprland-btw v0.5.7

- Updated:
  - Mango session configs converted from `*.conf` to TOML for mango 0.18.x
    - `config/mangowc/`: `config.toml`, `env.toml`, `bind.toml`, `monitor.toml`, `tag.toml`, `rule.toml`, `noctalia.toml`
    - Old key names replaced with the 0.18 snake_case names (`exec_once`, `gap_outer_horizontal`, `border_px`, `fade_in_begin_opacity`, `numlock_on`, `default_master_factor`, `sloppy_focus`, ...)
    - `monitorrule`/`tagrule`/`windowrule` are now `[[rule.monitor_rule]]`, `[[rule.tag_rule]]` and `[[rule.window_rule]]` tables, with `isfloating`/`appid` renamed to `is_floating`/`app_id`
    - The repeated `source=` lines are one `source` array
    - `config/mangowc.nix` deletes leftover `*.conf` on activation, because mango prefers `config.conf` over `config.toml`
    - `bin/reload.sh` and `bin/toggle-outer-gaps.sh` edit the `.toml` files
    - README layout tree and the AGENTS.md release checklist point at `env.toml`

- Fixed:
  - `SUPER ALT + F` was bound twice: `set_proportion` and Nautilus; Nautilus is now `SUPER ALT + N`
  - The mouse wheel bound each axis twice (`viewtoleft`/`viewtoright` and the `*_have_client` pair); kept the `*_have_client` versions
  - The Mango copy of `HYPRBTW` still reported `0.5.3` in `env.toml` and `autostart.sh`

#### Hyprland-btw v0.5.6

- Added:
  - `SUPER SHIFT + E` opens the settings menu (`config-menu`)
    - Sits alongside the existing `SUPER SHIFT + C`; both open the same menu

- Fixed:
  - `idle_cursor_timeout` in `config/hypr/lua/settings.lua` was 30 max value 20
  - eval warning `stdenv.isLinux is deprecated, use stdenv.hostPlatform.isLinux instead`
    - Came from the `synfetch` flake input, not from this repo
    - `modules/overlays.nix` now builds the same `writeShellApplication` locally
      from the input's script, using `stdenv.hostPlatform.isLinux`
    - Go back to `inputs.synfetch.packages.<system>.default` once upstream is fixed
  - Invalid `nixpkgs-stable` URL
  - `nixvim` flake input never used and didn't have `follow nixpkgs`
  - `alejandra` flake input missing `follow nixpkgs`
  - `Freedeskop` setting had security issue
  - Duplicate `AllowUnFree` setting
  - `kitty` and `alacritty` could not start on a VM (`virgl`)
    - Hyprland 0.57 added `quirks:skip_non_kms_dmabuf_formats`, which defaults to `true`
      - It advertises only the renderer dmabuf formats that can be imported into KMS
      - On `virtio-gpu` that leaves `XRGB8888` only, so no alpha `EGLConfig` exists
    - GLFW asks for `EGL_ALPHA_SIZE 8`, so `kitty` exited with `EGL: No EGLConfigs returned`
    - `config/hypr/lua/settings.lua` now sets `quirks.skip_non_kms_dmabuf_formats = false`, so the full format list is advertised
      - Matches the fix already in `Hyprland-Dots` (`config/hypr/lua/settings.lua`)
  - `config-menu` offered Hyprland config files that no longer exist
    - It still listed `hyprland.conf`, `env.conf`, `startup.conf`, `appearance.conf` and `hyprpaper.conf`
      - The `-f` guard silently skipped them, so the menu only ever showed dead entries
    - It now lists `hyprland.lua` and every `lua/*.lua` module (animations, decorations, env, keybinds, monitors, settings, startup, user_overrides, window_rules, workspaces)
  - README repository layout was still the pre-migration tree
    - It showed `config/hypr/*.conf` files and no `lua/` directory, so it predated the Lua config entirely
    - Regenerated with `tree -h -Q`; `config/local.icons/` (a vendored icon theme, ~14.8k files) is excluded and noted

- Removed:
  - `config/hypr/LegacyConf/` and `config/hypr/lua/compat_legacy.lua`
    - Left over from the Lua migration - the `*.conf` layout the Lua config replaced
    - `compat_legacy.lua` only ever `source`d `binds.conf` and `WindowRules.conf` from there, and `hyprland.lua` never loaded it
    - `LegacyConf` also carried the only other `env.conf` with a stale `HYPRBTW` version, so the release checklist drops it too

#### Hyprland-btw v0.5.5

- Added:
  - `butterview` image previewer from JustAGuylinux
    - Window rule: center, floating 70%
    - Binding `SUPERSHIFT + V` opens `$HOME/Pictures/Wallpapers/`
  - `ghee` GIT info viewer from JustAGuylinux
- Updated:
  - Bindings, began to organize by function
- Fixed:
  - `butterview` window rule never applied
    - Hyprland matches window rules with RE2 full match, and the title is `<file> — butterview`, so `^butterview` never matched
    - Title pattern is now `^.*butterview$`
  - Quickshell `overview` failed to load on rebuilds
    - `seedOverviewCode` did `rm -rf` + `cp -R` while quickshell watched the directory, so it reloaded against a missing or half-written tree
    - Seeding is now skipped when the deployed tree already matches the source, otherwise a staged copy is swapped in with renames
  - Noctalia did not start after logout/login
    - The unit exits 0 when the Wayland socket dies, which `Restart=on-failure` ignores, and `WantedBy=default.target` never re-fires because the user manager outlives the session
    - `startup.lua` now imports the session environment and starts `noctalia.service` on each Hyprland start

#### Hyprland-btw v0.5.4

- Updated `bugsvim` configuration to current version
  - `org.lua` added but not enabled yet
- Made the primary username configurable
  - Added `user.nix` as the single source of truth for the username
  - `flake.nix` reads `user.nix` and threads `userName` into `configuration.nix` and `home.nix`
  - `configuration.nix` now declares `users.users.${userName}` instead of a hardcoded user
  - `home.nix` derives `home.username` and `home.homeDirectory` from `userName`
- Fixed `install.sh`
  - Writes the chosen username to `user.nix` (no more sed patching `home.nix`)
  - Removed the logic that appended a second `users.users` block
  - Stages `user.nix` before `nixos-rebuild` so the flake sees it
- Made the Noctalia wallpaper path home-relative
  - Added `config/noctalia/noctalia-config.toml` using an `@HOME@` placeholder
  - Hyprland deploys it via `replaceVars`; Mango substitutes `$HOME` on activation
  - Removed the duplicate `noctalia/config.toml` files and the hardcoded `/home/dwilliams` paths
- Updated `README.md` snippets for the dynamic username

#### Hyprland-btw v0.5.3

- Fixed `install.sh`
  - Detects GPU
  - Hardened script
  - Fixed host handling
  - Updated docs
- Fixed yazi config

#### Hyprland-btw v0.5.2

- Fixed hyprland logout issue
- Fixed mango not starting from login mgr
- Added `mangowc`
  - Used config from mangowc project
- Updated version to v0.5.2
- Removed old overrides:
  - dwarfs
  - neovim
    - installed updated bugsvim config

#### Hyprland-btw v0.5.1

- Noctalia from nixpkgs
- Noctalia-greeter vs. ly
  - set `WLR_NO_HARDWAR$E_CURSOR=1`
    - For VM's and NVIDIA GPU profile
    - Otherwise mouse cursor upside down in greeeter
- Removed some old pkgs

#### Hyprland-btw v0.5.0

- Project now supports multiple hosts
  - Migrated VM and XPS15 hosts
  - Created document `HOWTO-Manage-Hosts.md`
  - Added pre-flight systemd-machined fix in rebuild and update helper scripts

#### Hyprland-btw v0.4.5

- Added overlay for dwarfs/gearlever
- Changed `fastfetch` logo
- Added `cliamp` and `shortwave`
- Fixed yazi startup and git errors

### Hyprland-btw v0.4.4

- Updated noctalia to v5.0.0
- Added systemd user service to start noctalia
- Updated keybinds for new version

#### Hyprland-btw v0.4.3

- Add: `wayle` Alternaive waybar option
- Updated `yazi` config for current version
  - Using HomeMgr to copy source files right now
  - Will convert to NIX later

#### Hyprland-btw v0.4.2

- Replaced noctalia flake with nixpkgs
- Replaced `quickshell` with `noctalia-qs`
- Add: `synfech`
- Replaced noctalia flake with nixpkgs
- Replaced `quickshell` with `noctalia-qs`
- Fixed workspace bindings

#### Hyprland-btw v0.4.1

- Added `appimage-run` and `gearlever`
- Removed `onlyoffice`
- Updated Hyprland to v0.55
- Migrated to LUA completely!
- Disabled `systemd gpt auto`
  - It enables swap partitions automatically
  - Converted to `zramswap` instead
- Updated to 7.0.x kernel
- Disable `webdav` it fails to build
- Fixed write permission errors w/`bigvim` on rebuild
  - HomeMgr now makes dir writeable
- Added `noctalia-qs` Their forked version of `quickshell`
- Pinned `neovim` to v11.5 from v12.0
  - NeoVIM v12.x breaks inline images for snacks plugin and markdown
  - Also pinned `tree-sitter` to v25.x

#### Hyprland-btw v0.4.0

- Added support for Intel-NVIDIA Hybrid laptops in `install.sh`
- Created branches for `hyprland-btw` VM and `XPS15` laptop
- Main branch is a copy of the VM branch
- Added config file for `btop`
- Added `bugsvim` NeoVIM configuration
- Fixed `overview` bindings
- Added volume controls

#### Hyprland-btw v0.3.9

- Added `SUPERALT Arrow`` keybinds for `swapwindow` L/R, U/D
- Hyprland v0.54.3
- Added `scolling` and `monocle` layouts
- Added layout toggle `SUPERALT + L`
- `SUPERALT + 1..4` for specific layouts
  - `SUPERALT + 1` = `dwindle`
  - `SUPERALT + 2` = `master`
  - `SUPERALT + 3` = `scrolling`
  - `SUPERALT + 4` = `monocle`
  - `SUPER J/K` now maps to current layout mode
  - Added notifications for layouts
- Added NixOS icon to notifications

#### Hyprland-btw v0.3.8

- Disabled `noctalia-shell` systemd service
- It would load an older version of `noctalia-shell`
- It's not started from Hyprland `exec-once`
- As aa result the bindings had to be changed

#### Hyprland-btw v0.3.7

- Updated flake, Hyprland v0.53
  - Updated ly to start hyprland with `start-hyprland`
  - Hyprland v0.53+ now has safe-mode on crashes

#### Hyprland-btw v0.3.6

- Added `st` terminal from `gh0st` repo
  - [gh0stzk](https://github.com/gh0stzk/st-terminal)
  - Well featured with image support
  - Fast, low mem usuage

#### Hyprland-btw v0.3.5

- Added `virtualization.nix`
  - Managed docker,podman, libvirt and virtmgr
- Added pipewire `low-latency` configuration
- Noctalia imported twice. (Thanks Prince)
- Moved default login mgr to `tuigreet`
  - `ly` won't mask `nixbldxxx` users
  - Makes the initial login confusing as username not there
  - You have to scroll through users, and change to `hyprland`
  - Hopefully that will get fixed
  - Code is still in place, just disabled
- Added `NeoVIM` to system packages
  - was only in home mgr so root did not have it

#### Hyprland-btw v0.3.4

- Removed Java from `bugsvim.nix`
- Updated `nixvim.nix` to current configuration
  - nearly identical to `bugsvim`
- Added user systemd service for `noctalia-shell`
- Updated Hyprland bindings to accommodate the change

#### Hyprland-btw v0.3.3

- `bugsvim` to current version with `blink-cmp`
- Icons changed from nixpkgs `candy-icons` to local `al-beautyline`
- Disabled `nh` garbage collect
  - Enabled `nic.gc` in `configuration.nix`
  - `nh` didn't seem to be purging old generations
- Set home manager to backup conflicting files during rebuilds
- Updated version to v0.3.3

#### Hyprland-btw v0.3.2

- Removed: duplicate rofi-legacy.menu.nix file
  - Thanks @Ducky for finding this
- Added: `upower.enable=true;
  - Resolves issue with noctalia-shell and laptop batteries
  - Thanks @Prince for fixing this

#### Hyprland-btw v0.3.1

- Added `alejandra` as formatter in `flake.nix`
  - Ran `nix fmt ./`
- Removed permit insecure package for electron.
  - No longer needed
- Removed duplicate home mgr config in flake.nix

#### Hyprland-btw v0.3.0

- `nixvim` now uses `alejandra` for NIX formatting
- Updated Noctalia to current build
- Updated Flake

#### Hyprland-btw v0.2.9

- `nixvim` now uses `alejandra` for NIX formatting
- Updated Noctalia to current build

- Ported `nixvim` updates from ddubsOS
  - Added image preview via chafa
  - `leader fm` to search
  - Currently not supporting `webp` formats
    - nixpkg wasn't compiled with libwebp
  - Eventually will switch to `viu`
    - Better quality
    - More image format support
    - Problem is media plugin hardwired for `chafa`
- Updated flake -`noctalia-shell` updates:
  - start up from `qs-c noctalia-shell` to `noctalia-shell`
  - Results in starting most current version installed
  - Changed keybindings to match

#### Hyprland-btw v0.2.8

- NEW: Added `quickshell-overview` integration
  - Workspace overview with live window previews
  - Toggled via `SUPER + Tab` keybind
  - Drag-and-drop workspace navigation
  - Uses IPC for seamless Hyprland integration
  - QML code managed via Home Manager activation script

#### Hyprland-btw v0.2.7

- Updated flake
- Moved termainls NIX files to own subdir `config/terminals`
- Moved Editors/IDE NIX files to own subdir `config/editors`
- Added `nvf.nix` Alternate NeoVIM configurator.
  - It's commented out in `home.nix`
- Added:
  - `dino` and `gajim` Jappber/XMPP clients
  - `wl-copy`, `wl-paste`
  - Added `code-runner` plugin to `vscode.nix`

#### Hyprland-btw v0.2.6

- Added `keybinds` rofi search menu

#### Hyprland-btw v0.2.5

- Created desktop file for `kitty-bg`
- Made `kitty-bg` alternmate terminal `SUPERSHIFT+ENTER`

#### Hyprland-btw v0.2.4

- Code cleanup
  - Removed old unused code
  - Moved scripts in home.nix to own dir (config/scripts)
- Added TokyoNight theme (commented out currently)
- Change vscode.nix theme to Nero Hyrland

#### Hyprland-btw v0.2.3

- Code cleanup
  - Moved scripts to own directory `config/scripts`
  - Removed old unused code
- Added TokyoNight theme as option. (commented out )

#### Hyprland-btw v0.2.2

- Added:
  - Kitty
  - Kitty-bg (random background in terminal)
  - Wezterm
  - Alacritty
- Set vscode to Nero Hyprland theme
- Set GTK to Dracula theme
- Set icons to candy-icons
- Re-enabled `symbola` font
- Added legacy rofi menu
- Added rofi menu to edit system files

#### Hyprland-btw v0.2.1

- Added animations directory
- Broke up Hyprland into sourced files
  - `appearnace.conf`
  - `binds.conf`
  - `env.conf`
  - `input.conf`
  - `startup.conf`
  - `WindowRules.conf`

#### Hyprland-btw v0.2.0

- Fixed noctalia not starting on first login after install
- Switched Noctalia to Home Manger config
- Added noctalia systemd service
- DISABLED symbola font in fonts.nix
  - It doesn't download (again)
  - This occurs periodicaly until a new source can be found

#### Hyprland-btw v0.1.3

- Fixed preserving existing users
- Fixed new users get home creation

#### Hyprland-btw v0.1.2

- Fixed username hardcoded to dwilliams
- Fixed hostname not getting updated
- Added check for valid username and prompt to add to enter again
- Addded root password check, prompt to optionally set if not

#### Hyprland-btw v0.1.1

- Merged dev branch to main
- Renamed the last of the tony-nixos to Hyprland-btw
- Fixed install.sh username conflicts causing install failure
- Added sleep to noctalia-shell on first login it doesn't start
- Fixed username not getting set correctly
- Added wallpapers
- Set astralbed.png as hyprpaper default
- Set dock to exclusive by default (no window overlap)
- Enabled wallpaper theming in noctalia-shell as default

## Renamed to `Hyprland-btw`

#### Hyprland-btw-v0.1.0

- Merged dev branch to main
- Renamed project hyprland-btw
- Updated all references
- Add modular GPU drivers (AMD, Intel, NVIDIA) under modules/drivers.
- Add vm.guest-services module to manage QEMU/Spice guest services behind vm.guest-services.enable.
- Wire the drivers stack into flake.nix and move QEMU/Spice services out of configuration.nix.
- Added install.sh as a simple single-host installer
  - Sets:
  - GPU type
  - Hostname
  - Username
  - Timezone
  - Hyprland keymap
  - Console keymap
  - checks for /etc/nixos/hardware-configuration.nix
  - Prompts to copy or regenerate
  - Installs ly login manager
  - Does sudo nixos-rebuild boot --flake
  - Safer than switch

> Note: I.e if you have a LDM it will restart that switching to ly
> Resulting in black screen and you have to re-run the rebuild

- Refreshed `README.md`` with scripted/manual install instructions and drivers documentation.
- Documented a VM-centric GPU profile and how to toggle drivers and VM guest services in configuration.nix.

### Tony-NixOS-v0.0.5

#### Release v0.0.5

- Added modules
- packages.nix
- fonts.nix
- yazi.nix
- Updated README.md
- Summaries for major packages
- Annotated Directory Layout

### Tony-NixOS-v0.0.4

#### Release v0.0.4

- Added flatpak service and added flathub by default
- Added seatd service
- Added gnome keyring
- Added configured vscode

### Tony-NixOS-v0.0.3

#### Release v0.0.3

- Made zsh default shell
  - Added Plugins
  - syntax highlighting
  - autosuggestion
  - git
  - direnv
  - history
  - sudo
  - colored-man-pages
  - command-not-found
  - Added @JustAGuylinux ZSH config
  - Fixed nixos maint aliases for zsh
- Added zoxide shell integration
  - zsh
  - bash
  - fish
- Added EZA shell integration
  - zsh
  - bash
  - fish
- Updated configuration.nix and hardware-configuration.nix NIX formattiung

### Tony-NixOS-v0.0.1

#### Initial Release v0.0.1

- Simple Hyprland Config
- Flake.nix, configuration.nix, hardware.nix
- Noctalia Shell by default
- Simple Waybar alternative
- Ly login manager
- Low memory overhead around 600MB
