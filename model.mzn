enum Type = {
  normal,
  fire,
  water,
  electric,
  grass,
  ice,
  fighting,
  poison,
  ground,
  flying,
  psychic,
  bug,
  rock,
  ghost,
  dragon,
  dark,
  steel,
  fairy,
};

enum Match = { I, W, N, S };

array[Type, Type] of Match: matchups = [|
  N, N, N, N, N, N, N, N, N, N, N, N, W, I, N, N, W, N, |
  N, W, W, N, S, S, N, N, N, N, N, S, W, N, W, N, S, N, |
  N, S, W, N, W, N, N, N, S, N, N, N, S, N, W, N, N, N, |
  N, N, S, W, W, N, N, N, I, S, N, N, N, N, W, N, N, N, |
  N, W, S, N, W, N, N, W, S, W, N, W, S, N, W, N, W, N, |
  N, W, W, N, S, W, N, N, S, S, N, N, N, N, S, N, W, N, |
  S, N, N, N, N, S, N, W, N, W, W, W, S, I, N, S, S, W, |
  N, N, N, N, S, N, N, W, W, N, N, N, W, W, N, N, I, S, |
  N, S, N, S, W, N, N, S, N, I, N, W, S, N, N, N, S, N, |
  N, N, N, W, S, N, S, N, N, N, N, S, W, N, N, N, W, N, |
  N, N, N, N, N, N, S, S, N, N, W, N, N, N, N, I, W, N, |
  N, W, N, N, S, N, W, W, N, W, S, N, N, W, N, S, W, W, |
  N, S, N, N, N, S, W, N, W, S, N, S, N, N, N, N, W, N, |
  I, N, N, N, N, N, N, N, N, N, S, N, N, S, N, W, N, N, |
  N, N, N, N, N, N, N, N, N, N, N, N, N, N, S, N, W, I, |
  N, N, N, N, N, N, W, N, N, N, S, N, N, S, N, W, N, W, |
  N, W, W, W, N, S, N, N, N, N, N, N, S, N, N, N, W, S, |
  N, W, N, N, N, N, S, W, N, N, N, N, N, N, S, S, W, N, |
|];

array[1..5] of set of Type: unused = [
  {normal, ice},
  {normal, bug},
  {normal, rock},
  {normal, steel},
  {ice, poison},
];

set of int: Pokemon = 1..166;

array[Pokemon] of Type: type1
  = [t1 | t1 in Type, t2 in t1.. where not ({t1,t2} in unused)];
array[Pokemon] of Type: type2
  = [t2 | t1 in Type, t2 in t1.. where not ({t1,t2} in unused)];

array[Match] of float: mult = [0, 0.5, 1, 2];

function float: get_mult(Type: a, Pokemon: p) =
  if type1[p] = type2[p] then
    mult[matchups[a, type1[p]]]
  else
    mult[matchups[a, type1[p]]] * mult[matchups[a, type2[p]]]
  endif;

function 0..16: damage(Pokemon: p1, Pokemon: p2) =
  round(4 * max(get_mult(type1[p1], p2), get_mult(type2[p1], p2)));

array[Pokemon,Pokemon] of -16..16: net_damage = array2d(Pokemon, Pokemon,
  [damage(p1, p2) - damage(p2, p1) | p1, p2 in Pokemon]
);

array[Pokemon] of var bool: in_team;

constraint sum(in_team) = 6;

constraint forall(p2 in Pokemon) (
  exists(p1 in Pokemon where net_damage[p1, p2] >= 4) (in_team[p1])
);

constraint sum(p2 in Pokemon, n in [6, 7, 8, 12, 14, 15, 16]) (
  exists(p1 in Pokemon where net_damage[p1, p2] >= n) (in_team[p1])
) = 289;

output ["\(type1[p]), \(type2[p])\n" | p in Pokemon where fix(in_team[p])];
