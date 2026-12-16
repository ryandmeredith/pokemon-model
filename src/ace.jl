const LEGENDARY_DEX_IDS = Set{Int}([
    144, 145, 146, 150, 151,
    243, 244, 245, 249, 250, 251,
    377, 378, 379, 380, 381, 382, 383, 384, 385, 386,
    480, 481, 482, 483, 484, 485, 486, 487, 488, 489, 490, 491, 492, 493, 494,
    638, 639, 640, 641, 642, 643, 644, 645, 646, 647, 648, 649,
    716, 717, 718, 719, 720, 721,
    772, 773, 785, 786, 787, 788, 789, 790, 791, 792, 793, 794, 795, 796, 797, 798, 799, 800, 801, 802, 803, 804, 805, 806, 807, 808, 809,
    888, 889, 890, 891, 892, 893, 894, 895, 896, 897, 898, 905,
    984, 985, 986, 987, 988, 989, 990, 991, 992, 993, 994, 995,
    1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010,
    1014, 1015, 1016, 1017, 1020, 1021, 1022, 1023, 1024, 1025,
])

const EXCLUDED_KEYS = Set{String}([
    "Aegislash-Blade", "Zygarde-Complete", "Greninja-Ash", "Palafin-Hero",
    "Wishiwashi-School", "Wishiwashi-Sevii-School",
    "Darmanitan-Zen", "Darmanitan-Galar-Zen",
    "Eiscue-Noice", "Minior-Core",
    "Castform-Sunny", "Castform-Rainy", "Castform-Snowy",
    "Cherrim-Sunshine", "Cramorant-Gulping", "Cramorant-Gorging",
    "Morpeko-Hangry", "Eternatus-Eternamax",
    "Gimmighoul-Roaming", "Floette-Eternal",
    "Meloetta-Pirouette", "Mimikyu-Busted", "Necrozma-Ultra",
    "Terapagos-Stellar", "Zygarde-10%", "Zygarde-10%-Power-Construct",
])

const DEF_ABILITY_TAGS = Dict{Int, String}(
    26  => "ground_immune",   # Levitate
    188 => "ground_immune",   # Earth Eater
    18  => "fire_immune",     # Flash Fire
    254 => "fire_immune",     # Well-Baked Body
    11  => "water_immune",    # Water Absorb
    131 => "water_immune",    # Storm Drain
    98  => "dry_skin",        # Dry Skin
    10  => "electric_immune", # Volt Absorb
    31  => "electric_immune", # Lightning Rod
    80  => "electric_immune", # Motor Drive
    113 => "grass_immune",    # Sap Sipper
    223 => "rock_immune",     # Mountaineer
    47  => "thick_fat",       # Thick Fat
    97  => "fire_resist",     # Heatproof
    177 => "fire_resist",     # Water Bubble (also boosts Water 2x for offense)
    72  => "ghost_resist",    # Purifying Salt
    100 => "se_075",          # Solid Rock / Filter / Prism Armor
    217 => "se_050",          # Primal Armor
)

const VULNERABLE_CHARGE_MOVES = Set{String}([
    "Solar Beam", "Solar Blade", "Skull Bash", "Sky Attack",
    "Razor Wind", "Freeze Shock", "Ice Burn", "Meteor Beam", "Electro Shot",
])

const SEMI_INVULN_MOVES = Set{String}([
    "Fly", "Dig", "Dive", "Bounce", "Phantom Force", "Shadow Force", "Sky Drop",
])

const SELF_KO_MOVES = Set{String}([
    "Self-Destruct", "Explosion", "Misty Explosion", "Final Gambit",
])

const CONDITIONAL_GIMMICK_MOVES = Set{String}([
    "Last Resort", "Focus Punch", "Dream Eater", "Snore",
    "Synchronoise", "Belch", "Steel Roller", "Future Sight", "Doom Desire",
    "Burn Up", "Double Shock", "Upper Hand", "Endeavor", "Flail", "Reversal",
    "Gyro Ball", "Electro Ball", "Heavy Slam", "Heat Crash", "Low Kick", "Grass Knot",
    "Foul Play", "Body Press", "Mirror Coat", "Counter", "Metal Burst", "Comeuppance",
    "Bide", "Night Shade", "Seismic Toss", "Sonic Boom", "Dragon Rage", "Psywave",
    "Super Fang", "Nature's Madness", "Ruination", "False Swipe", "Payback",
])

const FIXED_2_HIT_MOVES = Set{String}([
    "Double Kick", "Bonemerang", "Double Hit", "Dual Chop",
    "Gear Grind", "Twin Beam", "Tachyon Cutter", "Dragon Darts", "Dual Wingbeat", "Double Iron Bash",
])

const FIXED_3_HIT_MOVES = Set{String}([
    "Triple Kick", "Triple Axel", "Triple Dive", "Surging Strikes",
])

const MULTI_2_5_MOVES = Set{String}([
    "Double Slap", "Comet Punch", "Fury Attack", "Pin Missile", "Spike Cannon",
    "Barrage", "Fury Swipes", "Bone Rush", "Arm Thrust", "Bullet Seed",
    "Icicle Spear", "Rock Blast", "Tail Slap", "Water Shuriken", "Scale Shot",
])

const SHARPNESS_MOVES = Set{String}([
    "Cut", "Slash", "Night Slash", "Psycho Cut", "Leaf Blade", "Sacred Sword", "Secret Sword",
    "Razor Shell", "X-Scissor", "Cross Poison", "Air Slash", "Air Cutter", "Solar Blade",
    "Aqua Cutter", "Kowtow Cleave", "Bitter Blade", "Ceaseless Edge", "Stone Axe",
    "Population Bomb", "Fury Cutter", "Aerial Ace", "Behemoth Blade", "Psyblade", "Mighty Cleave",
])

const STRONG_JAW_MOVES = Set{String}([
    "Bite", "Crunch", "Fire Fang", "Ice Fang", "Thunder Fang",
    "Poison Fang", "Psychic Fangs", "Hyper Fang", "Fishious Rend", "Jaw Lock",
])

const IRON_FIST_MOVES = Set{String}([
    "Comet Punch", "Mega Punch", "Fire Punch", "Ice Punch", "Thunder Punch",
    "Mach Punch", "Dynamic Punch", "Focus Punch", "Meteor Mash", "Shadow Punch",
    "Sky Uppercut", "Hammer Arm", "Drain Punch", "Bullet Punch", "Power-Up Punch",
    "Plasma Fists", "Double Iron Bash", "Wicked Blow", "Surging Strikes",
    "Jet Punch", "Rage Fist", "Headlong Rush",
])

