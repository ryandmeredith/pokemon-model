struct EnemyMon
    name::String
    t1::Int
    t2::Int
    moves::NTuple{4, Int}
end

function _parse_type_or_none(s::AbstractString)::Int
    s == "none" && return 0
    idx = get(TYPE_INDEX, s, -1)
    idx == -1 && error("Invalid type or 'none': '$s'")
    return idx
end

function parse_enemies(path::AbstractString)::Vector{EnemyMon}
    isfile(path) || error("Enemy file not found: '$path'")
    enemies = EnemyMon[]
    seen_names = Set{String}()

    for (lineno, raw_line) in enumerate(eachline(path))
        before_comment = first(split(raw_line, '#'; limit = 2))
        trimmed = strip(before_comment)
        isempty(trimmed) && continue

        cols = split(trimmed)
        length(cols) == 7 || error("$path:$lineno: expected 7 columns (name type1 type2 move1..move4), got $(length(cols))")

        name = String(cols[1])
        name in seen_names && error("$path:$lineno: duplicate enemy name '$name'")
        push!(seen_names, name)

        t1 = get(TYPE_INDEX, cols[2], 0)
        t1 == 0 && error("$path:$lineno: invalid type1 '$(cols[2])'")
        t2 = _parse_type_or_none(cols[3])
        m1 = _parse_type_or_none(cols[4])
        m2 = _parse_type_or_none(cols[5])
        m3 = _parse_type_or_none(cols[6])
        m4 = _parse_type_or_none(cols[7])

        push!(enemies, EnemyMon(name, t1, t2, (m1, m2, m3, m4)))
    end

    isempty(enemies) && error("$path: enemy file contains no Pokemon entries")
    return enemies
end

function build_enemy_adv_matrix(enemies::Vector{EnemyMon})::Matrix{Int}
    n_t = length(TYPINGS)
    n_e = length(enemies)
    adv = Matrix{Int}(undef, n_t, n_e)

    for (ei, e) in enumerate(enemies)
        for tp in TYPINGS
            our_eff = max(type_eff(tp.t1, e.t1, e.t2), type_eff(tp.t2, e.t1, e.t2))
            our_dmg = 12.0 * our_eff

            enemy_dmg = 0.0
            for m in e.moves
                m == 0 && continue
                mult = (m == e.t1 || m == e.t2) ? 12.0 : 8.0
                dmg = mult * EFF_MATRIX[m, tp.idx]
                if dmg > enemy_dmg
                    enemy_dmg = dmg
                end
            end

            adv[tp.idx, ei] = round_away(our_dmg - enemy_dmg)
        end
    end
    return adv
end

function _evaluate_enemy_team(
    team_indices::Vector{Int},
    enemies::Vector{EnemyMon},
    adv::Matrix{Int},
    has_backups::Bool,
)
    team_keys = sort!([TYPINGS[i].key for i in team_indices])
    matchups = Vector{Dict{String, Any}}(undef, length(enemies))

    for (ei, e) in enumerate(enemies)
        ranked = [(typing = TYPINGS[ti].key, adv = adv[ti, ei]) for ti in team_indices]
        sort!(ranked; by = r -> (-r.adv, r.typing))
        p = ranked[1]
        if has_backups
            b = ranked[2]
            matchups[ei] = Dict{String, Any}(
                "enemy" => e.name,
                "primary" => p.typing,
                "primary_adv" => p.adv,
                "primary_mult" => round(p.adv / 8.0; digits = 3),
                "backup" => b.typing,
                "backup_adv" => b.adv,
                "backup_mult" => round(b.adv / 8.0; digits = 3),
            )
        else
            matchups[ei] = Dict{String, Any}(
                "enemy" => e.name,
                "primary" => p.typing,
                "primary_adv" => p.adv,
                "primary_mult" => round(p.adv / 8.0; digits = 3),
            )
        end
    end

    min_adv = minimum(m["primary_adv"] for m in matchups)
    total_primary = sum(m["primary_adv"] for m in matchups)
    res = Dict{String, Any}(
        "team_size" => length(team_indices),
        "min_advantage" => min_adv,
        "min_advantage_mult" => round(min_adv / 8.0; digits = 3),
        "total_primary_advantage" => total_primary,
        "total_primary_mult" => round(total_primary / 8.0; digits = 3),
        "team" => team_keys,
        "matchups" => matchups,
    )
    if has_backups
        total_backup = sum(m["backup_adv"] for m in matchups)
        res["total_backup_advantage"] = total_backup
        res["total_backup_mult"] = round(total_backup / 8.0; digits = 3)
    end
    return res
