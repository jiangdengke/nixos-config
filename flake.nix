{
  description = "jdk 的 NixOS 配置（Niri + Home Manager）";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    catppuccin.url = "github:catppuccin/nix";
    catppuccin.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      catppuccin,
      nixos-hardware,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      mkHost =
        modules:
        nixpkgs.lib.nixosSystem {
          # 平台由各主机的 hardware-configuration.nix 决定。
          modules = [
            home-manager.nixosModules.home-manager
            { home-manager.sharedModules = [ catppuccin.homeModules.catppuccin ]; }
          ]
          ++ modules;
        };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;

      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          just
          nixfmt
          nil
          statix
          deadnix
        ];
      };

      nixosConfigurations = {
        nixos = mkHost [ ./hosts/nixos ];
        t480 = mkHost [
          nixos-hardware.nixosModules.lenovo-thinkpad-t480
          ./hosts/t480
        ];
      };
    };
}