const MEGA_LAUNCHER_MOVES = Set{String}([
    "Aura Sphere", "Dark Pulse", "Dragon Pulse", "Water Pulse",
    "Heal Pulse", "Origin Pulse", "Terrain Pulse",
])

const STRIKER_MOVES = Set{String}([
    "Double Kick", "Mega Kick", "Jump Kick", "Rolling Kick", "High Jump Kick",
    "Blaze Kick", "Triple Kick", "Low Sweep", "Triple Axel", "Thunderous Kick",
    "Trop Kick", "Pyro Ball", "Axe Kick",
])

const PUNK_ROCK_MOVES = Set{String}([
    "Growl", "Roar", "Sing", "Supersonic", "Screech", "Snore", "Uproar",
    "Hyper Voice", "Metal Sound", "Grass Whistle", "Bug Buzz", "Chatter",
    "Echoed Voice", "Relic Song", "Snarl", "Disarming Voice", "Boomburst",
    "Sparkling Aria", "Clanging Scales", "Clangorous Soul", "Overdrive",
    "Torch Song", "Alluring Voice", "Psychic Noise",
])

const ENCOUNTER_KEYS = [
    "wild-day", "wild-night", "wild-surf", "wild-oldRod", "wild-goodRod", "wild-superRod",
    "fixed-gift", "fixed-trade", "fixed-overworld", "fixed-roaming",
    "raid1", "raid2", "raid3", "raid4", "raid5", "raid6",
]

function default_data_path()::String
    isfile("data.json") && return "data.json"
    root = pkgdir(@__MODULE__)
    if root !== nothing
        p = joinpath(root, "data.json")
        isfile(p) && return p
    end
    return "data.json"
end

@inline function _is_excluded_key(key::AbstractString)::Bool
    key in EXCLUDED_KEYS && return true
    startswith(key, "Pikachu-") && return true
    startswith(key, "Arceus-") && return true
    startswith(key, "Silvally-") && return true
    return false
end

@inline function _sanitize_id(s::AbstractString)::String
    replaced = replace(lowercase(s), r"[^a-z0-9]+" => "_")
    return strip(replaced, '_')
end

function compute_obtainable_set(raw_data, cap::Int)::Set{Int}
    seen = Set{Int}()
    for area in raw_data["areas"]
        for ek in ENCOUNTER_KEYS
            block = get(area, ek, nothing)
            block === nothing && continue
            for (cap_str, items) in block
                c = parse(Int, String(cap_str))
                c <= cap || continue
                for item in items
                    sid = item isa AbstractVector ? Int(item[1]) : Int(item)
                    push!(seen, sid)
                end
            end
        end
    end

    queue = collect(seen)
    species = raw_data["species"]
    while !isempty(queue)
        next_q = Int[]
        for sid in queue
            sp = get(species, string(sid), nothing)
            sp === nothing && continue
            evos = get(sp, "evolutions", nothing)
            evos === nothing && continue
            for ev in evos
                target = Int(ev[3])
                if !(target in seen)
                    push!(seen, target)
                    push!(next_q, target)
                end
            end
        end
        queue = next_q
    end
    return seen
end

@inline function def_eff_multiplier(atk_name::AbstractString, raw_eff::Float64, tag::AbstractString)::Float64
    tag == "ground_immune" && atk_name == "ground" && return 0.0
    tag == "fire_immune" && atk_name == "fire" && return 0.0
    tag == "water_immune" && atk_name == "water" && return 0.0
    tag == "dry_skin" && atk_name == "water" && return 0.0
    tag == "dry_skin" && atk_name == "fire" && return 1.25 * raw_eff
    tag == "electric_immune" && atk_name == "electric" && return 0.0
    tag == "grass_immune" && atk_name == "grass" && return 0.0
    tag == "rock_immune" && atk_name == "rock" && return 0.0
    tag == "thick_fat" && (atk_name == "fire" || atk_name == "ice") && return 0.5 * raw_eff
    tag == "fire_resist" && atk_name == "fire" && return 0.5 * raw_eff
    tag == "ghost_resist" && atk_name == "ghost" && return 0.5 * raw_eff
    tag == "se_075" && raw_eff > 1.0 && return 0.75 * raw_eff
    tag == "se_050" && raw_eff > 1.0 && return 0.5 * raw_eff
    return raw_eff
end

function build_def_eff_against_mon(t1::Int, t2::Int, tag::AbstractString)::Vector{Float64}
    eff_against = Vector{Float64}(undef, 18)
    for atk in 1:18
        raw = t1 == t2 ? TYPE_CHART[atk, t1] : TYPE_CHART[atk, t1] * TYPE_CHART[atk, t2]
        eff_against[atk] = def_eff_multiplier(TYPE_NAMES[atk], raw, tag)
    end
    return eff_against
end

function build_opp_threat_vec(t1::Int, t2::Int, tag::AbstractString, rel_bulk::Float64)::Vector{Float64}
    def_vec = build_def_eff_against_mon(t1, t2, tag)
    vec = Vector{Float64}(undef, length(TYPINGS))
    for u in TYPINGS
        e1 = def_vec[u.t1]
        e2 = def_vec[u.t2]
        best_e = e1 >= e2 ? e1 : e2
        vec[u.idx] = (120.0 * best_e) / rel_bulk
    end
    return vec
end

function calc_sup_adv_vec(t1::Int, t2::Int, tag::AbstractString)::Vector{Int}
    def_vec = build_def_eff_against_mon(t1, t2, tag)
    vec = Vector{Int}(undef, length(TYPINGS))
    for u in TYPINGS
        our_e1 = EFF_MATRIX[t1, u.idx]
        our_e2 = EFF_MATRIX[t2, u.idx]
        our_e = our_e1 >= our_e2 ? our_e1 : our_e2
        def_e1 = def_vec[u.t1]
        def_e2 = def_vec[u.t2]
        def_e = def_e1 >= def_e2 ? def_e1 : def_e2
        vec[u.idx] = round_away(8.0 * our_e - 8.0 * def_e)
    end
    return vec
end

function _ability_display_name(raw_data, ab_id::Int)::String
    ab_id == 0 && return "none"
    rec = get(raw_data["abilities"], string(ab_id), nothing)
    rec === nothing && return "Ability-$ab_id"
    return String(rec["names"][1])
end

function _get_valid_ability_ids(sp)::Vector{Int}
    ids = Int[]
    for pair in sp["abilities"]
        v = pair[1]
        if v isa Integer && v > 0
            push!(ids, Int(v))
        end
    end
    return sort!(unique!(ids))
end

