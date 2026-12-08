{
  description = "ENGAGE Demo Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs =
    inputs:
    let
      forAllSystems = f: builtins.mapAttrs (system: pkgs: f pkgs) inputs.nixpkgs.legacyPackages;

      engageFor =
        pkgs:
        pkgs.buildNpmPackage {
          pname = "engage";
          version = "1.0.0";
          src = ./app;
          nodejs = pkgs.nodejs_22;
          npmDepsHash = "sha256-ncQ/tNzpv2s/KtcuptaWdEOixth0hxkgsirK8xQB4cs=";
          dontNpmBuild = true;
          meta.mainProgram = "engage";
        };
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # same node (and bundled npm), same everywhere
            nodejs_22
            jq
            cowsay
	    slidev-cli
          ];
          shellHook = ''
            echo ""
            echo "  Welcome to the ENGAGE dev shell."
            echo "  node $(node --version)  npm $(npm --version)"
            echo "  slides: slidev slides/slides.md"
            echo ""
          '';
        };
      });

      packages = forAllSystems (pkgs: {
        default = engageFor pkgs;
        engage = engageFor pkgs;
      });

      nixosModules.engage = import ./nixos/module.nix {
        engagePackage = inputs.self.packages.x86_64-linux.engage;
      };

      nixosConfigurations.demo = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.self.nixosModules.engage
          ./nixos/demo.nix
        ];
      };

      nixosConfigurations.iso = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          inputs.self.nixosModules.engage
          ./nixos/iso.nix
        ];
      };
    };
}
