{
  nixConfig = {
    extra-substituters = [ "https://vicinae.cachix.org" ];
    extra-trusted-public-keys = [
      "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:LnL7/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae = {
      url = "github:vicinaehq/vicinae";
    };
    protected = {
      url = "path:../protected";
      flake = false;
    };
  };

  outputs =
    {
      nix-darwin,
      home-manager,
      nixpkgs,
      nixpkgs-unstable,
      nixvim,
      nix-index-database,
      sops-nix,
      protected,
      vicinae,
      ...
    }:
    let
      merge = nixpkgs.lib.recursiveUpdate;
      nix-version = "26.11"; # can't use this variable with `rec` keyword inside inputs object, for other args, unfortunately
      darwin-module-factory = import ./darwin-module-factory.nix;
      home-manager-module-factory = (import ./darwin-home-manager-module-factory.nix) {
        inherit sops-nix;
        nixvim = nixvim.homeModules.nixvim;
        nix-index = nix-index-database.homeModules.default;
        vicinae = vicinae.homeManagerModules.default;
      };
      home-config-factory = import ./darwin-home-config-factory.nix;
      with-linux-builder = import ./linux-builder.nix;
      with-git-sops-factory = (import ../common/home/programs/with-git-sops.nix) merge;
      with-git-plain-factory = (import ../common/home/programs/with-git-plain.nix) merge;
      with-state-ver = (import ../common/home/with-state-version.nix) merge nix-version;

      home-config = with-state-ver home-config-factory;
      create-home-config-with-git-sops =
        secret-file-name: (with-git-sops-factory "${protected.outPath}/${secret-file-name}") home-config;
      create-home-config-with-git-plain = with-git-plain-factory home-config;

      config-factory =
        {
          home-manager-module,
          darwin-module,
          system,
        }:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          pkgs-unstable = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        in
        nix-darwin.lib.darwinSystem {
          inherit system;
          modules = [
            { nixpkgs.pkgs = pkgs; }
            darwin-module
            home-manager.darwinModules.home-manager
            home-manager-module
          ];
          specialArgs = { inherit pkgs-unstable vicinae; };
        };
    in
    {
      darwinConfigurations = {
        spaceship =
          let
            user = "kamil";
          in
          config-factory rec {
            system = "aarch64-darwin";
            darwin-module = darwin-module-factory {
              hostname = "spaceship";
              primaryUser = user;
              profile-packages-factory =
                {
                  pkgs,
                  pkgs-unstable,
                  ...
                }:
                [
                  pkgs.gh
                  pkgs.atproto-goat
                  pkgs-unstable.docker-sbx
                ];
            };
            home-manager-module = home-manager-module-factory {
              user-name = user;
              home-config = create-home-config-with-git-sops "kpf.yaml";
              extra-imports = [ ./vicinae-home.nix ];
            };
          };
        chariot =
          let
            user = "kamil";
          in
          config-factory rec {
            system = "x86_64-darwin";
            darwin-module = darwin-module-factory {
              hostname = "chariot";
              primaryUser = user;
            };
            home-manager-module = home-manager-module-factory {
              user-name = user;
              home-config = home-config;
            };
          };
        linux-builder =
          let
            user = "kamil";
          in
          config-factory rec {
            system = "aarch64-darwin";
            darwin-module = with-linux-builder (darwin-module-factory {
              hostname = "linux-builder";
              primaryUser = user;
            });
            home-manager-module = home-manager-module-factory {
              user-name = user;
              home-config = create-home-config-with-git-sops "kpf.yaml";
            };
          };
        c7s =
          let
            user = "kamilfrankiewicz";
          in
          config-factory rec {
            system = "aarch64-darwin";
            darwin-module = darwin-module-factory {
              hostname = "c7s";
              primaryUser = user;
              profile-packages-factory = { pkgs, pkgs-unstable, ... }: [
                pkgs.gh
                pkgs-unstable.docker-sbx
              ];
            };
            home-manager-module = home-manager-module-factory {
              user-name = user;
              home-config = create-home-config-with-git-sops "c7s.yaml";
            };
          };
        p7t-vm =
          let
            user = "kamil.frankiewicz";
          in
          config-factory rec {
            system = "aarch64-darwin";
            darwin-module = darwin-module-factory {
              hostname = "p7t-vm";
              primaryUser = user;
            };
            home-manager-module = home-manager-module-factory {
              user-name = user;
              home-config = home-config;
            };
          };
        example =
          let
            user = "kamil";
          in
          config-factory rec {
            system = "aarch64-darwin";
            darwin-module = darwin-module-factory {
              hostname = "spaceship";
              primaryUser = user;
            };
            home-manager-module = home-manager-module-factory {
              user-name = user;
              home-config = create-home-config-with-git-plain {
                settings = {
                  user = {
                    name = "John Doe";
                    email = "John [at] Doe [dot] xyz";
                  };
                };
              };
            };
          };
      };
    };
}