end

function solve_enemy(
    enemy_file::AbstractString;
    max_team_size::Int = 6,
    no_backups::Bool = false,
    min_advantage::Int = -48,
    time_limit::Real = 30.0,
    all::Bool = false,
    with_matchups::Bool = false,
    max_solutions::Int = 1000,
    min_adv_slack::Int = 0,
    primary_slack::Int = 0,
    backup_slack::Int = 0,
    team_size_slack::Int = 0,
)
    max_team_size >= 1 && max_team_size <= length(TYPINGS) || error("max_team_size must be in 1..$(length(TYPINGS))")
    (max_solutions == -1 || max_solutions >= 1) || error("--max-solutions must be >= 1 or -1 for unlimited")
    (min_adv_slack >= 0 && primary_slack >= 0 && backup_slack >= 0 && team_size_slack >= 0) ||
        error("slack options must be >= 0")

    enemies = parse_enemies(enemy_file)
    n_t = length(TYPINGS)
    n_e = length(enemies)
    adv = build_enemy_adv_matrix(enemies)

    has_backups = !no_backups && max_team_size >= 2
    min_team_size = has_backups ? 2 : 1

    min_possible_adv = [minimum(@view adv[:, e]) for e in 1:n_e]
    p_targets = build_compressed_thresholds(adv, min_possible_adv; min_counters = 1)
    b_targets = has_backups ? build_compressed_thresholds(adv, min_possible_adv; min_counters = 2) : CompressedThreshold[]

    p_by_enemy = [Int[] for _ in 1:n_e]
    for (k, th) in enumerate(p_targets)
        push!(p_by_enemy[th.target_idx], k)
    end
    b_by_enemy = [Int[] for _ in 1:n_e]
    for (k, th) in enumerate(b_targets)
        push!(b_by_enemy[th.target_idx], k)
    end

    adv_span = 96
    w_size = 1
    w_backup = has_backups ? max_team_size + 1 : 0
    w_primary = w_backup * adv_span * n_e + max_team_size + 1
    w_min = (w_primary + w_backup) * adv_span * n_e + max_team_size + 1

    # Phase 1: Optimize
    t_start = time()
    m_opt = new_scip_model(; time_limit = time_limit, silent = true)
    @variable(m_opt, in_team[1:n_t], Bin)
    @variable(m_opt, p_reach[1:length(p_targets)], Bin)
    @variable(m_opt, b_reach[1:length(b_targets)], Bin)
    @variable(m_opt, -48 <= min_adv <= 48, Int)

    @constraint(m_opt, sum(in_team[i] for i in 1:n_t) <= max_team_size)
    @constraint(m_opt, sum(in_team[i] for i in 1:n_t) >= min_team_size)
    @constraint(m_opt, min_adv >= min_advantage)

    for (k, th) in enumerate(p_targets)
        @constraint(m_opt, p_reach[k] <= sum(in_team[t] for t in th.counters))
    end
    for (k, th) in enumerate(b_targets)
        @constraint(m_opt, 2 * b_reach[k] <= sum(in_team[t] for t in th.counters))
    end

    primary_expr = [min_possible_adv[e] + sum(p_targets[k].step * p_reach[k] for k in p_by_enemy[e]; init = 0) for e in 1:n_e]
    for e in 1:n_e
        @constraint(m_opt, min_adv <= primary_expr[e])
    end

    backup_sum_expr = has_backups ?
        sum(min_possible_adv[e] + sum(b_targets[k].step * b_reach[k] for k in b_by_enemy[e]; init = 0) for e in 1:n_e) : 0

    @objective(
        m_opt,
        Max,
        w_min * min_adv +
        w_primary * sum(primary_expr) +
        w_backup * backup_sum_expr -
        w_size * sum(in_team[i] for i in 1:n_t)
    )

    JuMP.optimize!(m_opt)
    opt_elapsed = round(time() - t_start; digits = 3)
    opt_status = _term_status_string(JuMP.termination_status(m_opt))

    if !JuMP.has_values(m_opt)
        if all
            return Dict{String, Any}(
                "status" => opt_status,
                "truncated" => false,
                "elapsed_sec" => opt_elapsed,
                "count" => 0,
                "optimal_team_size" => nothing,
                "optimal_min_advantage" => nothing,
                "optimal_min_advantage_mult" => nothing,
                "optimal_primary_advantage" => nothing,
                "optimal_primary_mult" => nothing,
                "optimal_backup_advantage" => nothing,
                "optimal_backup_mult" => nothing,
                "teams" => Any[],
            )
        else
            return Dict{String, Any}(
                "status" => opt_status,
                "elapsed_sec" => opt_elapsed,
                "team_size" => 0,
                "min_advantage" => nothing,
                "min_advantage_mult" => nothing,
                "total_primary_advantage" => nothing,
                "total_primary_mult" => nothing,
                "team" => String[],
                "matchups" => Any[],
            )
        end
    end

    opt_team_idx = [i for i in 1:n_t if round_away(JuMP.value(in_team[i])) == 1]
    opt_eval = _evaluate_enemy_team(opt_team_idx, enemies, adv, has_backups)

    if !all
        return merge(Dict{String, Any}("status" => opt_status, "elapsed_sec" => opt_elapsed), opt_eval)
    end

    # Phase 2: Count mode
    target_min_adv = max(min_advantage, opt_eval["min_advantage"] - min_adv_slack)
    target_primary_sum = opt_eval["total_primary_advantage"] - primary_slack
    target_backup_sum = has_backups ? (opt_eval["total_backup_advantage"] - backup_slack) : -10000
    target_team_size = min(max_team_size, opt_eval["team_size"] + team_size_slack)

    m_cnt = new_scip_model(; time_limit = time_limit, silent = true)
    @variable(m_cnt, in_team_c[1:n_t], Bin)
    @variable(m_cnt, p_reach_c[1:length(p_targets)], Bin)
    @variable(m_cnt, b_reach_c[1:length(b_targets)], Bin)

    @constraint(m_cnt, sum(in_team_c[i] for i in 1:n_t) <= target_team_size)
    @constraint(m_cnt, sum(in_team_c[i] for i in 1:n_t) >= min_team_size)

    for (k, th) in enumerate(p_targets)
        ctr_sum = sum(in_team_c[t] for t in th.counters)
        @constraint(m_cnt, p_reach_c[k] <= ctr_sum)
        @constraint(m_cnt, ctr_sum <= target_team_size * p_reach_c[k])
    end

    for (k, th) in enumerate(b_targets)
        ctr_sum = sum(in_team_c[t] for t in th.counters)
        @constraint(m_cnt, 2 * b_reach_c[k] <= ctr_sum)
        @constraint(m_cnt, ctr_sum <= 1 + (target_team_size - 1) * b_reach_c[k])
    end

    p_expr_c = [min_possible_adv[e] + sum(p_targets[k].step * p_reach_c[k] for k in p_by_enemy[e]; init = 0) for e in 1:n_e]
    for e in 1:n_e
        @constraint(m_cnt, p_expr_c[e] >= target_min_adv)
    end
    @constraint(m_cnt, sum(p_expr_c) >= target_primary_sum)

    if has_backups
        b_expr_c = [min_possible_adv[e] + sum(b_targets[k].step * b_reach_c[k] for k in b_by_enemy[e]; init = 0) for e in 1:n_e]
        @constraint(m_cnt, sum(b_expr_c) >= target_backup_sum)
    end

    cnt_res = count_solutions!(m_cnt, in_team_c; time_limit = time_limit, max_solutions = max_solutions)
    total_elapsed = round(time() - t_start; digits = 3)

    has_slack = (min_adv_slack > 0 || primary_slack > 0 || (has_backups && backup_slack > 0) || team_size_slack > 0)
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

    teams_sorted = sort!([sort!([TYPINGS[i].key for i in sol]) for sol in cnt_res.solutions])
    teams_out = if with_matchups
        # Re-evaluate in the sorted order
        [_evaluate_enemy_team([TYPING_BY_KEY[k].idx for k in t], enemies, adv, has_backups) for t in teams_sorted]
    else
        teams_sorted
    end

    return Dict{String, Any}(
        "status" => final_status,
        "truncated" => cnt_res.hit_sol_limit || cnt_res.hit_time_limit || cnt_res.hit_other_interrupt,
        "elapsed_sec" => total_elapsed,
        "count" => length(teams_out),
        "optimal_team_size" => opt_eval["team_size"],
        "optimal_min_advantage" => opt_eval["min_advantage"],
        "optimal_min_advantage_mult" => opt_eval["min_advantage_mult"],
        "optimal_primary_advantage" => opt_eval["total_primary_advantage"],
        "optimal_primary_mult" => opt_eval["total_primary_mult"],
        "optimal_backup_advantage" => has_backups ? opt_eval["total_backup_advantage"] : nothing,
        "optimal_backup_mult" => has_backups ? opt_eval["total_backup_mult"] : nothing,
        "teams" => teams_out,
    )
end
