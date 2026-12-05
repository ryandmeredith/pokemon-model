{ inputs, ... }:
{
  flake-file = {
    inputs.nixpkgs.url = "nixpkgs";
    outputs = "inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./.nix)";
  };

  systems = [ "x86_64-linux" ];

  imports = [ inputs.flake-file.flakeModules.dendritic ];

  perSystem = { system, ... }: {
    _module.args.pkgs = import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  };
}
