#!/usr/bin/env nix
#!nix shell nixpkgs#nushell --command nu

use std/util "path add"

export-env {
  path add (
    nix build
    --no-link
    --print-out-paths
    nixpkgs#scipopt-scip
    nixpkgs#scipopt-zimpl
    | lines
    | each { path join bin }
  )
}

export def main [thresh: int] {
  let model = mktemp --dry
  let teams = mktemp --suffix .csv --dry
  zimpl -l 100 -o $model -Dmin_total_advantage=($thresh) model.zpl
  (scip
    -c "set emphasis counter"
    -c "set constraints countsols collect TRUE"
    -c $"read ($model).lp"
    -c "count"
    -c $"write allsolutions ($teams)"
    -c "quit"
  )
  open $teams
  | select ...($in | columns | where $it =~ in_team)
  | each {
    transpose types in_team
    | where in_team =~ "1"
    | get types
    | parse " in_team${type1}${type2}"
  }
}
