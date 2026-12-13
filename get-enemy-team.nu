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

const TYPE_CHART = {
  normal:   { normal: 1.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 1.0, fighting: 1.0, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 1.0, bug: 1.0, rock: 0.5, ghost: 0.0, dragon: 1.0, dark: 1.0, steel: 0.5, fairy: 1.0 }
  fire:     { normal: 1.0, fire: 0.5, water: 0.5, electric: 1.0, grass: 2.0, ice: 2.0, fighting: 1.0, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 1.0, bug: 2.0, rock: 0.5, ghost: 1.0, dragon: 0.5, dark: 1.0, steel: 2.0, fairy: 1.0 }
  water:    { normal: 1.0, fire: 2.0, water: 0.5, electric: 1.0, grass: 0.5, ice: 1.0, fighting: 1.0, poison: 1.0, ground: 2.0, flying: 1.0, psychic: 1.0, bug: 1.0, rock: 2.0, ghost: 1.0, dragon: 0.5, dark: 1.0, steel: 1.0, fairy: 1.0 }
  electric: { normal: 1.0, fire: 1.0, water: 2.0, electric: 0.5, grass: 0.5, ice: 1.0, fighting: 1.0, poison: 1.0, ground: 0.0, flying: 2.0, psychic: 1.0, bug: 1.0, rock: 1.0, ghost: 1.0, dragon: 0.5, dark: 1.0, steel: 1.0, fairy: 1.0 }
  grass:    { normal: 1.0, fire: 0.5, water: 2.0, electric: 1.0, grass: 0.5, ice: 1.0, fighting: 1.0, poison: 0.5, ground: 2.0, flying: 0.5, psychic: 1.0, bug: 0.5, rock: 2.0, ghost: 1.0, dragon: 0.5, dark: 1.0, steel: 0.5, fairy: 1.0 }
  ice:      { normal: 1.0, fire: 0.5, water: 0.5, electric: 1.0, grass: 2.0, ice: 0.5, fighting: 1.0, poison: 1.0, ground: 2.0, flying: 2.0, psychic: 1.0, bug: 1.0, rock: 1.0, ghost: 1.0, dragon: 2.0, dark: 1.0, steel: 0.5, fairy: 1.0 }
  fighting: { normal: 2.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 2.0, fighting: 1.0, poison: 0.5, ground: 1.0, flying: 0.5, psychic: 0.5, bug: 0.5, rock: 2.0, ghost: 0.0, dragon: 1.0, dark: 2.0, steel: 2.0, fairy: 0.5 }
  poison:   { normal: 1.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 2.0, ice: 1.0, fighting: 1.0, poison: 0.5, ground: 0.5, flying: 1.0, psychic: 1.0, bug: 1.0, rock: 0.5, ghost: 0.5, dragon: 1.0, dark: 1.0, steel: 0.0, fairy: 2.0 }
  ground:   { normal: 1.0, fire: 2.0, water: 1.0, electric: 2.0, grass: 0.5, ice: 1.0, fighting: 1.0, poison: 2.0, ground: 1.0, flying: 0.0, psychic: 1.0, bug: 0.5, rock: 2.0, ghost: 1.0, dragon: 1.0, dark: 1.0, steel: 2.0, fairy: 1.0 }
  flying:   { normal: 1.0, fire: 1.0, water: 1.0, electric: 0.5, grass: 2.0, ice: 1.0, fighting: 2.0, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 1.0, bug: 2.0, rock: 0.5, ghost: 1.0, dragon: 1.0, dark: 1.0, steel: 0.5, fairy: 1.0 }
  psychic:  { normal: 1.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 1.0, fighting: 2.0, poison: 2.0, ground: 1.0, flying: 1.0, psychic: 0.5, bug: 1.0, rock: 1.0, ghost: 1.0, dragon: 1.0, dark: 0.0, steel: 0.5, fairy: 1.0 }
  bug:      { normal: 1.0, fire: 0.5, water: 1.0, electric: 1.0, grass: 2.0, ice: 1.0, fighting: 0.5, poison: 0.5, ground: 1.0, flying: 0.5, psychic: 2.0, bug: 1.0, rock: 1.0, ghost: 0.5, dragon: 1.0, dark: 2.0, steel: 0.5, fairy: 0.5 }
  rock:     { normal: 1.0, fire: 2.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 2.0, fighting: 0.5, poison: 1.0, ground: 0.5, flying: 2.0, psychic: 1.0, bug: 2.0, rock: 1.0, ghost: 1.0, dragon: 1.0, dark: 1.0, steel: 0.5, fairy: 1.0 }
  ghost:    { normal: 0.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 1.0, fighting: 1.0, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 2.0, bug: 1.0, rock: 1.0, ghost: 2.0, dragon: 1.0, dark: 0.5, steel: 1.0, fairy: 1.0 }
  dragon:   { normal: 1.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 1.0, fighting: 1.0, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 1.0, bug: 1.0, rock: 1.0, ghost: 1.0, dragon: 2.0, dark: 1.0, steel: 0.5, fairy: 0.0 }
  dark:     { normal: 1.0, fire: 1.0, water: 1.0, electric: 1.0, grass: 1.0, ice: 1.0, fighting: 0.5, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 2.0, bug: 1.0, rock: 1.0, ghost: 2.0, dragon: 1.0, dark: 0.5, steel: 1.0, fairy: 0.5 }
  steel:    { normal: 1.0, fire: 0.5, water: 0.5, electric: 0.5, grass: 1.0, ice: 2.0, fighting: 1.0, poison: 1.0, ground: 1.0, flying: 1.0, psychic: 1.0, bug: 1.0, rock: 2.0, ghost: 1.0, dragon: 1.0, dark: 1.0, steel: 0.5, fairy: 2.0 }
  fairy:    { normal: 1.0, fire: 0.5, water: 1.0, electric: 1.0, grass: 1.0, ice: 1.0, fighting: 2.0, poison: 0.5, ground: 1.0, flying: 1.0, psychic: 1.0, bug: 1.0, rock: 1.0, ghost: 1.0, dragon: 2.0, dark: 2.0, steel: 0.5, fairy: 1.0 }
}

