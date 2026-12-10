set Types := {
  "normal", "fire", "water", "electric", "grass", "ice",
  "fighting", "poison", "ground", "flying", "psychic", "bug",
  "rock", "ghost", "dragon", "dark", "steel", "fairy"
};

# Preserve Type enum ordering so unordered type pairs can be canonicalized (t1 <= t2)
param TypeIndex[Types] :=
  <"normal">    1,
  <"fire">      2,
  <"water">     3,
  <"electric">  4,
  <"grass">     5,
  <"ice">       6,
  <"fighting">  7,
  <"poison">    8,
  <"ground">    9,
  <"flying">   10,
  <"psychic">  11,
  <"bug">      12,
  <"rock">     13,
  <"ghost">    14,
  <"dragon">   15,
  <"dark">     16,
  <"steel">    17,
  <"fairy">    18;

# type_chart multipliers: I = Immune, R = Resistant, N = Neutral, W = Weak
param I := 0;
param R := 0.5;
param N := 1;
param W := 2;

param type_chart[Types * Types] :=
  |             "normal", "fire", "water", "electric", "grass", "ice", "fighting", "poison", "ground", "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy" |
  | "normal"   | N, N, N, N, N, N, N, N, N, N, N, N, R, I, N, N, R, N |
  | "fire"     | N, R, R, N, W, W, N, N, N, N, N, W, R, N, R, N, W, N |
  | "water"    | N, W, R, N, R, N, N, N, W, N, N, N, W, N, R, N, N, N |
  | "electric" | N, N, W, R, R, N, N, N, I, W, N, N, N, N, R, N, N, N |
  | "grass"    | N, R, W, N, R, N, N, R, W, R, N, R, W, N, R, N, R, N |
  | "ice"      | N, R, R, N, W, R, N, N, W, W, N, N, N, N, W, N, R, N |
  | "fighting" | W, N, N, N, N, W, N, R, N, R, R, R, W, I, N, W, W, R |
  | "poison"   | N, N, N, N, W, N, N, R, R, N, N, N, R, R, N, N, I, W |
  | "ground"   | N, W, N, W, R, N, N, W, N, I, N, R, W, N, N, N, W, N |
  | "flying"   | N, N, N, R, W, N, W, N, N, N, N, W, R, N, N, N, R, N |
  | "psychic"  | N, N, N, N, N, N, W, W, N, N, R, N, N, N, N, I, R, N |
  | "bug"      | N, R, N, N, W, N, R, R, N, R, W, N, N, R, N, W, R, R |
  | "rock"     | N, W, N, N, N, W, R, N, R, W, N, W, N, N, N, N, R, N |
  | "ghost"    | I, N, N, N, N, N, N, N, N, N, W, N, N, W, N, R, N, N |
  | "dragon"   | N, N, N, N, N, N, N, N, N, N, N, N, N, N, W, N, R, I |
  | "dark"     | N, N, N, N, N, N, R, N, N, N, W, N, N, W, N, R, N, R |
  | "steel"    | N, R, R, R, N, W, N, N, N, N, N, N, W, N, N, N, R, W |
  | "fairy"    | N, R, N, N, N, N, W, R, N, N, N, N, N, N, W, W, R, N |;

set UnusedTypings := {
  <"normal", "ice">,
  <"normal", "bug">,
  <"normal", "rock">,
  <"normal", "steel">,
  <"ice", "poison">
};

# 166 valid unordered type combinations (mono-types have t1 == t2)
set Typings := { <t1, t2> in Types * Types with TypeIndex[t1] <= TypeIndex[t2] } \ UnusedTypings;
do check card(Typings) == 166;

param eff[<atk, def1, def2> in Types * Typings] :=
  if def1 == def2 then
    type_chart[atk, def1]
  else
    type_chart[atk, def1] * type_chart[atk, def2]
  end;

param base := 4;
param base_advantage := base;
param max_advantage := base * W * W;
param min_total_advantage := 0;

param damage[<atk1, atk2, def1, def2> in Typings * Typings] :=
  base * max(eff[atk1, def1, def2], eff[atk2, def1, def2]);

param advantage[<t1, t2, u1, u2> in Typings * Typings] :=
  damage[t1, t2, u1, u2] - damage[u1, u2, t1, t2];

set Counters[<u1, u2, n> in Typings * { base_advantage..max_advantage }] :=
  {<t1, t2> in Typings with advantage[t1, t2, u1, u2] >= n};

set Targets :=
  {<u1, u2, n> in Typings * { base_advantage+1..max_advantage } with card(Counters[u1, u2, n]) > 0};

var in_team[Typings] binary;
var reached[Targets] implicit binary;

maximize total_advantage:
  sum<u1, u2, n> in Targets: reached[u1, u2, n];

subto team_size:
  sum<t1, t2> in Typings: in_team[t1, t2] == 6;

subto counter_all_typings: forall <u1, u2> in Typings:
  sum<t1, t2> in Counters[u1, u2, base_advantage]: in_team[t1, t2] >= 1;

subto target_reached: forall <u1, u2, n> in Targets:
  reached[u1, u2, n] <= sum<t1, t2> in Counters[u1, u2, n]: in_team[t1, t2];

subto advantage_floor:
  sum<u1, u2, n> in Targets: reached[u1, u2, n] >= min_total_advantage;
