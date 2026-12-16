using Test
using JSON
using JuMP

const REPO_ROOT = normpath(joinpath(@__DIR__, ".."))
const SRC_DIR = joinpath(REPO_ROOT, "src")
if !(SRC_DIR in LOAD_PATH)
    pushfirst!(LOAD_PATH, SRC_DIR)
end

using PokemonTeam

@testset "PokemonTeam" begin
    @testset "types.jl" begin
        @test length(TYPE_NAMES) == 18
        @test length(TYPINGS) == 166
        @test length(UNUSED_TYPING_KEYS) == 5
        @test size(TYPE_CHART) == (18, 18)
        @test size(EFF_MATRIX) == (18, 166)

        for key in UNUSED_TYPING_KEYS
            @test !haskey(TYPING_BY_KEY, key)
        end

        @test type_eff(TYPE_INDEX["ground"], TYPE_INDEX["electric"], TYPE_INDEX["steel"]) == 4.0
        @test type_eff(TYPE_INDEX["electric"], TYPE_INDEX["ground"], 0) == 0.0
        @test type_eff(TYPE_INDEX["fire"], TYPE_INDEX["water"], TYPE_INDEX["dragon"]) == 0.25
        @test type_eff(TYPE_INDEX["fighting"], TYPE_INDEX["ghost"], TYPE_INDEX["dark"]) == 0.0

        tp1 = canonical_typing("ground", "dragon")
        tp2 = canonical_typing("dragon", "ground")
        @test tp1 == tp2
        @test tp1.key == "ground/dragon"
        @test parse_typing("dragon/ground") == tp1
        @test parse_typing("water").key == "water"
        @test format_typing("water", "none") == "water"

        @test round_away(2.5) == 3
        @test round_away(-2.5) == -3
        @test_throws ErrorException canonical_typing("normal", "steel")
        @test_throws ErrorException canonical_typing("unknown", "none")
    end

    @testset "solver.jl" begin
        # Compressed threshold equivalence against naive unit-step thresholds
        adv = [
            4 8 -4
            6 4 0
            12 4 8
            4 12 4
        ]
        floors = [4, 4, 0]
        ths = PokemonTeam.build_compressed_thresholds(adv, floors; min_counters = 1)
        for team in ([1, 2], [2, 3], [1, 4], [3, 4])
            naive = sum(max(0, maximum(adv[t, u] for t in team) - floors[u]) for u in 1:3)
            comp = sum(th.step for th in ths if any(t -> t in th.counters, team))
            @test comp == naive
        end

        # Unfixed binary enumeration + sollimit truncation
        m1 = PokemonTeam.new_scip_model()
        @variable(m1, x[1:3], Bin)
        @constraint(m1, sum(x) == 2)
        r1 = PokemonTeam.count_solutions!(m1, x; max_solutions = 10)
        @test sort(r1.solutions) == [[1, 2], [1, 3], [2, 3]]
        @test !r1.hit_sol_limit

        m1b = PokemonTeam.new_scip_model()
        @variable(m1b, xb[1:3], Bin)
        @constraint(m1b, sum(xb) == 2)
        r1b = PokemonTeam.count_solutions!(m1b, xb; max_solutions = 2)
        @test length(r1b.solutions) == 2
        @test r1b.hit_sol_limit

        # Fixed + negated/aggregated variables
        m2 = PokemonTeam.new_scip_model()
        @variable(m2, y[1:3], Bin)
        @constraint(m2, y[1] == 1)
        @constraint(m2, y[2] + y[3] == 1)
        r2 = PokemonTeam.count_solutions!(m2, y; max_solutions = 10)
        @test sort(r2.solutions) == [[1, 2], [1, 3]]

        # All variables fixed by presolve
        m3 = PokemonTeam.new_scip_model()
        @variable(m3, z[1:2], Bin)
        @constraint(m3, z[1] == 1)
        @constraint(m3, z[2] == 0)
        r3 = PokemonTeam.count_solutions!(m3, z; max_solutions = 10)
        @test r3.solutions == [[1]]
    end

    @testset "general.jl" begin
        res = solve_general(; with_matchups = true)
        @test res["status"] == "all optimal teams found" || res["status"] == "optimal solution found"
        @test res["team_size"] == 6
        @test res["total_advantage"] == 545
        @test res["min_team_advantage"] >= 4
        @test length(res["matchups"]) == 166
        @test all(m -> m["advantage"] >= 4, res["matchups"])

        res_all = solve_general(; all = true)
        @test res_all["optimal_total_advantage"] == 545
        @test res_all["count"] == 1
        @test !res_all["truncated"]
        @test res_all["teams"][1] == [
            "electric/dark",
            "fire/ground",
            "grass/fairy",
            "ice/flying",
            "rock/steel",
            "water/fighting",
        ]

        # Non-tight slack preserves 1-to-1 bijection (no duplicate teams)
        res_slack = solve_general(; all = true, slack = 1, max_solutions = 50)
        @test res_slack["count"] >= 1
        @test length(unique(res_slack["teams"])) == length(res_slack["teams"])
    end

    @testset "enemy.jl" begin
        brock = solve_enemy(joinpath(REPO_ROOT, "enemies/brock.dat"); all = true, with_matchups = true)
        @test brock["status"] == "all optimal teams found"
        @test !brock["truncated"]
        @test brock["count"] == 1
        @test brock["optimal_team_size"] == 4
        @test brock["optimal_min_advantage"] == 42
        @test brock["optimal_primary_advantage"] == 90
        @test brock["optimal_backup_advantage"] == 90

        cynthia = solve_enemy(joinpath(REPO_ROOT, "enemies/cynthia.dat"))
        @test cynthia["status"] == "optimal solution found"
        @test cynthia["team_size"] == 6
        @test cynthia["min_advantage"] == 16
        @test cynthia["total_primary_advantage"] == 124
        @test cynthia["total_backup_advantage"] == 82

        cynthia_nb = solve_enemy(joinpath(REPO_ROOT, "enemies/cynthia.dat"); no_backups = true)
        @test cynthia_nb["status"] == "optimal solution found"
        @test cynthia_nb["team_size"] == 5
        @test cynthia_nb["min_advantage"] == 16
        @test cynthia_nb["total_primary_advantage"] == 124
        @test !haskey(cynthia_nb, "total_backup_advantage")

        misty = solve_enemy(joinpath(REPO_ROOT, "enemies/misty.dat"); max_team_size = 4, no_backups = true)
        @test misty["team_size"] == 3
        @test misty["min_advantage"] == 16
        @test misty["total_primary_advantage"] == 66

        surge = solve_enemy(
            joinpath(REPO_ROOT, "enemies/lt-surge.dat");
            all = true,
            primary_slack = 4,
            max_solutions = 50,
        )
        @test surge["truncated"]
        @test surge["count"] == 50
        @test surge["optimal_min_advantage"] == 12
        @test surge["optimal_primary_advantage"] == 76
        @test surge["optimal_backup_advantage"] == 64
        @test length(unique(surge["teams"])) == 50
    end

    @testset "ace.jl" begin
        data_path = joinpath(REPO_ROOT, "data.json")
        top10 = list_aces(10; data = data_path)
        @test top10["total_evaluated"] == 60
        @test length(top10["aces"]) == 10
        @test top10["aces"][1]["name"] == "Garchomp"
        @test top10["aces"][1]["ace_score"] == 630

        drag = solve_ace(; data = data_path, ace = "Dragapult")
        @test drag["status"] == "optimal solution found"
        @test drag["total_score"] == 12492
        @test drag["ace_score"] == 562
        @test drag["hard_adv_above_floor"] == 44
        @test drag["sup_adv_above_floor"] == 812
        @test length(drag["supports"]) == 5
        @test drag["support_summary"]["min_support_adv"] >= 8
        @test length(unique(vcat([drag["ace"]["typing"]], [s["typing"] for s in drag["supports"]]))) == 6

        drag_all = solve_ace(; data = data_path, ace = "Dragapult", all = true, max_solutions = 10)
        @test drag_all["status"] == "all optimal teams found"
        @test drag_all["count"] == 1
        @test !drag_all["truncated"]
        @test drag_all["optimal_total_score"] == 12492

        garchomp_bal = solve_ace(; data = data_path, ace = "Garchomp", ace_style = "balanced")
        @test garchomp_bal["total_score"] == 11426
        @test garchomp_bal["ace_score"] == 453
        @test garchomp_bal["hard_adv_above_floor"] == 156
        @test garchomp_bal["sup_adv_above_floor"] == 806

        garchomp_cap = solve_ace(; data = data_path, ace = "Garchomp", cap = 6, allow_megas = true)
        @test garchomp_cap["total_score"] == 13412
        @test garchomp_cap["ace_score"] == 630
    end

    @testset "cli.jl" begin
        @test cli_main(["--help"]) == 0
        @test cli_main(["general", "--help"]) == 0
        @test cli_main(["enemy", "--help"]) == 0
        @test cli_main(["ace", "--help"]) == 0
        @test cli_main(["unknown"]) == 1

        # Negative numeric flag parsing & --flag=val syntax
        e_opts = PokemonTeam._parse_enemy_args([
            "enemies/brock.dat",
            "--min-advantage", "-48",
            "--max-solutions=-1",
            "-n", "4",
            "--no-backups",
            "--json",
        ])
        @test e_opts[:enemy_file] == "enemies/brock.dat"
        @test e_opts[:min_advantage] == -48
        @test e_opts[:max_solutions] == -1
        @test e_opts[:max_team_size] == 4
        @test e_opts[:no_backups] == true
        @test e_opts[:json] == true

        a_opts = PokemonTeam._parse_ace_args([
            "--hard-thresh", "-10",
            "--cap=-1",
            "--ace=Dragapult",
        ])
        @test a_opts[:hard_thresh] == -10
        @test a_opts[:cap] == -1
        @test a_opts[:ace] == "Dragapult"

        # Valid JSON output end-to-end
        out = mktemp() do path, io
            redirect_stdout(io) do
                @test cli_main(["enemy", joinpath(REPO_ROOT, "enemies/brock.dat"), "--json"]) == 0
            end
            flush(io)
            read(path, String)
        end
        parsed = JSON.parse(out)
        @test parsed["team_size"] == 4
        @test parsed["min_advantage"] == 42
    end
end