function _move_is_usable(mv)::Bool
    id = Int(mv["ID"])
    (id == 0 || id >= 848) && return false
    Int(mv["split"]) == 2 && return false
    Float64(mv["power"]) <= 15 && return false
    name = String(mv["name"])
    name == "Placeholder" && return false
    name in SELF_KO_MOVES && return false
    name in CONDITIONAL_GIMMICK_MOVES && return false
    name in VULNERABLE_CHARGE_MOVES && return false
    name in SEMI_INVULN_MOVES && return true
    desc = lowercase(String(mv["description"]))
    (occursin("recharge", desc) || occursin("rest on the next turn", desc) || occursin("can't be used twice in a row", desc)) &&
        return false
    return true
end

function _effective_move_bp(mv, ab_id::Int)::Float64
    name = String(mv["name"])
    raw_pow = Int(mv["power"])
    bp = Float64(raw_pow)

    if name in FIXED_2_HIT_MOVES
        bp *= 2.0
    elseif name in FIXED_3_HIT_MOVES
        bp *= 3.0
    elseif name in MULTI_2_5_MOVES
        bp *= (ab_id == 79 ? 5.0 : 3.1)
    elseif name == "Population Bomb"
        bp *= 6.5
    end

    if ab_id == 82 && raw_pow <= 60
        bp *= 1.5
    end
    return bp
end

struct MoveOption
    name::String
    type_idx::Int
    type_name::String
    bp::Float64
    acc::Int
    split::String
    stab::Bool
    eff_power::Float64
    ovec::Vector{Float64}
end

function _best_move_options_for_mon(
    sp,
    ab_id::Int,
    t1::Int,
    t2::Int,
    raw_data,
    type_id_map::Dict{Int, Int},
)::Vector{MoveOption}
    stats = sp["stats"]
    base_atk = Float64(stats[2])
    base_spa = Float64(stats[5])
    debil_mult = (ab_id in (54, 144, 145)) ? 0.5 : 1.0
    atk_stat = (ab_id == 37 ? base_atk * 2.0 : (ab_id == 215 ? base_atk * 1.5 : base_atk)) * debil_mult
    spa_stat = (ab_id == 138 ? base_spa * 2.0 : (ab_id == 255 ? base_spa * 1.5 : base_spa)) * debil_mult

    raw_mids = Int[]
    lvl_moves = get(sp, "levelupMoves", nothing)
    if lvl_moves !== nothing
        for entry in lvl_moves
            push!(raw_mids, Int(entry[1]))
        end
    end
    tm_table = raw_data["tmMoves"]
    tm_moves = get(sp, "tmMoves", nothing)
    if tm_moves !== nothing
        for tm_idx in tm_moves
            tm_idx == 0 && continue
            mid = get(tm_table, string(tm_idx), 0)
            mid != 0 && push!(raw_mids, Int(mid))
        end
    end
    tut_table = raw_data["tutorMoves"]
    tut_moves = get(sp, "tutorMoves", nothing)
    if tut_moves !== nothing
        for tut_idx in tut_moves
            tut_idx == 0 && continue
            mid = get(tut_table, string(tut_idx), 0)
            mid != 0 && push!(raw_mids, Int(mid))
        end
    end
    egg_moves = get(sp, "eggMoves", nothing)
    if egg_moves !== nothing
        for egg_id in egg_moves
            egg_id != 0 && push!(raw_mids, Int(egg_id))
        end
    end
    unique!(raw_mids)

    normal_idx = TYPE_INDEX["normal"]
    ice_idx = TYPE_INDEX["ice"]
    fairy_idx = TYPE_INDEX["fairy"]
    flying_idx = TYPE_INDEX["flying"]
    electric_idx = TYPE_INDEX["electric"]
    dragon_idx = TYPE_INDEX["dragon"]
    rock_idx = TYPE_INDEX["rock"]
    steel_idx = TYPE_INDEX["steel"]
    water_idx = TYPE_INDEX["water"]
    fire_idx = TYPE_INDEX["fire"]
    fighting_idx = TYPE_INDEX["fighting"]

    moves_table = raw_data["moves"]
    by_type = Dict{Int, NamedTuple{(:name, :type_idx, :type_name, :bp, :acc, :split, :stab, :eff_power), Tuple{String, Int, String, Float64, Int, String, Bool, Float64}}}()

    for mid in raw_mids
        mv = get(moves_table, string(mid), nothing)
        mv === nothing && continue
        _move_is_usable(mv) || continue

        raw_tidx = get(type_id_map, Int(mv["type"]), 0)
        raw_tidx == 0 && continue

        mtype_idx = if raw_tidx == normal_idx
            if ab_id == 135
                ice_idx
            elseif ab_id == 136
                fairy_idx
            elseif ab_id == 137
                flying_idx
            elseif ab_id == 237
                electric_idx
            else
                normal_idx
            end
        else
            raw_tidx
        end
        mtype_name = TYPE_NAMES[mtype_idx]
        ate_mult = (raw_tidx == normal_idx && ab_id in (135, 136, 137, 237)) ? 1.2 : 1.0

        bp = _effective_move_bp(mv, ab_id)
        acc_raw = Float64(mv["accuracy"])
        acc = acc_raw == 0.0 ? 100.0 : acc_raw
        acc_frac = acc / 100.0

        is_stab = (mtype_idx == t1 || mtype_idx == t2)
        stab_mult = is_stab ? (ab_id == 88 ? 2.0 : 1.5) : 1.0

        ab_mult = ate_mult
        ab_id == 208 && mtype_idx == electric_idx && (ab_mult *= 1.5)
        ab_id == 38 && mtype_idx == dragon_idx && (ab_mult *= 1.5)
        ab_id == 251 && mtype_idx == rock_idx && (ab_mult *= 1.5)
        ab_id == 162 && mtype_idx == steel_idx && (ab_mult *= 1.5)
        ab_id == 177 && mtype_idx == water_idx && (ab_mult *= 2.0)
        mv_split = Int(mv["split"])
        ab_id == 128 && mv_split == 0 && (ab_mult *= 1.25)

        mv_name = String(mv["name"])
        desc_lc = lowercase(String(mv["description"]))

        if ab_id == 243 && (occursin("slash", desc_lc) || mv_name in SHARPNESS_MOVES)
            ab_mult *= 1.5
        end
        if ab_id == 129 && (occursin("bite", desc_lc) || occursin("fang", desc_lc) || mv_name in STRONG_JAW_MOVES)
            ab_mult *= 1.5
        end
        if ab_id == 93 && (occursin("punch", desc_lc) || mv_name in IRON_FIST_MOVES)
            ab_mult *= 1.3
        end
        if ab_id == 127 && (mv_name in MEGA_LAUNCHER_MOVES)
            ab_mult *= 1.5
        end
        if ab_id == 240 && (occursin("kick", desc_lc) || mv_name in STRIKER_MOVES)
            ab_mult *= 1.3
        end
        if ab_id == 246 && (mv_name in PUNK_ROCK_MOVES)
            ab_mult *= 1.3
        end

        off_stat = mv_split == 0 ? atk_stat : spa_stat
        eff_power = off_stat * bp * acc_frac * stab_mult * ab_mult / 100.0

        prev = get(by_type, mtype_idx, nothing)
        if prev === nothing || eff_power > prev.eff_power
            by_type[mtype_idx] = (
                name = mv_name,
                type_idx = mtype_idx,
                type_name = mtype_name,
                bp = round(bp; digits = 1),
                acc = round_away(acc),
                split = mv_split == 0 ? "Phys" : "Spec",
                stab = is_stab,
                eff_power = eff_power,
            )
        end
    end

    # Sort descending by eff_power (tie-break by type_name for determinism)
    sorted_vals = sort!(collect(values(by_type)); by = v -> (-v.eff_power, v.type_name))

    n_typings = length(TYPINGS)
    base_opts = MoveOption[]
    for opt in sorted_vals
        ovec = Vector{Float64}(undef, n_typings)
        scrappy_applies = (ab_id == 83 && (opt.type_idx == normal_idx || opt.type_idx == fighting_idx))
        tinted_applies = (ab_id == 99)
        @inbounds for u in 1:n_typings
            e = EFF_MATRIX[opt.type_idx, u]
            if scrappy_applies && e == 0.0
                e = 1.0
            end
            if tinted_applies && 0.0 < e < 1.0
                e *= 2.0
            end
            ovec[u] = opt.eff_power * e
        end
        push!(base_opts, MoveOption(opt.name, opt.type_idx, opt.type_name, opt.bp, opt.acc, opt.split, opt.stab, opt.eff_power, ovec))
    end

    # Prune strictly dominated move options
    non_dom = MoveOption[]
    for opt in base_opts
        dominated = false
        for kept in non_dom
            if all(u -> kept.ovec[u] >= opt.ovec[u], 1:n_typings)
                dominated = true
                break
            end
        end
        if !dominated
            push!(non_dom, opt)
        end
    end
    return non_dom
