struct CompressedThreshold
    target_idx::Int
    level::Int
    step::Int
    counters::Vector{Int}
end

"""
    build_compressed_thresholds(adv, floors; min_counters=1) -> Vector{CompressedThreshold}

For each target `u in 1:size(adv, 2)`, compress all distinct achievable advantage
levels `v > floors[u]` that have at least `min_counters` candidates with `adv[c, u] >= v`.
"""
function build_compressed_thresholds(
    adv::AbstractMatrix{Int},
    floors::AbstractVector{Int};
    min_counters::Int = 1,
)::Vector{CompressedThreshold}
    n_cands, n_targets = size(adv)
    @assert length(floors) == n_targets
    thresholds = CompressedThreshold[]

    for u in 1:n_targets
        col = @view adv[:, u]
        vals = sort!(unique(col))
        floor_u = floors[u]

        for v in vals
            v <= floor_u && continue
            ctrs = Int[c for c in 1:n_cands if col[c] >= v]
            length(ctrs) < min_counters && break

            prev = floor_u
            for x in vals
                x < v || break
                if x > prev
                    prev = x
                end
            end
            push!(thresholds, CompressedThreshold(u, v, v - prev, ctrs))
        end
    end

    return thresholds
end

function new_scip_model(; time_limit::Real = 60.0, silent::Bool = true)::JuMP.Model
    m = JuMP.direct_model(SCIP.Optimizer())
    JuMP.set_attribute(m, "limits/time", Float64(time_limit))
    if silent
        JuMP.set_attribute(m, "display/verblevel", 0)
    end
    return m
end

function _term_status_string(status)::String
    if status == JuMP.MOI.OPTIMAL
        return "optimal solution found"
    elseif status == JuMP.MOI.INFEASIBLE
        return "infeasible"
    elseif status == JuMP.MOI.TIME_LIMIT
        return "time limit reached"
    elseif status == JuMP.MOI.SOLUTION_LIMIT
        return "solution limit reached"
    else
        return lowercase(string(status))
    end
end

struct CountResult
    solutions::Vector{Vector{Int}}
    hit_sol_limit::Bool
    hit_time_limit::Bool
    hit_other_interrupt::Bool
    scip_status::Symbol
end

@inline function _scip_check(ret::SCIP.LibSCIP.SCIP_RETCODE, what::AbstractString)
    ret == SCIP.LibSCIP.SCIP_OKAY || error("SCIP C API call '$what' failed with retcode=$ret")
end

