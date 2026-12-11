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

def format-typing [t1: string, t2: string]: nothing -> string {
  if $t1 == $t2 { $t1 } else { $"($t1)/($t2)" }
}

def parse-sol [sol_path: path] {
  let lines = (open --raw $sol_path | lines | each { str trim } | where { $in != "" })
  let status = (
    $lines
    | where { str starts-with "solution status:" }
    | first
    | str replace "solution status:" ""
    | str trim
  )

  let has_solution = (
    ($lines | any { str starts-with "objective value:" })
    and not ($lines | any { $in == "no solution available" })
  )

  let vars = (
    if $has_solution {
      $lines
      | where {
          (
            not ($in | str starts-with "solution status:")
            and not ($in | str starts-with "objective value:")
            and ($in != "no solution available")
          )
        }
      | each { |line|
          let parts = ($line | split row -r '\s+')
          { name: ($parts | get 0), value: ($parts | get 1 | into float) }
        }
    } else {
      []
    }
  )

  { status: $status, has_solution: $has_solution, vars: $vars }
}

export def main [
  enemy_file: path                # Path to enemy Pokemon data file
  --max-team-size (-n): int = 6   # Maximum number of Pokemon on our team (1..6)
  --no-backups                    # Disable backup counters and minimize team size instead
  --min-advantage: int = -48      # Optional hard minimum advantage floor per enemy (-48..48)
  --time-limit (-t): int = 30     # SCIP solver time limit in seconds
] {
  let model_zpl = ($env.FILE_PWD | path join "enemy-model.zpl")
  let enemy_path = ($enemy_file | path expand)
  let use_backups = (if $no_backups { 0 } else { 1 })
  let has_backups = ($use_backups == 1 and $max_team_size >= 2)

  let tmp_prefix = (mktemp --dry)
  let sol_file = $"($tmp_prefix).sol"

  let zimpl_res = (
    zimpl
      -l 100
      -o $tmp_prefix
      $"-Denemy_file=($enemy_path)"
      $"-Dmax_team_size=($max_team_size)"
      $"-Duse_backups=($use_backups)"
      $"-Dmin_advantage_floor=($min_advantage)"
      $model_zpl
    | complete
  )
  if $zimpl_res.exit_code != 0 {
    rm -f $"($tmp_prefix).lp" $"($tmp_prefix).tbl" $sol_file
    error make { msg: $"zimpl failed:\n($zimpl_res.stderr)\n($zimpl_res.stdout)" }
  }

  let start_time = (date now)
  let scip_res = (
    scip
      -q
      -c $"set limits time ($time_limit)"
      -c $"read ($tmp_prefix).lp"
      -c "optimize"
      -c $"write solution ($sol_file)"
      -c "quit"
    | complete
  )
  let elapsed = ((date now) - $start_time)

  let sol_exists = ($sol_file | path exists)
  if not $sol_exists {
    rm -f $"($tmp_prefix).lp" $"($tmp_prefix).tbl" $sol_file
    error make { msg: $"SCIP did not produce a solution [exit ($scip_res.exit_code), elapsed ($elapsed)]:\n($scip_res.stdout)\n($scip_res.stderr)" }
  }

  let parsed = (parse-sol $sol_file)
  rm -f $"($tmp_prefix).lp" $"($tmp_prefix).tbl" $sol_file

  if not $parsed.has_solution {
    return {
      status: $parsed.status
      elapsed: $elapsed
      team_size: 0
      min_advantage: null
      min_advantage_mult: null
      total_primary_advantage: null
      total_primary_mult: null
      team: []
      matchups: []
    }
  }

  let vars = $parsed.vars

  let team = (
    $vars
    | where { ($in.name | str starts-with "in_team$") and (($in.value | math round) == 1) }
    | each { |v|
        let p = ($v.name | split row "$")
        format-typing ($p | get 1) ($p | get 2)
      }
    | sort
  )

  let primary_adv_map = (
    $vars
    | where { $in.name | str starts-with "primary_adv$" }
    | reduce -f {} { |v, acc|
        let enemy = ($v.name | split row "$" | get 1)
        $acc | upsert $enemy ($v.value | math round)
      }
  )

  let backup_adv_map = (
    $vars
    | where { $in.name | str starts-with "backup_adv$" }
    | reduce -f {} { |v, acc|
        let enemy = ($v.name | split row "$" | get 1)
        $acc | upsert $enemy ($v.value | math round)
      }
  )

  let backup_map = (
    $vars
    | where { ($in.name | str starts-with "backup$") and (($in.value | math round) == 1) }
    | reduce -f {} { |v, acc|
        let p = ($v.name | split row "$")
        $acc | upsert ($p | get 1) (format-typing ($p | get 2) ($p | get 3))
      }
  )

  let matchups = (
    $vars
    | where { ($in.name | str starts-with "face$") and (($in.value | math round) == 1) }
    | each { |v|
        let p = ($v.name | split row "$")
        let enemy = ($p | get 1)
        let primary = (format-typing ($p | get 2) ($p | get 3))
        let p_adv = ($primary_adv_map | get -o $enemy | default 0)
        if $has_backups {
          let b_type = ($backup_map | get -o $enemy | default "-")
          let b_adv = ($backup_adv_map | get -o $enemy | default 0)
          {
            enemy: $enemy
            primary: $primary
            primary_adv: $p_adv
            primary_mult: (($p_adv / 8) | math round -p 3)
            backup: $b_type
            backup_adv: $b_adv
            backup_mult: (($b_adv / 8) | math round -p 3)
          }
        } else {
          {
            enemy: $enemy
            primary: $primary
            primary_adv: $p_adv
            primary_mult: (($p_adv / 8) | math round -p 3)
          }
        }
      }
  )

  let min_adv_row = ($vars | where { $in.name == "min_adv" })
  let min_adv = (if ($min_adv_row | is-empty) { 0 } else { $min_adv_row | first | get value | math round })
  let total_primary_adv = ($matchups | get primary_adv | math sum)

  {
    status: $parsed.status
    elapsed: $elapsed
    team_size: ($team | length)
    min_advantage: $min_adv
    min_advantage_mult: (($min_adv / 8) | math round -p 3)
    total_primary_advantage: $total_primary_adv
    total_primary_mult: (($total_primary_adv / 8) | math round -p 3)
    team: $team
    matchups: $matchups
  }
}
