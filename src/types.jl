const TYPE_NAMES = [
    "normal", "fire", "water", "electric", "grass", "ice",
    "fighting", "poison", "ground", "flying", "psychic", "bug",
    "rock", "ghost", "dragon", "dark", "steel", "fairy",
]

const TYPE_INDEX = Dict{String, Int}(t => i for (i, t) in enumerate(TYPE_NAMES))

const I = 0.0
const R = 0.5
const N = 1.0
const W = 2.0

# Rows = attacking type (1..18), Cols = defending type (1..18)
const TYPE_CHART = Float64[
#    nor  fir  wat  ele  gra  ice  fig  poi  gro  fly  psy  bug  roc  gho  dra  dar  ste  fai
      N    N    N    N    N    N    N    N    N    N    N    N    R    I    N    N    R    N; # normal
      N    R    R    N    W    W    N    N    N    N    N    W    R    N    R    N    W    N; # fire
      N    W    R    N    R    N    N    N    W    N    N    N    W    N    R    N    N    N; # water
      N    N    W    R    R    N    N    N    I    W    N    N    N    N    R    N    N    N; # electric
      N    R    W    N    R    N    N    R    W    R    N    R    W    N    R    N    R    N; # grass
      N    R    R    N    W    R    N    N    W    W    N    N    N    N    W    N    R    N; # ice
      W    N    N    N    N    W    N    R    N    R    R    R    W    I    N    W    W    R; # fighting
      N    N    N    N    W    N    N    R    R    N    N    N    R    R    N    N    I    W; # poison
      N    W    N    W    R    N    N    W    N    I    N    R    W    N    N    N    W    N; # ground
      N    N    N    R    W    N    W    N    N    N    N    W    R    N    N    N    R    N; # flying
      N    N    N    N    N    N    W    W    N    N    R    N    N    N    N    I    R    N; # psychic
      N    R    N    N    W    N    R    R    N    R    W    N    N    R    N    W    R    R; # bug
      N    W    N    N    N    W    R    N    R    W    N    W    N    N    N    N    R    N; # rock
      I    N    N    N    N    N    N    N    N    N    W    N    N    W    N    R    N    N; # ghost
      N    N    N    N    N    N    N    N    N    N    N    N    N    N    W    N    R    I; # dragon
      N    N    N    N    N    N    R    N    N    N    W    N    N    W    N    R    N    R; # dark
      N    R    R    R    N    W    N    N    N    N    N    N    W    N    N    N    R    W; # steel
      N    R    N    N    N    N    W    R    N    N    N    N    N    N    W    W    R    N; # fairy
]

const UNUSED_TYPING_KEYS = Set([
    "normal/ice",
    "normal/bug",
    "normal/rock",
    "normal/steel",
    "ice/poison",
])

struct Typing
    idx::Int
    t1::Int
    t2::Int
    key::String
end

function format_typing(t1::Int, t2::Int)::String
    return t1 == t2 ? TYPE_NAMES[t1] : "$(TYPE_NAMES[t1])/$(TYPE_NAMES[t2])"
end

function format_typing(t1::AbstractString, t2::AbstractString)::String
    if t2 == "none" || t1 == t2
        return String(t1)
    else
        return "$(t1)/$(t2)"
    end
end

function _build_typings()
    list = Typing[]
    for i in 1:18
        for j in i:18
            key = format_typing(i, j)
            if !(key in UNUSED_TYPING_KEYS)
                push!(list, Typing(length(list) + 1, i, j, key))
            end
        end
    end
    @assert length(list) == 166 "Expected 166 valid typings, got $(length(list))"
    return list
end

const TYPINGS = _build_typings()
const TYPING_BY_KEY = Dict{String, Typing}(tp.key => tp for tp in TYPINGS)
const TYPING_BY_PAIR = Dict{Tuple{Int, Int}, Typing}((tp.t1, tp.t2) => tp for tp in TYPINGS)

"""
    type_eff(atk::Int, def1::Int, def2::Int) -> Float64

Effectiveness multiplier of attacking type `atk` against defending types `(def1, def2)`.
`def2 == 0` (from `"none"`) or `def1 == def2` represents a mono-type defender.
"""
@inline function type_eff(atk::Int, def1::Int, def2::Int)::Float64
    if def2 == 0 || def1 == def2
        return TYPE_CHART[atk, def1]
    else
        return TYPE_CHART[atk, def1] * TYPE_CHART[atk, def2]
    end
end

const EFF_MATRIX = Float64[type_eff(atk, tp.t1, tp.t2) for atk in 1:18, tp in TYPINGS]

"""
    canonical_typing(t1::AbstractString, t2::AbstractString) -> Typing

Canonicalize a pair of lowercase type names (`t2` may be `"none"`) into a `Typing`.
"""
function canonical_typing(t1::AbstractString, t2::AbstractString)::Typing
    i1 = get(TYPE_INDEX, t1, 0)
    i1 == 0 && error("Unknown type: '$t1'")
    if t2 == "none" || t1 == t2
        pair = (i1, i1)
    else
        i2 = get(TYPE_INDEX, t2, 0)
        i2 == 0 && error("Unknown type: '$t2'")
        pair = i1 <= i2 ? (i1, i2) : (i2, i1)
    end
    haskey(TYPING_BY_PAIR, pair) || error("Excluded/invalid typing: $(TYPE_NAMES[pair[1]])/$(TYPE_NAMES[pair[2]])")
    return TYPING_BY_PAIR[pair]
end

"""
    parse_typing(s::AbstractString) -> Typing

Parse `"fire"` or `"fire/flying"` (either type order) into a canonical `Typing`.
"""
function parse_typing(s::AbstractString)::Typing
    parts = split(strip(s), '/')
    if length(parts) == 1
        return canonical_typing(parts[1], "none")
    elseif length(parts) == 2
        return canonical_typing(parts[1], parts[2])
    else
        error("Invalid typing string: '$s'")
    end
end

"""
    round_away(x::Real) -> Int

Round half-way values away from zero, matching ZIMPL `round()` and Nushell `math round`.
"""
@inline round_away(x::Real)::Int = round(Int, x, RoundNearestTiesAway)
