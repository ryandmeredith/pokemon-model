include "lex_lesseq.mzn";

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

predicate is_strong(var Type: att, var Type: def1, var Type: def2) =
  let {
    var Match: m1 = matchups[att, def1];
    var Match: m2 = matchups[att, def2];
  }
  in m1 = S /\ m2 = S
  \/ m1 = S /\ m2 = N
  \/ m1 = N /\ m2 = S
  ;

array[1..6, 1..2] of var Type: team;

constraint forall(i in 1..6) (team[i,1] <= team[i,2]);

constraint forall(i in 1..5) (
  lex_lesseq(row(team, i), row(team, i+1))
);

constraint forall(d1 in Type, d2 in d1.. where not ({d1,d2} in unused)) (
  exists(att in Type where is_strong(att, d1, d2)) (att in team)
);

constraint forall(t in Type) (
  exists(i in 1..6) (not is_strong(t, team[i,1], team[i,2]))
);

constraint sum(t in Type, i in 1..6) (
  is_strong(t, team[i,1], team[i,2])
) = 13;
