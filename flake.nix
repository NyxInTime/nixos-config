{
  description = "Flake incorporating all systems";

  nixConfig = {
    extra-substituters = [
      "https://hyprland.cachix.org"
      "https://umbriel.cachix.org"
      "https://noctalia.cachix.org"
      "https://nyxintimenixvim.cachix.org"
      "https://ezkea.cachix.org"
    ];
    extra-trusted-substituters = [
      "https://hyprland.cachix.org"
      "https://umbriel.cachix.org"
      "https://noctalia.cachix.org"
      "https://nyxintimenixvim.cachix.org"
      "https://ezkea.cachix.org"
    ];
    extra-trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "nyxintimenixvim.cachix.org-1:mQD2kN5KuO9yCNxDaoGCKtpm8MJiZGzdnRHwYSYNW3Q="
      "ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="
    ];
    # Required so non-root users are allowed to use the above substituter/keys.
    # Use @wheel for all sudo users, or list your username explicitly.
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  inputs = {
    aagl.url = "github:ezKEa/aagl-gtk-on-nix";
    aagl.inputs.nixpkgs.follows = "nixpkgs";
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix.url = "github:Mic92/sops-nix";

    nixvim-config.url = "github:NyxInTime/nixvim-config";

    umbriel.url = "git+https://github.com/noctalia-dev/umbriel";
    xdg-desktop-portal-umbriel.url = "github:noctalia-dev/xdg-desktop-portal-umbriel";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      #inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but disables cache
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hytale-launcher.url = "github:JPyke3/hytale-launcher-nix";
    hyprland = {
      url = "github:hyprwm/Hyprland";
    };
    reaper.url = "github:9Prestidigitator/reaper-flake";
    #nuclear.url = "github:NyxInTime/nuclear-flake";
    sizeof.url = "github:NyxInTime/sizeof";
    maven-init.url = "github:NyxInTime/maven-init";

    amane = {
      url = "github:NyxInTime/amane";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    eight-D.url = "github:NyxInTime/8DMusic_flake";
    luciole.url = "github:noctalia-dev/luciole";

  };
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      aagl,
      noctalia-greeter,
      noctalia,
      reaper,
      #nuclear,
      sizeof,
      maven-init,
      nixvim-config,
      luciole,
      ...
    }@inputs:
    {
      # Configuration for laptop
      nixosConfigurations.nyx = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./nyx/configuration.nix

          #nuclear.nixosModules.default
          sizeof.nixosModules.default
          home-manager.nixosModules.home-manager
          maven-init.nixosModules.default
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;

              extraSpecialArgs = { inherit inputs; };

              users.nyx = import ./nyx/home.nix;

            };
          }
          {
            imports = [ aagl.nixosModules.default ];
            nix.settings = aagl.nixConfig; # Set up Cachix
            programs.anime-game-launcher = {
              enable = true; # Adds launcher and /etc/hosts rules
            };
            programs.anime-games-launcher.enable = true;
            programs.honkers-railway-launcher = {
              enable = true;
            };
            programs.honkers-launcher.enable = true;
            programs.wavey-launcher.enable = true;
            programs.sleepy-launcher.enable = true;
          }
          {
            imports = [ noctalia-greeter.nixosModules.default ];
            services.displayManager.noctalia-greeter = {
              enable = true;

              # Optional configuration
              # Full declarative greeter.toml (overwritten on each activation).
              # See examples/greeter.toml for every key (appearance.palette, output, …).
              settings = {
                keyboard = {
                  layout = "us";
                };
              };
            };

          }
          /*
            qylock.nixosModules.default
            ({ pkgs, ... }: {
              services.displayManager.sddm.enable = true;
              services.displayManager.sddm.wayland.enable = true;

              programs.qylock = {
                enable = true;
                theme = "terraria"; # any directory name under themes/
                # sddm.enable = true;             # installs theme + sets it active (default)
                # quickshell.enable = true;       # adds `qylock-lock` to PATH (default)

                # Optional per-theme tweaks (replaces the interactive prompts):
                themeOptions = {
                  terraria.backgroundMode = "time"; # time | random | static
                  Genshin.backgroundMode = "time";
                  clockwork.orbital = {
                    themeMode = "dark";
                    enableWindup = true;
                  };
                  osu.gameMode = "menu"; # menu | game
                };
              };
            })
          */
        ];
      };
      # first server configuration
      nixosConfigurations.nyxos-server = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./server/configuration.nix
          ./server/cloudflare_tunnel.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;

              extraSpecialArgs = { inherit inputs; };

              users.nyx = import ./server/home.nix;
            };
          }
        ];
      };

      nixosConfigurations.hecate = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hecate/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;

              extraSpecialArgs = { inherit inputs; };

              users.nyx = import ./hecate/home.nix;
            };
          }

        ];
      };
    };
}
