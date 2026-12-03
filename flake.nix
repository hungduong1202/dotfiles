{
  description = "Nix for macOS configuration";

  inputs = {
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-25.11-darwin";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    darwin = {
      url = "github:lnl7/nix-darwin/nix-darwin-25.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # System-wide Catppuccin theming (ghostty, tmux, delta, bat, btop, lazygit, yazi, fzf, starship...)
    catppuccin = {
      url = "github:catppuccin/nix/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    llm-agents.url = "github:numtide/llm-agents.nix";

    # Prebuilt nix-index database: command-not-found + `comma` (run any package without installing)
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs = inputs @ {
    nixpkgs-darwin,
    nixpkgs-unstable,
    darwin,
    home-manager,
    catppuccin,
    nix-index-database,
    ...
  }: let
    # User/host config — edit config.nix to customize
    userConfig = import ./config.nix;
    inherit (userConfig) username useremail system hostname;

    pkgs-unstable = import nixpkgs-unstable {
      inherit system;
      config.allowUnfree = true;
    };

    specialArgs = {
      inherit inputs username useremail hostname pkgs-unstable;
    };
  in {
    darwinConfigurations."${hostname}" = darwin.lib.darwinSystem {
      inherit system specialArgs;
      modules = [
        ./modules/nix-core.nix
        ./modules/system.nix
        ./modules/apps.nix
        ./modules/aerospace.nix
        ./modules/jankyborders.nix
        ./modules/host-users.nix

        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = specialArgs;
          home-manager.users.${username} = {
            imports = [
              ./home
              catppuccin.homeModules.catppuccin
              nix-index-database.homeModules.nix-index
            ];
          };
          home-manager.backupFileExtension = "backup";
        }
      ];
    };

    formatter.${system} = nixpkgs-darwin.legacyPackages.${system}.alejandra;
  };
}
