{
  description = "Nix flake for Mister Download Manager";

  nixConfig = {
    extra-substituters = [ "https://misterdm-nix.cachix.org" ];
    extra-trusted-public-keys = [
      "misterdm-nix.cachix.org-1:Zo3/6B+Q7El7I98iLMFC0g9iuEranzR9OznuH/9RwB4="
    ];
  };

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      overlays.default = final: _prev: {
        misterdownloadmanager = final.callPackage ./package.nix { };
      };

      packages = forAllSystems (pkgs: rec {
        misterdownloadmanager = pkgs.callPackage ./package.nix { };
        default = misterdownloadmanager;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = "${
            self.packages.${pkgs.stdenv.hostPlatform.system}.misterdownloadmanager
          }/bin/misterdownloadmanager";
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
