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

set UnusedTypings :=
  { <"normal", "ice">
  , <"normal", "bug">
  , <"normal", "rock">
  , <"normal", "steel">
  , <"ice", "poison">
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

# Enumeration mode parameters (count_mode == 1 fixes targets for SCIP `count` without duplicate assignments)
param count_mode := 0;
param target_min_adv := -48;
param target_primary_sum := -10000;
param target_backup_sum := -10000;
param target_team_size := 6;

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
do check count_mode == 0 or count_mode == 1;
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
  round(our_damage[t1, t2, e] - enemy_damage[e, t1, t2]);

param has_backups := if use_backups == 1 and max_team_size >= 2 then 1 else 0 end;
param min_team_size := if has_backups == 1 then 2 else 1 end;
param size_limit := if count_mode == 1 then target_team_size else max_team_size end;
do check size_limit >= min_team_size and size_limit <= max_team_size;

param max_abs_adv := base * stab * W * W; # 48
param adv_span := 2 * max_abs_adv;        # 96

# Threshold formulation: primary_adv[e] is the highest advantage in the team,
# and backup_adv[e] is the second-highest (from a distinct typing).
# Compressing to distinct achievable advantage values per enemy keeps the model tiny
# and ensures every auxiliary binary variable is uniquely determined by in_team.
set AdvLevels := { -max_abs_adv..max_abs_adv };

param min_possible_adv[<e> in Enemies] := min <t1, t2> in Typings: advantage[t1, t2, e];
param max_possible_adv[<e> in Enemies] := max <t1, t2> in Typings: advantage[t1, t2, e];

set Counters[<e, v> in Enemies * AdvLevels] :=
  { <t1, t2> in Typings with advantage[t1, t2, e] >= v };

set PrimaryTargets :=
  { <e, v> in Enemies * AdvLevels with
      v > min_possible_adv[e]
      and v <= max_possible_adv[e]
      and (v == max_possible_adv[e] or card(Counters[e, v]) > card(Counters[e, v + 1])) };

set BackupTargets :=
  { <e, v> in PrimaryTargets with has_backups == 1 and card(Counters[e, v]) >= 2 };

param prev_adv[<e, v> in PrimaryTargets] :=
  max <t1, t2> in Typings with advantage[t1, t2, e] < v: advantage[t1, t2, e];

param step_adv[<e, v> in PrimaryTargets] := v - prev_adv[e, v];

# Exact lexicographic weights (used only in optimize mode):
#   1. Maximize min_adv (worst primary matchup across enemy Pokemon)
#   2. Maximize sum of primary matchup advantages
#   3. Maximize sum of distinct backup matchup advantages (when enabled and max_team_size >= 2)
#   4. Minimize team size (avoid adding unused slots)
param w_size    := 1;
param w_backup  := if has_backups == 1 then max_team_size + 1 else 0 end;
param w_primary := w_backup * adv_span * card(Enemies) + max_team_size + 1;
param w_min     := (w_primary + w_backup) * adv_span * card(Enemies) + max_team_size + 1;

set OptOnly   := { <k> in { 1 } with count_mode == 0 };
set CountOnly := { <k> in { 1 } with count_mode == 1 };

var in_team[Typings] binary;
var p_reach[PrimaryTargets] binary;
var b_reach[BackupTargets] binary;
var min_adv[OptOnly] integer >= -max_abs_adv <= max_abs_adv;

maximize team_score:
  sum <k> in OptOnly: (
      w_min     * min_adv[k]
    + w_primary * (sum <e> in Enemies: (min_possible_adv[e] + sum <e, v> in PrimaryTargets: step_adv[e, v] * p_reach[e, v]))
    + w_backup  * (sum <e> in Enemies with has_backups == 1: (min_possible_adv[e] + sum <e, v> in BackupTargets: step_adv[e, v] * b_reach[e, v]))
    - w_size    * (sum <t1, t2> in Typings: in_team[t1, t2])
  );

subto team_size_max:
  sum <t1, t2> in Typings: in_team[t1, t2] <= size_limit;

subto team_size_min:
  sum <t1, t2> in Typings: in_team[t1, t2] >= min_team_size;

# Primary threshold indicators: p_reach[e, v] == 1 iff at least 1 team member has advantage >= v
subto p_upper: forall <e, v> in PrimaryTargets:
  p_reach[e, v] <= sum <t1, t2> in Counters[e, v]: in_team[t1, t2];

subto p_lower: forall <k> in CountOnly: forall <e, v> in PrimaryTargets:
  sum <t1, t2> in Counters[e, v]: in_team[t1, t2] <= size_limit * p_reach[e, v];

# Backup threshold indicators: b_reach[e, v] == 1 iff at least 2 team members have advantage >= v
subto b_upper: forall <e, v> in BackupTargets:
  2 * b_reach[e, v] <= sum <t1, t2> in Counters[e, v]: in_team[t1, t2];

subto b_lower: forall <k> in CountOnly: forall <e, v> in BackupTargets:
  sum <t1, t2> in Counters[e, v]: in_team[t1, t2] <= 1 + (size_limit - 1) * b_reach[e, v];

# Optimize-mode constraints
subto min_advantage_bound: forall <k> in OptOnly: forall <e> in Enemies:
  min_adv[k] <= min_possible_adv[e] + sum <e, v> in PrimaryTargets: step_adv[e, v] * p_reach[e, v];

subto min_advantage_floor_constr: forall <k> in OptOnly:
  min_adv[k] >= min_advantage_floor;

# Count-mode constraints (all auxiliary variables remain uniquely determined by in_team)
subto count_min_adv: forall <k> in CountOnly: forall <e> in Enemies:
  min_possible_adv[e] + sum <e, v> in PrimaryTargets: step_adv[e, v] * p_reach[e, v] >= target_min_adv;

subto count_primary_sum: forall <k> in CountOnly:
  sum <e> in Enemies: (min_possible_adv[e] + sum <e, v> in PrimaryTargets: step_adv[e, v] * p_reach[e, v]) >= target_primary_sum;

subto count_backup_sum: forall <k> in CountOnly with has_backups == 1:
  sum <e> in Enemies: (min_possible_adv[e] + sum <e, v> in BackupTargets: step_adv[e, v] * b_reach[e, v]) >= target_backup_sum;