function _eval_scip_var(
    vp::Ptr{SCIP.LibSCIP.SCIP_VAR},
    ptr_to_pos::Dict{Ptr{SCIP.LibSCIP.SCIP_VAR}, Int},
    sol_buf::Vector{Clonglong},
)::Float64
    pos = get(ptr_to_pos, vp, 0)
    pos != 0 && return Float64(sol_buf[pos])

    st = SCIP.LibSCIP.SCIPvarGetStatus(vp)
    if st == SCIP.LibSCIP.SCIP_VARSTATUS_FIXED
        return Float64(SCIP.LibSCIP.SCIPvarGetLbGlobal(vp))
    elseif st == SCIP.LibSCIP.SCIP_VARSTATUS_NEGATED
        neg_var = SCIP.LibSCIP.SCIPvarGetNegationVar(vp)
        neg_const = Float64(SCIP.LibSCIP.SCIPvarGetNegationConstant(vp))
        return neg_const - _eval_scip_var(neg_var, ptr_to_pos, sol_buf)
    elseif st == SCIP.LibSCIP.SCIP_VARSTATUS_AGGREGATED
        aggr_var = SCIP.LibSCIP.SCIPvarGetAggrVar(vp)
        aggr_scalar = Float64(SCIP.LibSCIP.SCIPvarGetAggrScalar(vp))
        aggr_const = Float64(SCIP.LibSCIP.SCIPvarGetAggrConstant(vp))
        return aggr_scalar * _eval_scip_var(aggr_var, ptr_to_pos, sol_buf) + aggr_const
    elseif st == SCIP.LibSCIP.SCIP_VARSTATUS_MULTAGGR
        n = Int(SCIP.LibSCIP.SCIPvarGetMultaggrNVars(vp))
        mvars = unsafe_wrap(Array, SCIP.LibSCIP.SCIPvarGetMultaggrVars(vp), n)
        scalars = unsafe_wrap(Array, SCIP.LibSCIP.SCIPvarGetMultaggrScalars(vp), n)
        val = Float64(SCIP.LibSCIP.SCIPvarGetMultaggrConstant(vp))
        for i in 1:n
            val += Float64(scalars[i]) * _eval_scip_var(mvars[i], ptr_to_pos, sol_buf)
        end
        return val
    elseif st == SCIP.LibSCIP.SCIP_VARSTATUS_LOOSE || st == SCIP.LibSCIP.SCIP_VARSTATUS_COLUMN
        lb = Float64(SCIP.LibSCIP.SCIPvarGetLbGlobal(vp))
        ub = Float64(SCIP.LibSCIP.SCIPvarGetUbGlobal(vp))
        if abs(lb - ub) < 1e-6
            return lb
        end
    end

    vname = unsafe_string(SCIP.LibSCIP.SCIPvarGetName(vp))
    error("Cannot evaluate SCIP variable '$vname' (status=$st) outside counted sparse solution vars")
end

