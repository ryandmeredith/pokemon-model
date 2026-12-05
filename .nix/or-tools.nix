{
  perSystem = { pkgs, config, ... }: {
    packages.or-tools = pkgs.or-tools;

    solvers = [ config.packages.or-tools ];
  };
}
