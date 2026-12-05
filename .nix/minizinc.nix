{
  perSystem =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options.solvers = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
      };

      config = {
        packages = {
          default = config.packages.minizinc;
          minizinc =
            pkgs.runCommand "minizinc-wrapped"
              {
                nativeBuildInputs = [ pkgs.makeWrapper ];
                meta.mainProgram = "minizinc";
              }
              ''
                makeWrapper ${pkgs.minizinc}/bin/minizinc $out/bin/minizinc \
                  --prefix MZN_SOLVER_PATH : ${lib.makeSearchPath "share/minizinc/solvers" config.solvers} \
                  --add-flags " \
                    --scip-dll ${pkgs.scipopt-scip}/lib/libscip.so \
                    --highs-dll ${pkgs.highs}/lib/libhighs.so \
                  "
              '';
        };

        devShells.default = pkgs.mkShellNoCC { packages = [ config.packages.minizinc ]; };
      };
    };
}
