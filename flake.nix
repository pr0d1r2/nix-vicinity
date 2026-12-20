{
  description = "Nix package for vicinity — lightweight vector store with flexible backends";

  nixConfig = {
    extra-substituters = [ "https://pr0d1r2.cachix.org" ];
    extra-trusted-public-keys = [ "pr0d1r2.cachix.org-1:NfWjbhgAj41byXhCKiaE+av3Vnphm1fTezHXEGsiQIM=" ];
  };

  inputs = {
    nixpkgs-lock.url = "github:pr0d1r2/nixpkgs-lock";
    nixpkgs.follows = "nixpkgs-lock/nixpkgs";
    vicinity-src = {
      url = "github:MinishLab/vicinity/v0.4.4";
      flake = false;
    };
    nix-lefthook = {
      url = "github:pr0d1r2/nix-lefthook";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        nixpkgs-lock.follows = "nixpkgs-lock";
        set-and-setting.inputs.nixpkgs-lock.follows = "nixpkgs-lock";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      vicinity-src,
      nix-lefthook,
      ...
    }:
    let
      supportedSystems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems =
        f: nixpkgs.lib.genAttrs supportedSystems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = import ./vicinity.nix {
          inherit pkgs;
          src = vicinity-src;
        };
      });

      devShells = forAllSystems (pkgs: {
        ci = pkgs.mkShell {
          inputsFrom = [ nix-lefthook.devShells.${pkgs.stdenv.hostPlatform.system}.ci ];
          packages = [
            (import ./vicinity.nix {
              inherit pkgs;
              src = vicinity-src;
            })
          ];
        };

        default = pkgs.mkShell {
          inputsFrom = [ nix-lefthook.devShells.${pkgs.stdenv.hostPlatform.system}.ci ];
          packages = [
            (import ./vicinity.nix {
              inherit pkgs;
              src = vicinity-src;
            })
          ];
          shellHook = builtins.readFile ./dev.sh;
        };
      });
    };
}