def format-typing [t1: string, t2: string]: nothing -> string {
  if $t1 == $t2 { $t1 } else { $"($t1)/($t2)" }
}

def parse-typing [typing: string]: nothing -> record<t1: string, t2: string> {
  let parts = ($typing | split row "/")
  if ($parts | length) == 1 {
    { t1: ($parts | get 0), t2: ($parts | get 0) }
  } else {
    { t1: ($parts | get 0), t2: ($parts | get 1) }
  }
}

def parse-enemies [enemy_path: path]: nothing -> list<record<name: string, type1: string, type2: string, moves: list<string>>> {
  open --raw $enemy_path
  | lines
  | each { split row "#" | first | str trim }
  | where { $in != "" }
  | each { |line|
      let p = ($line | split row -r '\s+')
      {
        name: ($p | get 0)
        type1: ($p | get 1)
        type2: ($p | get 2)
        moves: ($p | slice 3..6)
      }
    }
}

def type-eff [atk: string, def1: string, def2: string]: nothing -> float {
  let row = ($TYPE_CHART | get $atk)
  if $def2 == "none" or $def1 == $def2 {
    $row | get $def1
  } else {
    ($row | get $def1) * ($row | get $def2)
  }
}

def calc-advantage [typing: string, enemy: record]: nothing -> int {
  let tp = (parse-typing $typing)
  let our_eff = ([
    (type-eff $tp.t1 $enemy.type1 $enemy.type2)
    (type-eff $tp.t2 $enemy.type1 $enemy.type2)
  ] | math max)
  let our_dmg = (12.0 * $our_eff)

  let enemy_dmg = (
    $enemy.moves
    | each { |m|
        if $m == "none" {
          0.0
        } else {
          let mult = (if $m == $enemy.type1 or $m == $enemy.type2 { 12.0 } else { 8.0 })
          $mult * (type-eff $m $tp.t1 $tp.t2)
        }
      }
    | math max
  )

  (($our_dmg - $enemy_dmg) | math round | into int)
}

