{
  perSystem =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      packages.gecode =
        lib.findSingle (pkgs: pkgs.pname == "gecode") (throw "Can't find gecode dependency of minizinc")
          (throw "Found multiple gecode dependencies of minizinc")
          pkgs.minizinc.buildInputs;

      apps.gecode = {
        type = "app";
        program = "${config.packages.gecode}/bin/fzn-gecode";
      };
    };
}
