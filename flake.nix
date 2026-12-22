{
  description = "Hyprland on Nixos";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    #nixpkgs.url = "github:nixos/nixpkgs/release-25.11";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    #nixvim.url = {
    #  "github:nix-community/nixvim";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};

    synfetch = {
      url = "github:SXSLVT/synfetch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    alejandra = {
      url = "github:kamadorueda/alejandra";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ghee = {
      url = "git+https://justaguy.dev/drew/ghee";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    butterpdf = {
      url = "git+https://justaguy.dev/drew/butterpdf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    butterview = {
      url = "git+https://justaguy.dev/drew/butterview";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    nixpkgs-stable,
    home-manager,
    alejandra,
    ...
  }: let
    system = "x86_64-linux";

    # Single source of truth for the primary username. install.sh rewrites
    # ./user.nix with the username chosen at install time.
    userCfg = import ./user.nix;

    # Generic host generator
    mkHost = {
      hostName,
      hostPath ? ./hosts/${hostName},
      userName ? userCfg.userName,
    }:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {inherit inputs hostName userName;};
        modules = [
          {
            nixpkgs.config.allowUnfree = true;
          }
          ./modules/overlays.nix
          ./configuration.nix
          ./config/nh.nix
          ./modules/drivers/default.nix
          hostPath
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.${userName} = import ./home.nix;
              backupFileExtension = "backup";
              extraSpecialArgs = {inherit inputs hostName userName;};
            };
          }
        ];
      };

    # Auto-discover all host subdirectories in ./hosts
    hostsDir = ./hosts;
    hostsAttr = builtins.readDir hostsDir;
    discoveredHosts = builtins.attrNames (
      nixpkgs.lib.filterAttrs (_name: type: type == "directory") hostsAttr
    );

    autoHosts = nixpkgs.lib.genAttrs discoveredHosts (hn: mkHost {hostName = hn;});
  in {
    nixosConfigurations =
      autoHosts
      // nixpkgs.lib.optionalAttrs (!builtins.hasAttr "hyprland-btw" autoHosts) {
        # Legacy hostname alias for machines still called `hyprland-btw`
        # (the VM is now named `hyprland-btw-vm`). Guarded so it can never
        # shadow a real, auto-discovered hosts/hyprland-btw.
        "hyprland-btw" =
          if builtins.hasAttr "hyprland-btw-vm" autoHosts
          then autoHosts."hyprland-btw-vm"
          else if builtins.hasAttr "default" autoHosts
          then autoHosts."default"
          else
            mkHost {
              hostName = "hyprland-btw";
              hostPath = ./hosts/default;
            };
      };

    # Checks run by `nix flake check`. The Mango rehearsal exercises the TOML
    # configs and the deployment/reload logic from config/mangowc.nix without
    # needing a rebuild; it skips the `mango -p` parse when mango is absent.
    checks.x86_64-linux = let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in {
      mango-toml-rehearsal =
        pkgs.runCommand "mango-toml-rehearsal" {
          nativeBuildInputs = with pkgs; [
            bash
            coreutils
            diffutils
            findutils
            gawk
            gnugrep
            gnused
            python3
          ];
        } ''
          cp -r ${./.} source
          cd source
          bash tests/mango-toml-rehearsal.sh
          touch $out
        '';
    };

    # Code formatter
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;
  };
}
