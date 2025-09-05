{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    crane.url = "github:ipetkov/crane";
  };

  outputs =
    {
      self,
      nixpkgs,
      systems,
      fenix,
      crane,
      ...
    }@inputs:
    let
      forEachSystem = nixpkgs.lib.genAttrs (import systems);
    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          toolchain = fenix.packages.${system}.stable.toolchain;

          craneLib = (crane.mkLib pkgs).overrideToolchain toolchain;
        in
        rec {
          default = craneLib.buildPackage {
            src = ./.;
          };

          rustToolchain = toolchain;
          inherit craneLib;
        }
      );

      devShells = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = self.packages.${system}.craneLib.devShell {
            buildInputs = with pkgs; [
              pkg-config
              alsa-lib
            ];
          };
        }
      );
    };
}
