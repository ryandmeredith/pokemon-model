export def main [] {
  let teams = mktemp --suffix .csv --dry
  (scip
    -c "set emphasis counter"
    -c "set constraints countsols sollimit 100"
    -c "set constraints countsols collect TRUE"
    -c "read model.zpl"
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
