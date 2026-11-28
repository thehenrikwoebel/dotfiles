{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    zscroll-src = {
      url = "github:noctuid/zscroll";
      flake = false;
    };
    nmrs = {
      url = "github:networkmanager-rs/nmrs-gui";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nur.url = "github:nix-community/NUR";
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:AlvaroParker/helium-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zscroll-src, nmrs, zen-browser, home-manager, nur, claude-code, helium, ... }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ nur.overlays.default ];
      };
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit zscroll-src nmrs zen-browser; };
        modules = [
          ./configuration.nix
          {
            nixpkgs.config.allowUnfree = true;
            environment.systemPackages = [
              nmrs.packages.${system}.default
              claude-code.packages.${system}.default
              helium.packages.${system}.default
            ];
          }
        ];
      };

      homeConfigurations.henrik = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          zen-browser.homeModules.twilight
          ./home.nix
        ];
      };
    };
}
