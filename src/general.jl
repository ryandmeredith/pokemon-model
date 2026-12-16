function build_general_adv_matrix(; base::Int = 4)::Matrix{Int}
    n = length(TYPINGS)
    adv = Matrix{Int}(undef, n, n)
    for t in TYPINGS
        for u in TYPINGS
            dmg_tu = Float64(base) * max(EFF_MATRIX[t.t1, u.idx], EFF_MATRIX[t.t2, u.idx])
            dmg_ut = Float64(base) * max(EFF_MATRIX[u.t1, t.idx], EFF_MATRIX[u.t2, t.idx])
            adv[t.idx, u.idx] = round_away(dmg_tu - dmg_ut)
        end
    end
    return adv
end

function _evaluate_general_team(
    team_indices::Vector{Int},
    adv::Matrix{Int},
    min_advantage::Int,
    include_matchups::Bool,
)
    n = length(TYPINGS)
    team_keys = sort!([TYPINGS[i].key for i in team_indices])
    total_above = 0
    min_best = typemax(Int)
    matchups = include_matchups ? Vector{Dict{String, Any}}(undef, n) : Dict{String, Any}[]

    for u in 1:n
        best_adv = typemin(Int)
        best_key = ""
        for ti in team_indices
            a = adv[ti, u]
            k = TYPINGS[ti].key
            if a > best_adv || (a == best_adv && k < best_key)
                best_adv = a
                best_key = k
            end
        end
        total_above += (best_adv - min_advantage)
        if best_adv < min_best
            min_best = best_adv
        end
        if include_matchups
            matchups[u] = Dict{String, Any}(
                "opponent" => TYPINGS[u].key,
                "best_counter" => best_key,
                "advantage" => best_adv,
                "advantage_mult" => round(best_adv / 4.0; digits = 3),
            )
        end
    end

    res = Dict{String, Any}(
        "team_size" => length(team_indices),
        "min_advantage" => min_advantage,
        "min_team_advantage" => min_best,
        "min_team_advantage_mult" => round(min_best / 4.0; digits = 3),
        "total_advantage" => total_above,
        "total_advantage_mult" => round(total_above / 4.0; digits = 3),
        "team" => team_keys,
    )
    if include_matchups
        res["matchups"] = matchups
    end
    return res
end

function _build_general_model(
    adv::Matrix{Int},
    thresholds::Vector{CompressedThreshold},
    cover_counters::Vector{Vector{Int}},
    team_size::Int;
    count_mode::Bool,
    target_total::Int = 0,
    time_limit::Real = 60.0,
)
    n = length(TYPINGS)
    m = new_scip_model(; time_limit = time_limit, silent = true)
    @variable(m, in_team[1:n], Bin)
    @variable(m, reached[1:length(thresholds)], Bin)

    @constraint(m, sum(in_team[i] for i in 1:n) == team_size)
    for u in 1:n
        @constraint(m, sum(in_team[t] for t in cover_counters[u]) >= 1)
    end

    for (k, th) in enumerate(thresholds)
        @constraint(m, reached[k] <= sum(in_team[t] for t in th.counters))
        if count_mode
            @constraint(m, sum(in_team[t] for t in th.counters) <= team_size * reached[k])
        end
    end

    if count_mode
        @constraint(m, sum(th.step * reached[k] for (k, th) in enumerate(thresholds)) >= target_total)
    else
        @objective(m, Max, sum(th.step * reached[k] for (k, th) in enumerate(thresholds)))
    end

    return m, in_team
end

