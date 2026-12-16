{
  description = "Pokémon team type-composition MILP optimizer using JuMP + SCIP.jl";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = import nixpkgs { inherit system; };
            scipSrc = pkgs.fetchgit {
              url = "https://github.com/scipopt/SCIP.jl.git";
              rev = "cfc4a317a683a8cd368bde015791055ddd09b9bd";
              sha256 = "09yyhyv6ifp1ri9gmykjivvwyi67zffdw7a155mnvwry6fwxgbgx";
            };
            juliaEnv = pkgs.julia.withPackages [
              "JuMP"
              "JSON"
              "MathOptInterface"
              "OpenBLAS32_jll"
              "SCIP_PaPILO_jll"
              "SCIP_jll"
            ];
          in
          f { inherit pkgs juliaEnv scipSrc; }
        );
      pkgSrcFor = pkgs:
        pkgs.lib.fileset.toSource {
          root = ./.;
          fileset = pkgs.lib.fileset.unions [
            ./Project.toml
            ./src
            ./data.json
          ];
        };
    in
    {
      packages = forAllSystems ({ pkgs, juliaEnv, scipSrc }: {
        default = pkgs.stdenvNoCC.mkDerivation {
          pname = "pokemon-team";
          version = "0.1.0";
          src = pkgSrcFor pkgs;

          dontBuild = true;

          installPhase = ''
            runHook preInstall

            mkdir -p "$out/share/pokemon-team" "$out/share/depot" "$out/bin"
            cp -r Project.toml src data.json "$out/share/pokemon-team/"

            export HOME="$TMPDIR"
            export JULIA_DEPOT_PATH="$out/share/depot:${juliaEnv.projectAndDepot}/depot:${juliaEnv.julia.bundledDepot}"
            export JULIA_PROJECT="${juliaEnv.projectAndDepot}/project"
            export JULIA_LOAD_PATH="@:$out/share/pokemon-team/src:${scipSrc}/src:@stdlib"
            "${juliaEnv.juliaWrapped}/bin/julia" --startup-file=no -e 'using PokemonTeam'

            cat > "$out/bin/pokemon-team" <<EOF
            #!${pkgs.bash}/bin/bash
            set -euo pipefail
            export JULIA_DEPOT_PATH="\''${JULIA_DEPOT_PATH:-\$HOME/.julia}:$out/share/depot"
            export JULIA_PROJECT="${juliaEnv.projectAndDepot}/project"
            export JULIA_LOAD_PATH="@:$out/share/pokemon-team/src:${scipSrc}/src:@stdlib"
            exec "${juliaEnv}/bin/julia" --startup-file=no \
              -e 'using PokemonTeam; exit(PokemonTeam.cli_main(ARGS))' -- "\$@"
            EOF
            chmod +x "$out/bin/pokemon-team"

            runHook postInstall
          '';
        };
      });

      apps = forAllSystems ({ pkgs, ... }: {
        default = {
          type = "app";
          program = "${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/pokemon-team";
        };
      });

      devShells = forAllSystems ({ pkgs, juliaEnv, scipSrc }: {
        default = pkgs.mkShell {
          packages = [ juliaEnv ];
          shellHook = ''
            export JULIA_PROJECT="${juliaEnv.projectAndDepot}/project"
            export JULIA_LOAD_PATH="@:$PWD/src:${scipSrc}/src:@v#.#:@stdlib"
          '';
        };
      });
    };
}