end

function _eval_move_subset(
    chosen::AbstractVector{MoveOption},
    threat_vec::Vector{Float64},
    def_weight::Float64,
    hard_thresh::Int,
)
    isempty(chosen) && return (obj = -1.0e6, matchups = Float64[])
    n = length(TYPINGS)
    total = 0.0
    matchups = Vector{Float64}(undef, n)
    ht = Float64(hard_thresh)

    @inbounds for u in 1:n
        best_off = 0.0
        for opt in chosen
            val = opt.ovec[u]
            if val > best_off
                best_off = val
            end
        end
        m = best_off - def_weight * threat_vec[u]
        capped = m > 250.0 ? 250.0 : m
        beat_bonus = m >= ht ? 150.0 : 0.0
        total += capped + beat_bonus
        matchups[u] = m
    end
    return (obj = total, matchups = matchups)
end

function _select_best_moves(
    options::Vector{MoveOption},
    threat_vec::Vector{Float64},
    num_moves::Int,
    def_weight::Float64,
    hard_thresh::Int,
)
    n_opts = length(options)
    n_opts == 0 && return (chosen = MoveOption[], obj = -1.0e6, matchups = Float64[])
    k = min(num_moves, n_opts)
    if k == n_opts
        ev = _eval_move_subset(options, threat_vec, def_weight, hard_thresh)
        return (chosen = options, obj = ev.obj, matchups = ev.matchups)
    end

    chosen_idx = Int[]
    for _step in 1:k
        best_idx = 0
        best_obj = -1.0e9
        for cand in 1:n_opts
            cand in chosen_idx && continue
            trial = [options[i] for i in chosen_idx]
            push!(trial, options[cand])
            ev = _eval_move_subset(trial, threat_vec, def_weight, hard_thresh)
            if ev.obj > best_obj
                best_obj = ev.obj
                best_idx = cand
            end
        end
        push!(chosen_idx, best_idx)
    end

    current_eval = _eval_move_subset([options[i] for i in chosen_idx], threat_vec, def_weight, hard_thresh)
    improved = true
    while improved
        improved = false
        for pos in 1:k
            for cand in 1:n_opts
                cand in chosen_idx && continue
                trial_idx = copy(chosen_idx)
                trial_idx[pos] = cand
                ev = _eval_move_subset([options[i] for i in trial_idx], threat_vec, def_weight, hard_thresh)
                if ev.obj > current_eval.obj + 1e-6
                    chosen_idx = trial_idx
                    current_eval = ev
                    improved = true
                    break
                end
            end
            improved && break
        end
    end

    return (chosen = [options[i] for i in chosen_idx], obj = current_eval.obj, matchups = current_eval.matchups)
end

struct AceCandidate
    ace_id::String
    id::Int
    name::String
    key::String
    tp::Typing
    is_mega::Int
    bst::Int
    stats::Dict{String, Int}
    ability_id::Int
    ability::String
    def_tag::String
    moves::Vector{Dict{String, Any}}
    ace_score::Int
    raw_score::Float64
    typings_beaten::Int
    hard_count::Int
    hard_mask::BitVector
    matchups::Vector{Float64}
end

struct SupportProfile
    sup_id::String
    tp::Typing
    def_ability::String
    requires_mega::Int
    adv_vec::Vector{Int}
    mons::Vector{Dict{String, Any}}
end

