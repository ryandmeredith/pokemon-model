module PokemonTeam

using Dates
using JSON
using JuMP
using Printf
using SCIP

export TYPE_NAMES,
    TYPE_INDEX,
    TYPE_CHART,
    UNUSED_TYPING_KEYS,
    Typing,
    TYPINGS,
    TYPING_BY_KEY,
    TYPING_BY_PAIR,
    EFF_MATRIX,
    canonical_typing,
    format_typing,
    parse_typing,
    type_eff,
    round_away,
    parse_enemies,
    solve_general,
    solve_enemy,
    solve_ace,
    list_aces,
    cli_main

include("types.jl")
include("solver.jl")
include("general.jl")
include("enemy.jl")
include("ace.jl")
include("cli.jl")

end