function solve_general(;
    team_size::Int = 6,
    min_advantage::Int = 4,
    threshold::Union{Int, Nothing} = nothing,
    slack::Int = 0,
    all::Bool = false,
    with_matchups::Bool = false,
    max_solutions::Int = 1000,
    time_limit::Real = 60.0,
)
    team_size >= 1 && team_size <= length(TYPINGS) || error("team_size must be in 1..$(length(TYPINGS))")
    slack >= 0 || error("slack must be >= 0")
    (max_solutions == -1 || max_solutions >= 1) || error("max_solutions must be >= 1 or -1 for unlimited")

    t_start = time()
    adv = build_general_adv_matrix(; base = 4)
    n = length(TYPINGS)
    cover_counters = [findall(x -> x >= min_advantage, @view adv[:, u]) for u in 1:n]
    if any(isempty, cover_counters)
        return Dict{String, Any}(
            "status" => "infeasible",
            "elapsed_sec" => round(time() - t_start; digits = 3),
            "team_size" => 0,
            "team" => String[],
        )
    end

    thresholds = build_compressed_thresholds(adv, fill(min_advantage, n); min_counters = 1)

    opt_eval = nothing
    opt_status_str = ""

    if threshold === nothing
        m_opt, in_team_opt = _build_general_model(
            adv, thresholds, cover_counters, team_size;
            count_mode = false, time_limit = time_limit,
        )
        JuMP.optimize!(m_opt)
        term = JuMP.termination_status(m_opt)
        opt_status_str = _term_status_string(term)

        if !JuMP.has_values(m_opt)
            if all
                return Dict{String, Any}(
                    "status" => opt_status_str,
                    "truncated" => false,
                    "elapsed_sec" => round(time() - t_start; digits = 3),
                    "count" => 0,
                    "optimal_total_advantage" => nothing,
                    "teams" => Any[],
                )
            else
                return Dict{String, Any}(
                    "status" => opt_status_str,
                    "elapsed_sec" => round(time() - t_start; digits = 3),
                    "team_size" => 0,
                    "team" => String[],
                )
            end
        end

        team_idx = [i for i in 1:n if round_away(JuMP.value(in_team_opt[i])) == 1]
        opt_eval = _evaluate_general_team(team_idx, adv, min_advantage, with_matchups)
        obj_int = round_away(JuMP.objective_value(m_opt))
        @assert obj_int == opt_eval["total_advantage"] "General model objective mismatch: $obj_int != $(opt_eval["total_advantage"])"

        if !all
            return merge(
                Dict{String, Any}(
                    "status" => opt_status_str,
                    "elapsed_sec" => round(time() - t_start; digits = 3),
                ),
                opt_eval,
            )
        end
    end

    target_total = threshold !== nothing ? threshold : (opt_eval["total_advantage"] - slack)
    m_cnt, in_team_cnt = _build_general_model(
        adv, thresholds, cover_counters, team_size;
        count_mode = true, target_total = target_total, time_limit = time_limit,
    )
    cnt_res = count_solutions!(m_cnt, in_team_cnt; time_limit = time_limit, max_solutions = max_solutions)

    has_slack = threshold === nothing && slack > 0
    final_status = if threshold === nothing && opt_status_str != "optimal solution found"
        "enumerated from non-optimal Phase 1 ($opt_status_str)"
    elseif cnt_res.hit_sol_limit
        "truncated (solution limit reached)"
    elseif cnt_res.hit_time_limit
        "truncated (time limit reached)"
    elseif cnt_res.hit_other_interrupt
        "truncated (interrupted)"
    elseif threshold !== nothing
        "all matching teams found"
    elseif has_slack
        "all matching teams found"
    else
        "all optimal teams found"
    end

    teams_eval = [_evaluate_general_team(sol, adv, min_advantage, with_matchups) for sol in cnt_res.solutions]
    teams_out = if with_matchups
        teams_eval
    else
        sort!([t["team"] for t in teams_eval])
    end

    return Dict{String, Any}(
        "status" => final_status,
        "truncated" => cnt_res.hit_sol_limit || cnt_res.hit_time_limit || cnt_res.hit_other_interrupt,
        "elapsed_sec" => round(time() - t_start; digits = 3),
        "count" => length(teams_out),
        "threshold" => target_total,
        "optimal_total_advantage" => opt_eval === nothing ? nothing : opt_eval["total_advantage"],
        "teams" => teams_out,
    )
end