function _prepare_ace_and_support_data(;
    data_path::AbstractString,
    ace_style::AbstractString,
    ace::AbstractString,
    ace_moves::Int,
    eff_def_weight::Float64,
    eff_hard_thresh::Int,
    eff_min_speed::Int,
    min_ace_bst::Int,
    min_support_bst::Int,
    allow_legendaries::Bool,
    allow_megas::Bool,
    cap::Int,
)
    t0 = time()
    isfile(data_path) || error("data.json not found at '$data_path'")
    raw_data = JSON.parsefile(data_path)
    t_load = round(time() - t0; digits = 3)

    type_id_map = Dict{Int, Int}()
    for (k, v) in raw_data["types"]
        tname = lowercase(String(v["name"]))
        tidx = get(TYPE_INDEX, tname, 0)
        tidx != 0 && (type_id_map[parse(Int, String(k))] = tidx)
    end

    obtainable_ids = cap >= 0 ? compute_obtainable_set(raw_data, cap) : Set{Int}()

    t1_start = time()
    pin_lc = lowercase(strip(ace))
    seen_sigs = Set{String}()
    seen_pin_sigs = Set{String}()
    eligible_mons = Any[]
    pinned_exact = Any[]
    pinned_name = Any[]

    for (_sid_str, sp) in raw_data["species"]
        sid = Int(sp["ID"])
        key = String(get(sp, "key", sp["name"]))
        _is_excluded_key(key) && continue

        evos = get(sp, "evolutions", Any[])
        has_standard_evo = any(ev -> Int(ev[1]) != 254, evos)
        is_mega = occursin("-Mega", key) || occursin("-Primal", key)
        is_leg = Int(sp["dexID"]) in LEGENDARY_DEX_IDS

        stats = sp["stats"]
        hp = Int(stats[1])
        atk = Int(stats[2])
        def = Int(stats[3])
        spe = Int(stats[4])
        spa = Int(stats[5])
        spd = Int(stats[6])
        bst = hp + atk + def + spa + spd + spe

        type_list = sp["type"]
        raw_t1_idx = get(type_id_map, Int(type_list[1]), 0)
        raw_t2_idx = length(type_list) > 1 ? get(type_id_map, Int(type_list[2]), 0) : -1
        (raw_t1_idx == 0 || raw_t2_idx == 0) && continue
        raw_t1 = TYPE_NAMES[raw_t1_idx]
        raw_t2 = raw_t2_idx == -1 ? "none" : TYPE_NAMES[raw_t2_idx]

        # Skip unused typings cleanly
        i1 = TYPE_INDEX[raw_t1]
        pair = if raw_t2 == "none" || raw_t1 == raw_t2
            (i1, i1)
        else
            i2 = TYPE_INDEX[raw_t2]
            i1 <= i2 ? (i1, i2) : (i2, i1)
        end
        tp = get(TYPING_BY_PAIR, pair, nothing)
        tp === nothing && continue

        ab_ids = _get_valid_ability_ids(sp)
        name = String(sp["name"])
        sig = "$name|$(tp.key)|$hp,$atk,$def,$spe,$spa,$spd|$(join(ab_ids, ','))"

        mon_rec = (
            id = sid,
            name = name,
            key = key,
            dex_id = Int(sp["dexID"]),
            tp = tp,
            hp = hp, atk = atk, def = def, spe = spe, spa = spa, spd = spd, bst = bst,
            is_mega = is_mega,
            is_legendary = is_leg,
            ab_ids = ab_ids,
            sp = sp,
        )

        if !isempty(pin_lc)
            if lowercase(key) == pin_lc
                if !(sig in seen_pin_sigs)
                    push!(seen_pin_sigs, sig)
                    push!(pinned_exact, mon_rec)
                end
            elseif lowercase(name) == pin_lc && !(is_mega && !allow_megas)
                if !(sig in seen_pin_sigs)
                    push!(seen_pin_sigs, sig)
                    push!(pinned_name, mon_rec)
                end
            end
        end

        has_standard_evo && continue
        is_mega && !allow_megas && continue
        is_leg && !allow_legendaries && continue
        cap >= 0 && !(sid in obtainable_ids) && continue
        sig in seen_sigs && continue
        push!(seen_sigs, sig)
        push!(eligible_mons, mon_rec)
    end
    t_filter = round(time() - t1_start; digits = 3)

    pinned_candidates = isempty(pinned_exact) ? pinned_name : pinned_exact
    !isempty(pin_lc) && isempty(pinned_candidates) && error("No Pokemon found matching --ace '$ace'")

    t2_start = time()
    ace_pool = if !isempty(pin_lc)
        pinned_candidates
    else
        [m for m in eligible_mons if m.bst >= min_ace_bst && m.spe >= eff_min_speed]
    end
    isempty(ace_pool) && error("No eligible Ace candidates match the current filters (--min-ace-bst / --min-ace-speed / --cap).")

    scored_aces = AceCandidate[]
    for mon in ace_pool
        rel_bulk = max(0.4, sqrt(mon.hp * (mon.def + mon.spd) / 2.0) / 100.0)
        best_cand = nothing

        for ab_id in mon.ab_ids
            ab_tag = get(DEF_ABILITY_TAGS, ab_id, "none")
            threat_vec = build_opp_threat_vec(mon.tp.t1, mon.tp.t2, ab_tag, rel_bulk)
            move_opts = _best_move_options_for_mon(mon.sp, ab_id, mon.tp.t1, mon.tp.t2, raw_data, type_id_map)
            sel = _select_best_moves(move_opts, threat_vec, ace_moves, eff_def_weight, eff_hard_thresh)

            stat_bonus = ace_style == "sweeper" ? Float64(mon.spe) * 20.0 : Float64(mon.bst) * 5.0
            raw_score = sel.obj + stat_bonus
            int_score = round_away(raw_score / 100.0)

            ht = Float64(eff_hard_thresh)
            hard_mask = BitVector(m < ht for m in sel.matchups)
            hard_count = count(hard_mask)
            beaten = length(TYPINGS) - hard_count

            cand = AceCandidate(
                "$(mon.id)_$(_sanitize_id(mon.key))_$(ab_id)",
                mon.id,
                mon.name,
                mon.key,
                mon.tp,
                mon.is_mega ? 1 : 0,
                mon.bst,
                Dict("hp" => mon.hp, "atk" => mon.atk, "def" => mon.def, "spa" => mon.spa, "spd" => mon.spd, "spe" => mon.spe),
                ab_id,
                _ability_display_name(raw_data, ab_id),
                ab_tag,
                [Dict{String, Any}("name" => m.name, "type" => m.type_name, "split" => m.split, "bp" => m.bp, "acc" => m.acc, "stab" => m.stab) for m in sel.chosen],
                int_score,
                round(raw_score; digits = 1),
                beaten,
                hard_count,
                hard_mask,
                sel.matchups,
            )

            if best_cand === nothing || raw_score > best_cand.raw_score
                best_cand = cand
            end
        end

        best_cand !== nothing && push!(scored_aces, best_cand)
    end

    sort!(scored_aces; by = a -> (-a.raw_score, a.key))
    t_ace_score = round(time() - t2_start; digits = 3)

    # Support profiles
    t3_start = time()
    support_pool = [m for m in eligible_mons if m.bst >= min_support_bst]
    profile_groups = Dict{String, Tuple{Typing, String, Vector{Dict{String, Any}}}}()

    for mon in support_pool
        base_def_vec = build_def_eff_against_mon(mon.tp.t1, mon.tp.t2, "none")
        tags_for_mon = String["none"]
        for ab_id in mon.ab_ids
            tag = get(DEF_ABILITY_TAGS, ab_id, "none")
            if tag != "none" && !(tag in tags_for_mon)
                modded_vec = build_def_eff_against_mon(mon.tp.t1, mon.tp.t2, tag)
                if any(atk -> modded_vec[atk] < base_def_vec[atk], 1:18)
                    push!(tags_for_mon, tag)
                end
            end
        end

        mon_entry = Dict{String, Any}(
            "name" => mon.name,
            "key" => mon.key,
            "bst" => mon.bst,
            "is_mega" => mon.is_mega,
            "typing" => mon.tp.key,
            "abilities" => [_ability_display_name(raw_data, id) for id in mon.ab_ids],
        )

        for tag in tags_for_mon
            sup_id = "$(TYPE_NAMES[mon.tp.t1])_$(TYPE_NAMES[mon.tp.t2])_$(tag)"
            if !haskey(profile_groups, sup_id)
                profile_groups[sup_id] = (mon.tp, tag, [mon_entry])
            else
                push!(profile_groups[sup_id][3], mon_entry)
            end
        end
    end

    support_profiles = SupportProfile[]
    for (sup_id, (tp, tag, mons)) in profile_groups
        sort!(mons; by = m -> (-m["bst"], m["key"]))
        req_mega = all(m -> m["is_mega"], mons) ? 1 : 0
        adv_vec = calc_sup_adv_vec(tp.t1, tp.t2, tag)
        push!(support_profiles, SupportProfile(sup_id, tp, tag, req_mega, adv_vec, mons))
    end
    sort!(support_profiles; by = s -> s.sup_id)
    t_build_sup = round(time() - t3_start; digits = 3)

    return (
        ranked_aces = scored_aces,
        support_profiles = support_profiles,
        timings = (
            load_json_sec = t_load,
            filter_species_sec = t_filter,
            ace_prescore_sec = t_ace_score,
            build_supports_sec = t_build_sup,
        ),
    )
