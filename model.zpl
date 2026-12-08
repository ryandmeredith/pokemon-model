set Types := {
  "normal", "fire", "water", "electric", "grass", "ice",
  "fighting", "poison", "ground", "flying", "psychic", "bug",
  "rock", "ghost", "dragon", "dark", "steel", "fairy"
};

# Preserve Type enum ordering so unordered type pairs can be canonicalized (t1 <= t2)
param TypeOrd[Types] :=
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

# Match effectiveness multipliers: I = Immune, W = Weak, N = Neutral, S = Strong
param I := 0;
param W := 0.5;
param N := 1;
param S := 2;

param matchups[Types * Types] :=
  | "normal", "fire", "water", "electric", "grass", "ice", "fighting", "poison", "ground", "flying", "psychic", "bug", "rock", "ghost", "dragon", "dark", "steel", "fairy" |
  | "normal"   | N, N, N, N, N, N, N, N, N, N, N, N, W, I, N, N, W, N |
  | "fire"     | N, W, W, N, S, S, N, N, N, N, N, S, W, N, W, N, S, N |
  | "water"    | N, S, W, N, W, N, N, N, S, N, N, N, S, N, W, N, N, N |
  | "electric" | N, N, S, W, W, N, N, N, I, S, N, N, N, N, W, N, N, N |
  | "grass"    | N, W, S, N, W, N, N, W, S, W, N, W, S, N, W, N, W, N |
  | "ice"      | N, W, W, N, S, W, N, N, S, S, N, N, N, N, S, N, W, N |
  | "fighting" | S, N, N, N, N, S, N, W, N, W, W, W, S, I, N, S, S, W |
  | "poison"   | N, N, N, N, S, N, N, W, W, N, N, N, W, W, N, N, I, S |
  | "ground"   | N, S, N, S, W, N, N, S, N, I, N, W, S, N, N, N, S, N |
  | "flying"   | N, N, N, W, S, N, S, N, N, N, N, S, W, N, N, N, W, N |
  | "psychic"  | N, N, N, N, N, N, S, S, N, N, W, N, N, N, N, I, W, N |
  | "bug"      | N, W, N, N, S, N, W, W, N, W, S, N, N, W, N, S, W, W |
  | "rock"     | N, S, N, N, N, S, W, N, W, S, N, S, N, N, N, N, W, N |
  | "ghost"    | I, N, N, N, N, N, N, N, N, N, S, N, N, S, N, W, N, N |
  | "dragon"   | N, N, N, N, N, N, N, N, N, N, N, N, N, N, S, N, W, I |
  | "dark"     | N, N, N, N, N, N, W, N, N, N, S, N, N, S, N, W, N, W |
  | "steel"    | N, W, W, W, N, S, N, N, N, N, N, N, S, N, N, N, W, S |
  | "fairy"    | N, W, N, N, N, N, S, W, N, N, N, N, N, N, S, S, W, N |;

set Unused := {
  <"normal", "ice">,
  <"normal", "bug">,
  <"normal", "rock">,
  <"normal", "steel">,
  <"ice", "poison">
};

# 166 valid unordered type combinations (mono-types have t1 == t2)
set Pokemon := { <t1, t2> in Types * Types with TypeOrd[t1] <= TypeOrd[t2] } \ Unused;
do check card(Pokemon) == 166;

param mult[<a, d1, d2> in Types * Pokemon] :=
  if d1 == d2 then
    matchups[a, d1]
  else
    matchups[a, d1] * matchups[a, d2]
  end;

param damage[<a1, a2, d1, d2> in Pokemon * Pokemon] :=
  4 * max(mult[a1, d1, d2], mult[a2, d1, d2]);

param net_damage[<t1, t2, u1, u2> in Pokemon * Pokemon] :=
  damage[t1, t2, u1, u2] - damage[u1, u2, t1, t2];

set Strong[<u1, u2, n> in Pokemon * {4..16}] :=
  { <t1, t2> in Pokemon with net_damage[t1, t2, u1, u2] >= n };
set Weak := { <t1, t2, n> in Pokemon * {5..16} with card(Strong[t1, t2, n]) > 0 };

var in_team[Pokemon] binary;
var y[Weak] binary;

subto team_size:
  sum<t1, t2> in Pokemon: in_team[t1, t2] <= 6;

subto cover_all: forall<u1, u2> in Pokemon:
  sum<t1, t2> in Strong[u1, u2, 4]: in_team[t1, t2] >= 1;

subto y_bound: forall<u1, u2, n> in Weak:
  y[u1, u2, n] <= sum<t1, t2> in Strong[u1, u2, n]: in_team[t1, t2]
  and card(Strong[u1, u2, n]) * y[u1, u2, n] >= sum<t1, t2> in Strong[u1, u2, n]: in_team[t1, t2];

subto obj_min:
  sum<u1, u2, i> in Weak: y[u1, u2, i] >= 532;