"""
    count_solutions!(model, tracked_vars; time_limit=60.0, max_solutions=1000) -> CountResult

Run SCIP's native solution counter (`SCIPcount`) on a `direct_model(SCIP.Optimizer())`
and extract all distinct active subsets (value == 1) of `tracked_vars`.
"""
function count_solutions!(
    model::JuMP.Model,
    tracked_vars::AbstractVector{JuMP.VariableRef};
    time_limit::Real = 60.0,
    max_solutions::Int = 1000,
)::CountResult
    opt = JuMP.backend(model)::SCIP.Optimizer
    scip = opt.inner.scip[]

    _scip_check(SCIP.LibSCIP.SCIPsetParamsCountsols(scip), "SCIPsetParamsCountsols")
    _scip_check(SCIP.LibSCIP.SCIPsetEmphasis(scip, SCIP.LibSCIP.SCIP_PARAMEMPHASIS_COUNTER, Cuint(1)), "SCIPsetEmphasis")
    _scip_check(SCIP.LibSCIP.SCIPsetHeuristics(scip, SCIP.LibSCIP.SCIP_PARAMSETTING_OFF, Cuint(1)), "SCIPsetHeuristics")
    _scip_check(SCIP.LibSCIP.SCIPsetBoolParam(scip, "constraints/countsols/collect", Cuint(1)), "collect=true")
    _scip_check(SCIP.LibSCIP.SCIPsetBoolParam(scip, "constraints/countsols/sparsetest", Cuint(0)), "sparsetest=false")
    _scip_check(SCIP.LibSCIP.SCIPsetRealParam(scip, "limits/time", Cdouble(time_limit)), "limits/time")
    _scip_check(SCIP.LibSCIP.SCIPsetIntParam(scip, "display/verblevel", Cint(0)), "display/verblevel")
    if max_solutions >= 1
        _scip_check(
            SCIP.LibSCIP.SCIPsetLongintParam(scip, "constraints/countsols/sollimit", Clonglong(max_solutions + 1)),
            "sollimit",
        )
    end

    _scip_check(SCIP.LibSCIP.SCIPcount(scip), "SCIPcount")

    vars_ref = Ref{Ptr{Ptr{SCIP.LibSCIP.SCIP_VAR}}}(C_NULL)
    nvars_ref = Ref{Cint}(0)
    sols_ref = Ref{Ptr{Ptr{SCIP.LibSCIP.SCIP_SPARSESOL}}}(C_NULL)
    nsols_ref = Ref{Cint}(0)
    SCIP.LibSCIP.SCIPgetCountedSparseSols(scip, vars_ref, nvars_ref, sols_ref, nsols_ref)

    nvars = Int(nvars_ref[])
    nsols = Int(nsols_ref[])

    tracked_trans = Vector{Ptr{SCIP.LibSCIP.SCIP_VAR}}(undef, length(tracked_vars))
    tv_ref = Ref{Ptr{SCIP.LibSCIP.SCIP_VAR}}(C_NULL)
    for (k, v) in enumerate(tracked_vars)
        orig_vp = SCIP.var(opt, JuMP.index(v))
        _scip_check(SCIP.LibSCIP.SCIPgetTransformedVar(scip, orig_vp, tv_ref), "SCIPgetTransformedVar")
        tracked_trans[k] = tv_ref[] != C_NULL ? tv_ref[] : orig_vp
    end

    ptr_to_pos = Dict{Ptr{SCIP.LibSCIP.SCIP_VAR}, Int}()
    if nvars > 0 && vars_ref[] != C_NULL
        scip_vars = unsafe_wrap(Array, vars_ref[], nvars)
        sizehint!(ptr_to_pos, nvars)
        for pos in 1:nvars
            ptr_to_pos[scip_vars[pos]] = pos
        end
    end

    raw_solutions = Vector{Int}[]
    if nsols > 0 && sols_ref[] != C_NULL
        sparse_sols = unsafe_wrap(Array, sols_ref[], nsols)
        sol_buf = Vector{Clonglong}(undef, max(nvars, 1))

        for ss in sparse_sols
            SCIP.LibSCIP.SCIPsparseSolGetFirstSol(ss, sol_buf, Cint(nvars))
            while true
                active = Int[
                    k for (k, tv) in enumerate(tracked_trans)
                    if round_away(_eval_scip_var(tv, ptr_to_pos, sol_buf)) == 1
                ]
                push!(raw_solutions, active)
                if max_solutions >= 1 && length(raw_solutions) > max_solutions
                    break
                end
                has_next = SCIP.LibSCIP.SCIPsparseSolGetNextSol(ss, sol_buf, Cint(nvars))
                has_next == 0 && break
            end
            if max_solutions >= 1 && length(raw_solutions) > max_solutions
                break
            end
        end
    else
        valid_ref = Ref{Cuint}(0)
        ncounted = SCIP.LibSCIP.SCIPgetNCountedSols(scip, valid_ref)
        if valid_ref[] != 0 && ncounted > 0
            empty_buf = Clonglong[]
            active = Int[
                k for (k, tv) in enumerate(tracked_trans)
                if round_away(_eval_scip_var(tv, ptr_to_pos, empty_buf)) == 1
            ]
            push!(raw_solutions, active)
        end
    end

    unique!(raw_solutions)

    status = SCIP.LibSCIP.SCIPgetStatus(scip)
    hit_sol_limit = max_solutions >= 1 && length(raw_solutions) > max_solutions
    hit_time_limit = status == SCIP.LibSCIP.SCIP_STATUS_TIMELIMIT
    hit_other_interrupt = (
        !hit_sol_limit &&
        !hit_time_limit &&
        status != SCIP.LibSCIP.SCIP_STATUS_OPTIMAL &&
        status != SCIP.LibSCIP.SCIP_STATUS_INFEASIBLE &&
        status != SCIP.LibSCIP.SCIP_STATUS_SOLLIMIT &&
        status != SCIP.LibSCIP.SCIP_STATUS_UNKNOWN
    )

    solutions = hit_sol_limit ? raw_solutions[1:max_solutions] : raw_solutions
    return CountResult(solutions, hit_sol_limit, hit_time_limit, hit_other_interrupt, Symbol(status))
end