end

function _format_ace_team_report(
    a::AceCandidate,
    sup_indices::Vector{Int},
    support_profiles::Vector{SupportProfile},
    support_floor::Int,
    w_ace::Int,
    w_hard::Int,
    w_sup::Int,
    include_matchups::Bool,
)
    sorted_sup_idx = sort(sup_indices; by = idx -> support_profiles[idx].sup_id)
    sups = [support_profiles[idx] for idx in sorted_sup_idx]

    sup_sum_above = 0
    hard_sum_above = 0
    min_sup_adv = typemax(Int)
    min_hard_adv = typemax(Int)
    hard_matchup_rows = Dict{String, Any}[]
    covered_hard = Dict{String, Int}(s.sup_id => 0 for s in sups)

    for u in TYPINGS
        best_adv = typemin(Int)
        best_s = sups[1]
        for s in sups
            adv = s.adv_vec[u.idx]
            if adv > best_adv
                best_adv = adv
                best_s = s
            end
        end
        best_adv < min_sup_adv && (min_sup_adv = best_adv)
        sup_sum_above += (best_adv - support_floor)

        if a.hard_mask[u.idx]
            best_adv < min_hard_adv && (min_hard_adv = best_adv)
            hard_sum_above += (best_adv - support_floor)
            covered_hard[best_s.sup_id] += 1

            if include_matchups
                push!(hard_matchup_rows, Dict{String, Any}(
                    "opponent_typing" => u.key,
                    "ace_score" => round(a.matchups[u.idx]; digits = 1),
                    "covered_by" => best_s.tp.key,
                    "ability" => best_s.def_ability,
                    "sup_adv" => best_adv,
                    "sup_mult" => round(best_adv / 8.0; digits = 3),
                ))
            end
        end
    end

    recomputed_obj = w_ace * a.ace_score + w_hard * hard_sum_above + w_sup * sup_sum_above

    sup_rows = Dict{String, Any}[]
    for s in sups
        matching = [m for m in s.mons if !(a.is_mega == 1 && m["is_mega"])]
        top_mons = join(["$(m["key"]) ($(m["bst"]))" for m in first(matching, 5)], ", ")
        push!(sup_rows, Dict{String, Any}(
            "typing" => s.tp.key,
            "def_ability" => s.def_ability,
            "hard_covered" => covered_hard[s.sup_id],
            "top_pokemon" => top_mons,
        ))
    end

    return Dict{String, Any}(
        "total_score" => recomputed_obj,
        "ace_score" => a.ace_score,
        "hard_adv_above_floor" => hard_sum_above,
        "sup_adv_above_floor" => sup_sum_above,
        "ace" => Dict{String, Any}(
            "name" => a.key,
            "typing" => a.tp.key,
            "ability" => a.ability,
            "bst" => a.bst,
            "stats" => a.stats,
            "moves" => ["$(m["name"]) ($(m["type"]), $(m["split"]), $(m["bp"])bp, $(m["acc"])%acc)" for m in a.moves],
            "typings_beaten" => "$(a.typings_beaten)/166",
            "hard_matchup_count" => a.hard_count,
        ),
        "supports" => sup_rows,
        "support_summary" => Dict{String, Any}(
            "min_support_adv" => min_sup_adv,
            "min_support_mult" => round(min_sup_adv / 8.0; digits = 3),
            "min_hard_adv" => a.hard_count > 0 ? min_hard_adv : nothing,
            "min_hard_mult" => a.hard_count > 0 ? round(min_hard_adv / 8.0; digits = 3) : nothing,
        ),
        "hard_matchups" => include_matchups ? hard_matchup_rows : Any[],
    )
end

