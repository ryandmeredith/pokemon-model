{
  perSystem = { pkgs, config, ... }: {
    packages.chuffed = pkgs.chuffed.overrideAttrs {
      patches = [ ./chuffed.patch ];
      meta.mainProgram = "fzn-chuffed";
    };

    solvers = [ config.packages.chuffed ];
  };
}