def build-adv-table [typings: list<string>, enemies: list<record>]: nothing -> record {
  let uniq_typings = ($typings | uniq)
  $enemies
  | reduce -f {} { |enemy, acc|
      let per_typing = (
        $uniq_typings
        | reduce -f {} { |t, m| $m | insert $t (calc-advantage $t $enemy) }
      )
      $acc | insert $enemy.name $per_typing
    }
}

def evaluate-team [
  team: list<string>
  enemies: list<record>
  adv_table: record
  has_backups: bool
]: nothing -> record {
  let matchups = (
    $enemies
    | each { |enemy|
        let enemy_adv = ($adv_table | get $enemy.name)
        let ranked = (
          $team
          | each { |t| { typing: $t, adv: ($enemy_adv | get $t) } }
          | sort-by typing
          | sort-by -r adv
        )
        let p = ($ranked | get 0)
        if $has_backups {
          let b = ($ranked | get 1)
          {
            enemy: $enemy.name
            primary: $p.typing
            primary_adv: $p.adv
            primary_mult: (($p.adv / 8) | math round -p 3)
            backup: $b.typing
            backup_adv: $b.adv
            backup_mult: (($b.adv / 8) | math round -p 3)
          }
        } else {
          {
            enemy: $enemy.name
            primary: $p.typing
            primary_adv: $p.adv
            primary_mult: (($p.adv / 8) | math round -p 3)
          }
        }
      }
  )

  let min_adv = ($matchups | get primary_adv | math min)
  let total_primary_adv = ($matchups | get primary_adv | math sum)

  if $has_backups {
    let total_backup_adv = ($matchups | get backup_adv | math sum)
    {
      team_size: ($team | length)
      min_advantage: $min_adv
      min_advantage_mult: (($min_adv / 8) | math round -p 3)
      total_primary_advantage: $total_primary_adv
      total_primary_mult: (($total_primary_adv / 8) | math round -p 3)
      total_backup_advantage: $total_backup_adv
      total_backup_mult: (($total_backup_adv / 8) | math round -p 3)
      team: $team
      matchups: $matchups
    }
  } else {
    {
      team_size: ($team | length)
      min_advantage: $min_adv
      min_advantage_mult: (($min_adv / 8) | math round -p 3)
      total_primary_advantage: $total_primary_adv
      total_primary_mult: (($total_primary_adv / 8) | math round -p 3)
      team: $team
      matchups: $matchups
    }
  }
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

def parse-all-solutions [all_sol_path: path]: nothing -> list<list<string>> {
  if not ($all_sol_path | path exists) {
    return []
  }
  let raw_lines = (open --raw $all_sol_path | lines | each { str trim } | where { $in != "" })
  if ($raw_lines | length) <= 1 {
    return []
  }

  let headers = ($raw_lines | first | split row "," | each { str trim })
  let team_cols = (
    $headers
    | enumerate
    | where { $in.item | str starts-with "in_team$" }
    | each { |col|
        let p = ($col.item | split row "$")
        { idx: $col.index, typing: (format-typing ($p | get 1) ($p | get 2)) }
      }
  )

  $raw_lines
  | skip 1
  | each { |line|
      let vals = ($line | split row ",")
      $team_cols
      | where { |col|
          let v = ($vals | get $col.idx | str trim)
          $v != "0" and (($v | into float | math round) == 1)
        }
      | get typing
      | sort
    }
  | uniq
  | sort
}

def run-zimpl [model_zpl: path, tmp_prefix: string, defines: list<string>] {
  let zimpl_res = (
    zimpl
      -l 100
      -o $tmp_prefix
      ...$defines
      $model_zpl
    | complete
  )
  if $zimpl_res.exit_code != 0 {
    rm -f $"($tmp_prefix).lp" $"($tmp_prefix).tbl"
    error make { msg: $"zimpl failed:\n($zimpl_res.stderr)\n($zimpl_res.stdout)" }
  }
}

export def main [
  enemy_file: path                 # Path to enemy Pokemon data file
  --max-team-size (-n): int = 6    # Maximum number of Pokemon on our team (1..6)
  --no-backups                     # Disable backup counters and minimize team size instead
  --min-advantage: int = -48       # Optional hard minimum advantage floor per enemy (-48..48)
  --time-limit (-t): int = 30      # SCIP solver time limit in seconds (per solve phase)
  --all (-a)                       # Enumerate all optimal teams instead of returning one
  --with-matchups                  # With --all, include per-enemy primary/backup matchups for each team
  --max-solutions (-m): int = 1000 # With --all, max number of teams to return (-1 for unlimited)
  --min-adv-slack: int = 0         # With --all, allow min_advantage down to (optimal - slack)
  --primary-slack: int = 0         # With --all, allow total_primary_advantage down to (optimal - slack)
  --backup-slack: int = 0          # With --all, allow total_backup_advantage down to (optimal - slack)
  --team-size-slack: int = 0       # With --all, allow team_size up to min(max_team_size, optimal + slack)
] {
  if $max_solutions != -1 and $max_solutions < 1 {
    error make { msg: "--max-solutions must be >= 1 or -1 for unlimited" }
  }
  if $min_adv_slack < 0 or $primary_slack < 0 or $backup_slack < 0 or $team_size_slack < 0 {
    error make { msg: "slack options must be >= 0" }
  }

  let model_zpl = ($env.FILE_PWD | path join "enemy-model.zpl")
  let enemy_path = ($enemy_file | path expand)
  let enemies = (parse-enemies $enemy_path)
  let use_backups = (if $no_backups { 0 } else { 1 })
  let has_backups = ($use_backups == 1 and $max_team_size >= 2)

  # Phase 1: find the lexicographically optimal score (and one optimal team)
  let opt_prefix = (mktemp --dry)
  let sol_file = $"($opt_prefix).sol"

  run-zimpl $model_zpl $opt_prefix [
    $"-Denemy_file=($enemy_path)"
    $"-Dmax_team_size=($max_team_size)"
    $"-Duse_backups=($use_backups)"
    $"-Dmin_advantage_floor=($min_advantage)"
    "-Dcount_mode=0"
  ]

  let start_time = (date now)
  let scip_res = (
    scip
      -q
      -c $"set limits time ($time_limit)"
      -c $"read ($opt_prefix).lp"
      -c "optimize"
      -c $"write solution ($sol_file)"
      -c "quit"
    | complete
  )
  let opt_elapsed = ((date now) - $start_time)

  let sol_exists = ($sol_file | path exists)
  if not $sol_exists {
    rm -f $"($opt_prefix).lp" $"($opt_prefix).tbl" $sol_file
    error make { msg: $"SCIP did not produce a solution [exit ($scip_res.exit_code), elapsed ($opt_elapsed)]:\n($scip_res.stdout)\n($scip_res.stderr)" }
  }

  let parsed = (parse-sol $sol_file)
  rm -f $"($opt_prefix).lp" $"($opt_prefix).tbl" $sol_file

  if not $parsed.has_solution {
    if $all {
      return {
        status: $parsed.status
        truncated: false
        elapsed: $opt_elapsed
        count: 0
        optimal_team_size: null
        optimal_min_advantage: null
        optimal_min_advantage_mult: null
        optimal_primary_advantage: null
        optimal_primary_mult: null
        optimal_backup_advantage: null
        optimal_backup_mult: null
        teams: []
      }
    } else {
      return {
        status: $parsed.status
        elapsed: $opt_elapsed
        team_size: 0
        min_advantage: null
        min_advantage_mult: null
        total_primary_advantage: null
        total_primary_mult: null
        team: []
        matchups: []
      }
    }
  }

  let opt_team = (
    $parsed.vars
    | where { ($in.name | str starts-with "in_team$") and (($in.value | math round) == 1) }
    | each { |v|
        let p = ($v.name | split row "$")
        format-typing ($p | get 1) ($p | get 2)
      }
    | sort
  )

  let opt_adv_table = (build-adv-table $opt_team $enemies)
  let opt_eval = (evaluate-team $opt_team $enemies $opt_adv_table $has_backups)

  if not $all {
    return ({ status: $parsed.status, elapsed: $opt_elapsed } | merge $opt_eval)
  }

  # Phase 2: enumerate all teams meeting the optimal (or slack-relaxed) thresholds
  let target_min_adv = ([ $min_advantage ($opt_eval.min_advantage - $min_adv_slack) ] | math max)
  let target_primary_sum = ($opt_eval.total_primary_advantage - $primary_slack)
  let target_backup_sum = (if $has_backups { $opt_eval.total_backup_advantage - $backup_slack } else { -10000 })
  let target_team_size = ([ $max_team_size ($opt_eval.team_size + $team_size_slack) ] | math min)

  let count_prefix = (mktemp --dry)
  let all_sol_file = $"($count_prefix).csv"

  run-zimpl $model_zpl $count_prefix [
    $"-Denemy_file=($enemy_path)"
    $"-Dmax_team_size=($max_team_size)"
    $"-Duse_backups=($use_backups)"
    $"-Dmin_advantage_floor=($min_advantage)"
    "-Dcount_mode=1"
    $"-Dtarget_min_adv=($target_min_adv)"
    $"-Dtarget_primary_sum=($target_primary_sum)"
    $"-Dtarget_backup_sum=($target_backup_sum)"
    $"-Dtarget_team_size=($target_team_size)"
  ]

  # Ask for max_solutions + 1 so we only mark truncated when more solutions actually exist
  let sol_limit_args = (
    if $max_solutions >= 1 {
      [ "-c" $"set constraints countsols sollimit ($max_solutions + 1)" ]
    } else {
      []
    }
  )

  let count_res = (
    scip
      -c $"set limits time ($time_limit)"
      -c "set emphasis counter"
      -c "set constraints countsols collect TRUE"
      -c "set constraints countsols sparsetest FALSE"
      ...$sol_limit_args
      -c $"read ($count_prefix).lp"
      -c "count"
      -c $"write allsolutions ($all_sol_file)"
      -c "quit"
    | complete
  )
  let total_elapsed = ((date now) - $start_time)

  let raw_teams = (parse-all-solutions $all_sol_file)
  rm -f $"($count_prefix).lp" $"($count_prefix).tbl" $all_sol_file

  let scip_status_line = (
    $count_res.stdout
    | lines
    | where { str starts-with "SCIP Status" }
    | get -o 0
    | default ""
  )

  let hit_sol_limit = ($max_solutions >= 1 and ($raw_teams | length) > $max_solutions)
  let teams_list = (if $hit_sol_limit { $raw_teams | first $max_solutions } else { $raw_teams })

  let has_slack = ($min_adv_slack > 0 or $primary_slack > 0 or ($has_backups and $backup_slack > 0) or $team_size_slack > 0)
  let hit_time_limit = ($scip_status_line | str contains "time limit")
  let hit_other_interrupt = (not $hit_sol_limit and not $hit_time_limit and ($scip_status_line | str contains "interrupted"))
  let truncated = ($hit_sol_limit or $hit_time_limit or $hit_other_interrupt)

  let final_status = (
    if $parsed.status != "optimal solution found" {
      $"enumerated from non-optimal Phase 1 (($parsed.status))"
    } else if $hit_sol_limit {
      "truncated (solution limit reached)"
    } else if $hit_time_limit {
      "truncated (time limit reached)"
    } else if $hit_other_interrupt {
      "truncated (interrupted)"
    } else if $has_slack {
      "all matching teams found"
    } else {
      "all optimal teams found"
    }
  )

  let teams_output = (
    if $with_matchups {
      let all_typings = ($teams_list | flatten | uniq)
      let adv_table = (build-adv-table $all_typings $enemies)
      $teams_list | each { |t| evaluate-team $t $enemies $adv_table $has_backups }
    } else {
      $teams_list
    }
  )

  let opt_backup_adv = (if $has_backups { $opt_eval.total_backup_advantage } else { null })
  let opt_backup_mult = (if $has_backups { $opt_eval.total_backup_mult } else { null })

  {
    status: $final_status
    truncated: $truncated
    elapsed: $total_elapsed
    count: ($teams_list | length)
    optimal_team_size: $opt_eval.team_size
    optimal_min_advantage: $opt_eval.min_advantage
    optimal_min_advantage_mult: $opt_eval.min_advantage_mult
    optimal_primary_advantage: $opt_eval.total_primary_advantage
    optimal_primary_mult: $opt_eval.total_primary_mult
    optimal_backup_advantage: $opt_backup_adv
    optimal_backup_mult: $opt_backup_mult
    teams: $teams_output
  }
}
