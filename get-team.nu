export def main [file: path] {
  open $file
  | select ...($in | columns | where $it =~ in_team)
  | each {
    transpose row col
    | where col =~ "1"
    | get row
    | parse " in_team${type1}${type2}"
  }
}