function _build_ace_milp(
    top_aces::Vector{AceCandidate},
    support_profiles::Vector{SupportProfile},
    sup_targets::Vector{CompressedThreshold},
    hard_targets::Vector{Tuple{Int, CompressedThreshold}},
    hard_aces_by_typing::Vector{Vector{Int}},
    support_count::Int,
    support_floor::Int,
    eff_hard_floor::Int,
    allow_megas::Bool,
    distinct_typings::Bool,
    w_ace::Int,
    w_hard::Int,
    w_sup::Int;
    count_mode::Bool,
    target_total_score::Int = 0,
    target_ace_score::Int = 0,
    time_limit::Real = 60.0,
)
    n_aces = length(top_aces)
    n_sups = length(support_profiles)
    n_typings = length(TYPINGS)

    m = new_scip_model(; time_limit = time_limit, silent = true)
    @variable(m, is_ace[1:n_aces], Bin)
    @variable(m, in_support[1:n_sups], Bin)
    @variable(m, s_reach[1:length(sup_targets)], Bin)
    @variable(m, h_reach[1:length(hard_targets)], Bin)

    @constraint(m, sum(is_ace[a] for a in 1:n_aces) == 1)
    @constraint(m, sum(in_support[s] for s in 1:n_sups) == support_count)

    if distinct_typings
        aces_by_tp = [Int[] for _ in 1:n_typings]
        sups_by_tp = [Int[] for _ in 1:n_typings]
        for (a, cand) in enumerate(top_aces)
            push!(aces_by_tp[cand.tp.idx], a)
        end
        for (s, prof) in enumerate(support_profiles)
            push!(sups_by_tp[prof.tp.idx], s)
        end
        for u in 1:n_typings
            if !isempty(aces_by_tp[u]) || !isempty(sups_by_tp[u])
                @constraint(
                    m,
                    sum(is_ace[a] for a in aces_by_tp[u]; init = 0) +
                    sum(in_support[s] for s in sups_by_tp[u]; init = 0) <= 1
                )
            end
        end
    end

    if allow_megas
        mega_aces = [a for (a, c) in enumerate(top_aces) if c.is_mega == 1]
        mega_sups = [s for (s, p) in enumerate(support_profiles) if p.requires_mega == 1]
        if !isempty(mega_aces) || !isempty(mega_sups)
            @constraint(
                m,
                sum(is_ace[a] for a in mega_aces; init = 0) +
                sum(in_support[s] for s in mega_sups; init = 0) <= 1
            )
        end
    end

    # Fainting insurance: support_count Supports alone cover all 166 typings
    for u in 1:n_typings
        ctrs = [s for s in 1:n_sups if support_profiles[s].adv_vec[u] >= support_floor]
        @constraint(m, sum(in_support[s] for s in ctrs; init = 0) >= 1)
    end

    # Optional stricter floor on Ace's hard matchups
    if eff_hard_floor > support_floor
        for u in 1:n_typings
            isempty(hard_aces_by_typing[u]) && continue
            ctrs = [s for s in 1:n_sups if support_profiles[s].adv_vec[u] >= eff_hard_floor]
            @constraint(
                m,
                sum(in_support[s] for s in ctrs; init = 0) >=
                sum(is_ace[a] for a in hard_aces_by_typing[u])
            )
        end
    end

    for (k, th) in enumerate(sup_targets)
        ctr_sum = sum(in_support[s] for s in th.counters)
        @constraint(m, s_reach[k] <= ctr_sum)
        if count_mode
            @constraint(m, ctr_sum <= support_count * s_reach[k])
        end
    end

    for (h_idx, (s_idx, th)) in enumerate(hard_targets)
        u = th.target_idx
        hard_ace_sum = sum(is_ace[a] for a in hard_aces_by_typing[u])
        @constraint(m, h_reach[h_idx] <= s_reach[s_idx])
        @constraint(m, h_reach[h_idx] <= hard_ace_sum)
        if count_mode
            @constraint(m, h_reach[h_idx] >= s_reach[s_idx] + hard_ace_sum - 1)
        end
    end

    ace_score_expr = sum(top_aces[a].ace_score * is_ace[a] for a in 1:n_aces)
    total_score_expr = (
        w_ace * ace_score_expr +
        w_hard * sum(th.step * h_reach[h_idx] for (h_idx, (_s_idx, th)) in enumerate(hard_targets); init = 0) +
        w_sup * sum(th.step * s_reach[k] for (k, th) in enumerate(sup_targets); init = 0)
    )

    if count_mode
        @constraint(m, total_score_expr >= target_total_score)
        @constraint(m, ace_score_expr >= target_ace_score)
    else
        @objective(m, Max, total_score_expr)
    end

    return m, is_ace, in_support
end

