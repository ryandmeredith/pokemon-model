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

# Configurable parameters (override with zimpl -Dparam=value)
param enemy_file := "enemies/cynthia.dat";
param max_team_size := 6;
param use_backups := 1;
param min_advantage_floor := -48;

set TypesOrNone := Types union { "none" };
set MoveSlots := { 1..4 };

# Read enemy team table: name type1 type2 move1 move2 move3 move4
# Use "none" for a mono-type's second type or for non-damaging/empty move slots.
set Enemies := { read enemy_file as "<1s>" comment "#" };
param enemy_type1[Enemies] := read enemy_file as "<1s> 2s" comment "#";
param enemy_type2[Enemies] := read enemy_file as "<1s> 3s" comment "#";
param enemy_move1[Enemies] := read enemy_file as "<1s> 4s" comment "#";
param enemy_move2[Enemies] := read enemy_file as "<1s> 5s" comment "#";
param enemy_move3[Enemies] := read enemy_file as "<1s> 6s" comment "#";
param enemy_move4[Enemies] := read enemy_file as "<1s> 7s" comment "#";

# Validate input data
do check card(Enemies) >= 1;
do check max_team_size >= 1 and max_team_size <= card(Typings);
do forall <e> in Enemies do check <enemy_type1[e]> in Types;
do forall <e> in Enemies do check <enemy_type2[e]> in TypesOrNone;
do forall <e> in Enemies do check <enemy_move1[e]> in TypesOrNone;
do forall <e> in Enemies do check <enemy_move2[e]> in TypesOrNone;
do forall <e> in Enemies do check <enemy_move3[e]> in TypesOrNone;
do forall <e> in Enemies do check <enemy_move4[e]> in TypesOrNone;

# Scale by 8 so all effectiveness * STAB products are exact integers (0..48)
param base := 8;
param stab := 1.5;

# Effectiveness of an attack of type atk against enemy e (handles arbitrary type order and "none")
param eff_vs_enemy[<atk, e> in Types * Enemies] :=
  if enemy_type2[e] == "none" or enemy_type1[e] == enemy_type2[e] then
    type_chart[atk, enemy_type1[e]]
  else
    type_chart[atk, enemy_type1[e]] * type_chart[atk, enemy_type2[e]]
  end;

# Our Pokemon only uses STAB moves and picks its best STAB move against enemy e
param our_damage[<t1, t2, e> in Typings * Enemies] :=
  base * stab * max(eff_vs_enemy[t1, e], eff_vs_enemy[t2, e]);

param enemy_move[<e, m> in Enemies * MoveSlots] :=
  if m == 1 then enemy_move1[e]
  else if m == 2 then enemy_move2[e]
  else if m == 3 then enemy_move3[e]
  else enemy_move4[e]
  end end end;

# Enemy move damage against our typing <t1, t2>, applying 1.5x STAB if move matches enemy type
param enemy_move_damage[<e, m, t1, t2> in Enemies * MoveSlots * Typings] :=
  if enemy_move[e, m] == "none" then
    0
  else
    base
    * (if enemy_move[e, m] == enemy_type1[e] or enemy_move[e, m] == enemy_type2[e] then stab else 1 end)
    * eff[enemy_move[e, m], t1, t2]
  end;

# Enemy uses whichever damaging move deals the most damage against <t1, t2>
param enemy_damage[<e, t1, t2> in Enemies * Typings] :=
  max <m> in MoveSlots: enemy_move_damage[e, m, t1, t2];

# Exact integer advantage in [-48, +48]
param advantage[<t1, t2, e> in Typings * Enemies] :=
  our_damage[t1, t2, e] - enemy_damage[e, t1, t2];

# Exact lexicographic weights:
#   1. Maximize min_adv (worst primary matchup across enemy Pokemon)
#   2. Maximize sum of primary matchup advantages
#   3. Maximize sum of distinct backup matchup advantages (when enabled and max_team_size >= 2)
#   4. Minimize team size (avoid adding unused slots)
param has_backups := if use_backups == 1 and max_team_size >= 2 then 1 else 0 end;
param max_abs_adv := base * stab * W * W; # 48
param adv_span := 2 * max_abs_adv;        # 96

param w_size    := 1;
param w_backup  := if has_backups == 1 then max_team_size + 1 else 0 end;
param w_primary := w_backup * adv_span * card(Enemies) + max_team_size + 1;
param w_min     := (w_primary + w_backup) * adv_span * card(Enemies) + max_team_size + 1;

set BackupEnemies := { <e> in Enemies with has_backups == 1 };
set BackupPairs   := BackupEnemies * Typings;

var in_team[Typings] binary;
var face[Enemies * Typings] binary;
var backup[BackupPairs] binary;
var primary_adv[Enemies] real >= -max_abs_adv <= max_abs_adv;
var backup_adv[BackupEnemies] real >= -max_abs_adv <= max_abs_adv;
var min_adv real >= -max_abs_adv <= max_abs_adv;

maximize team_score:
    w_min     * min_adv
  + w_primary * (sum <e> in Enemies: primary_adv[e])
  + w_backup  * (sum <e> in BackupEnemies: backup_adv[e])
  - w_size    * (sum <t1, t2> in Typings: in_team[t1, t2]);

subto team_size_max:
  sum <t1, t2> in Typings: in_team[t1, t2] <= max_team_size;

subto team_size_min:
  sum <t1, t2> in Typings: in_team[t1, t2] >= 1;

subto face_one_per_enemy: forall <e> in Enemies:
  sum <t1, t2> in Typings: face[e, t1, t2] == 1;

subto face_must_be_in_team: forall <e, t1, t2> in Enemies * Typings with has_backups == 0:
  face[e, t1, t2] <= in_team[t1, t2];

subto def_primary_adv: forall <e> in Enemies:
  primary_adv[e] == sum <t1, t2> in Typings: advantage[t1, t2, e] * face[e, t1, t2];

subto min_advantage_bound: forall <e> in Enemies:
  min_adv <= primary_adv[e];

subto min_advantage_floor_constr:
  min_adv >= min_advantage_floor;

subto backup_one_per_enemy: forall <e> in BackupEnemies:
  sum <t1, t2> in Typings: backup[e, t1, t2] == 1;

subto backup_distinct_and_in_team: forall <e, t1, t2> in BackupPairs:
  face[e, t1, t2] + backup[e, t1, t2] <= in_team[t1, t2];

subto def_backup_adv: forall <e> in BackupEnemies:
  backup_adv[e] == sum <t1, t2> in Typings: advantage[t1, t2, e] * backup[e, t1, t2];
