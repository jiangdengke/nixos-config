{
  description = "jdk 的 NixOS 配置（Niri + Home Manager）";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    catppuccin.url = "github:catppuccin/nix";
    catppuccin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      catppuccin,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      formatter.${system} = pkgs.nixfmt;

      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nixfmt
          nil
          statix
          deadnix
        ];
      };

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        # 平台由主机的 hardware-configuration.nix 决定。
        modules = [
          home-manager.nixosModules.home-manager
          { home-manager.sharedModules = [ catppuccin.homeModules.catppuccin ]; }
          ./hosts/nixos
        ];
      };
    };
}