function solve_ace(;
    data::AbstractString = default_data_path(),
    ace_style::AbstractString = "sweeper",
    ace::AbstractString = "",
    list_aces::Int = 0,
    ace_moves::Int = 4,
    def_weight::Union{Float64, Nothing} = nothing,
    hard_thresh::Union{Int, Nothing} = nothing,
    min_ace_speed::Union{Int, Nothing} = nothing,
    min_ace_bst::Int = 500,
    min_support_bst::Int = 480,
    top_aces::Int = 30,
    support_count::Int = 5,
    support_floor::Int = 8,
    hard_support_floor::Union{Int, Nothing} = nothing,
    allow_legendaries::Bool = false,
    allow_megas::Bool = false,
    cap::Int = -1,
    w_ace::Int = 20,
    w_hard::Int = 10,
    w_sup::Int = 1,
    time_limit::Real = 60.0,
    all::Bool = false,
    max_solutions::Int = 100,
    score_slack::Int = 0,
    ace_slack::Int = 0,
    with_matchups::Bool = false,
)
    (ace_style == "sweeper" || ace_style == "balanced") || error("--ace-style must be 'sweeper' or 'balanced'")
    1 <= ace_moves <= 4 || error("--ace-moves must be between 1 and 4")
    1 <= support_count <= 10 || error("--support-count must be between 1 and 10")
    (max_solutions == -1 || max_solutions >= 1) || error("--max-solutions must be >= 1 or -1 for unlimited")
    (score_slack >= 0 && ace_slack >= 0) || error("slack options must be >= 0")

    eff_def_weight = def_weight !== nothing && def_weight >= 0.0 ? def_weight : (ace_style == "sweeper" ? 0.25 : 1.0)
    eff_hard_thresh = hard_thresh !== nothing ? hard_thresh : (ace_style == "sweeper" ? 100 : 25)
    eff_min_speed = min_ace_speed !== nothing && min_ace_speed >= 0 ? min_ace_speed : (ace_style == "sweeper" ? 100 : 0)
    eff_hard_floor = hard_support_floor !== nothing ? max(support_floor, hard_support_floor) : support_floor

    t_total_start = time()
    prep = _prepare_ace_and_support_data(;
        data_path = data,
        ace_style = ace_style,
        ace = ace,
        ace_moves = ace_moves,
        eff_def_weight = eff_def_weight,
        eff_hard_thresh = eff_hard_thresh,
        eff_min_speed = eff_min_speed,
        min_ace_bst = min_ace_bst,
        min_support_bst = min_support_bst,
        allow_legendaries = allow_legendaries,
        allow_megas = allow_megas,
        cap = cap,
    )

    ranked_aces = prep.ranked_aces
    if list_aces > 0
        shown = first(ranked_aces, min(list_aces, length(ranked_aces)))
        return Dict{String, Any}(
            "timings" => Dict{String, Any}(
                "load_json_sec" => prep.timings.load_json_sec,
                "filter_species_sec" => prep.timings.filter_species_sec,
                "ace_prescore_sec" => prep.timings.ace_prescore_sec,
            ),
            "total_evaluated" => length(ranked_aces),
            "aces" => [
                Dict{String, Any}(
                    "name" => a.key,
                    "typing" => a.tp.key,
                    "ability" => a.ability,
                    "bst" => a.bst,
                    "spe" => a.stats["spe"],
                    "ace_score" => a.ace_score,
                    "typings_beaten" => "$(a.typings_beaten)/166",
                    "hard_matchups" => a.hard_count,
                    "moves" => join(["$(m["name"]) ($(m["type"]), $(m["bp"])bp)" for m in a.moves], ", "),
                )
                for a in shown
            ],
        )
    end

    support_profiles = prep.support_profiles
    length(support_profiles) >= support_count ||
        error("Only $(length(support_profiles)) support profiles found, fewer than --support-count $support_count.")

    pin_lc = strip(ace)
    top_ace_cands = !isempty(pin_lc) ? [ranked_aces[1]] : first(ranked_aces, min(top_aces, length(ranked_aces)))

    n_sups = length(support_profiles)
    n_typings = length(TYPINGS)
    sup_adv_mat = Matrix{Int}(undef, n_sups, n_typings)
    for (s, prof) in enumerate(support_profiles)
        sup_adv_mat[s, :] = prof.adv_vec
    end

    sup_targets = build_compressed_thresholds(sup_adv_mat, fill(support_floor, n_typings); min_counters = 1)
    hard_aces_by_typing = [[a for (a, c) in enumerate(top_ace_cands) if c.hard_mask[u]] for u in 1:n_typings]
    hard_targets = Tuple{Int, CompressedThreshold}[
        (k, th) for (k, th) in enumerate(sup_targets) if !isempty(hard_aces_by_typing[th.target_idx])
    ]

    # Phase 1: Optimize
    t_opt_start = time()
    m_opt, is_ace_opt, in_sup_opt = _build_ace_milp(
        top_ace_cands, support_profiles, sup_targets, hard_targets, hard_aces_by_typing,
        support_count, support_floor, eff_hard_floor, allow_megas, true,
        w_ace, w_hard, w_sup;
        count_mode = false, time_limit = time_limit,
    )
    JuMP.optimize!(m_opt)
    t_scip_opt = round(time() - t_opt_start; digits = 3)
    opt_status = _term_status_string(JuMP.termination_status(m_opt))

    if !JuMP.has_values(m_opt)
        return Dict{String, Any}(
            "status" => opt_status,
            "note" => "Model infeasible or no solution found. Try lowering --support-floor (e.g. --support-floor 4 or 0), lowering --min-support-bst, or passing --allow-megas.",
            "timings" => Dict{String, Any}(
                "load_json_sec" => prep.timings.load_json_sec,
                "filter_species_sec" => prep.timings.filter_species_sec,
                "ace_prescore_sec" => prep.timings.ace_prescore_sec,
                "build_supports_sec" => prep.timings.build_supports_sec,
                "scip_opt_sec" => t_scip_opt,
                "total_sec" => round(time() - t_total_start; digits = 3),
            ),
            "ace_candidates_count" => length(top_ace_cands),
            "support_profiles_count" => length(support_profiles),
        )
    end

    opt_ace_idx = findfirst(a -> round_away(JuMP.value(is_ace_opt[a])) == 1, 1:length(top_ace_cands))
    opt_sup_idx = [s for s in 1:n_sups if round_away(JuMP.value(in_sup_opt[s])) == 1]

    opt_report = _format_ace_team_report(
        top_ace_cands[opt_ace_idx], opt_sup_idx, support_profiles,
        support_floor, w_ace, w_hard, w_sup, true,
    )
    obj_int = round_away(JuMP.objective_value(m_opt))
    @assert obj_int == opt_report["total_score"] "Internal mismatch: SCIP objective ($obj_int) != recomputed score ($(opt_report["total_score"]))"

    if !all
        return merge(
            Dict{String, Any}(
                "status" => opt_status,
                "timings" => Dict{String, Any}(
                    "load_json_sec" => prep.timings.load_json_sec,
                    "filter_species_sec" => prep.timings.filter_species_sec,
                    "ace_prescore_sec" => prep.timings.ace_prescore_sec,
                    "build_supports_sec" => prep.timings.build_supports_sec,
                    "scip_opt_sec" => t_scip_opt,
                    "total_sec" => round(time() - t_total_start; digits = 3),
                ),
            ),
            opt_report,
        )
    end

    # Phase 2: Count mode
    target_total = opt_report["total_score"] - score_slack
    target_ace = opt_report["ace_score"] - ace_slack

    t_cnt_start = time()
    m_cnt, is_ace_cnt, in_sup_cnt = _build_ace_milp(
        top_ace_cands, support_profiles, sup_targets, hard_targets, hard_aces_by_typing,
        support_count, support_floor, eff_hard_floor, allow_megas, true,
        w_ace, w_hard, w_sup;
        count_mode = true,
        target_total_score = target_total,
        target_ace_score = target_ace,
        time_limit = time_limit,
    )
    n_aces = length(top_ace_cands)
    tracked = vcat(is_ace_cnt, in_sup_cnt)
    cnt_res = count_solutions!(m_cnt, tracked; time_limit = time_limit, max_solutions = max_solutions)
    t_scip_count = round(time() - t_cnt_start; digits = 3)

    has_slack = score_slack > 0 || ace_slack > 0
    final_status = if opt_status != "optimal solution found"
        "enumerated from non-optimal Phase 1 ($opt_status)"
    elseif cnt_res.hit_sol_limit
        "truncated (solution limit reached)"
    elseif cnt_res.hit_time_limit
        "truncated (time limit reached)"
    elseif cnt_res.hit_other_interrupt
        "truncated (interrupted)"
    elseif has_slack
        "all matching teams found"
    else
        "all optimal teams found"
    end

    teams_out = Dict{String, Any}[]
    for sol in cnt_res.solutions
        ace_pos = findfirst(k -> k <= n_aces, sol)
        ace_pos === nothing && continue
        ace_i = sol[ace_pos]
        sup_is = [k - n_aces for k in sol if k > n_aces]
        push!(teams_out, _format_ace_team_report(
            top_ace_cands[ace_i], sup_is, support_profiles,
            support_floor, w_ace, w_hard, w_sup, with_matchups,
        ))
    end

    return Dict{String, Any}(
        "status" => final_status,
        "truncated" => cnt_res.hit_sol_limit || cnt_res.hit_time_limit || cnt_res.hit_other_interrupt,
        "count" => length(teams_out),
        "optimal_total_score" => opt_report["total_score"],
        "optimal_ace_score" => opt_report["ace_score"],
        "timings" => Dict{String, Any}(
            "load_json_sec" => prep.timings.load_json_sec,
            "filter_species_sec" => prep.timings.filter_species_sec,
            "ace_prescore_sec" => prep.timings.ace_prescore_sec,
            "build_supports_sec" => prep.timings.build_supports_sec,
            "scip_opt_sec" => t_scip_opt,
            "scip_count_sec" => t_scip_count,
            "total_sec" => round(time() - t_total_start; digits = 3),
        ),
        "teams" => teams_out,
    )
end

list_aces(n::Int; kwargs...) = solve_ace(; list_aces = n, kwargs...)
