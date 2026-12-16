using Printf

function _print_top_help()
    println("""
    pokemon-team - Pokémon team type-composition MILP optimizer

    USAGE:
      pokemon-team <subcommand> [options]

    SUBCOMMANDS:
      general    Find optimal 6-Pokémon general coverage teams across all 166 typings
      enemy      Find optimal counter teams for a specific enemy roster (.dat file)
      ace        Find optimal 1-Ace + N-Support teams using Radical Red data.json

    Run `pokemon-team <subcommand> --help` for subcommand options.
    """)
end

function _print_general_help()
    println("""
    USAGE:
      pokemon-team general [options]

    OPTIONS:
      -n, --team-size <int>        Number of Pokémon on team (default: 6)
          --min-advantage <int>    Minimum advantage floor per typing (default: 4)
          --threshold <int>        Enumerate teams with total advantage >= threshold
          --slack <int>            With --all, allow total_advantage down to optimal - slack (default: 0)
      -a, --all                    Enumerate all optimal/matching teams
          --with-matchups          Include per-typing matchup table
      -m, --max-solutions <int>    Max solutions in --all mode, -1 for unlimited (default: 1000)
      -t, --time-limit <sec>       SCIP solver time limit in seconds (default: 60)
          --json                   Output result as formatted JSON
      -h, --help                   Show this help
    """)
end

function _print_enemy_help()
    println("""
    USAGE:
      pokemon-team enemy <enemy_file> [options]

    OPTIONS:
      -n, --max-team-size <int>    Max team size 1..6 (default: 6)
          --no-backups             Disable backup counters and minimize team size
          --min-advantage <int>    Hard minimum advantage floor per enemy -48..48 (default: -48)
      -t, --time-limit <sec>       SCIP time limit per phase in seconds (default: 30)
      -a, --all                    Enumerate all optimal teams
          --with-matchups          With --all, include per-enemy matchup tables
      -m, --max-solutions <int>    Max solutions in --all mode, -1 for unlimited (default: 1000)
          --min-adv-slack <int>    With --all, allow min_advantage down to optimal - slack (default: 0)
          --primary-slack <int>    With --all, allow total_primary_advantage down to optimal - slack (default: 0)
          --backup-slack <int>     With --all, allow total_backup_advantage down to optimal - slack (default: 0)
          --team-size-slack <int>  With --all, allow team_size up to min(max, optimal + slack) (default: 0)
          --json                   Output result as formatted JSON
      -h, --help                   Show this help
    """)
end

function _print_ace_help()
    println("""
    USAGE:
      pokemon-team ace [options]

    OPTIONS:
      -d, --data <path>                 Path to Radical Red data.json
          --ace-style <style>           Ace style: sweeper | balanced (default: sweeper)
          --ace <name>                  Pin a specific Ace by name or key (case-insensitive)
          --list-aces <int>             Print top N scored Ace candidates and exit
          --ace-moves <int>             Number of attacking moves for the Ace 1..4 (default: 4)
          --def-weight <float>          Override Ace defensive threat weight
          --hard-thresh <int>           Ace matchup threshold below which a typing is hard
          --min-ace-speed <int>         Minimum base Speed for Ace candidates
          --min-ace-bst <int>           Minimum BST for Ace candidates (default: 500)
          --min-support-bst <int>       Minimum BST for Support pool (default: 480)
          --top-aces <int>              Number of top Ace candidates in joint MILP (default: 30)
          --support-count <int>         Number of Support Pokémon slots (default: 5)
          --support-floor <int>         Min Support STAB advantage on all 166 typings (default: 8)
          --hard-support-floor <int>    Min Support STAB advantage on Ace hard matchups
          --allow-legendaries           Include Legendaries, Mythicals, UBs, and Paradoxes
          --allow-megas                 Include Mega/Primal forms (max 1 Mega on team)
          --cap <int>                   Filter to Pokémon obtainable up to level cap (0..17)
          --w-ace <int>                 Objective weight on Ace solo score (default: 20)
          --w-hard <int>                Objective weight on Support adv vs Ace hard matchups (default: 10)
          --w-sup <int>                 Objective weight on Support adv across all 166 typings (default: 1)
      -t, --time-limit <sec>            SCIP time limit per phase in seconds (default: 60)
      -a, --all                         Enumerate all optimal/near-optimal teams
      -m, --max-solutions <int>         Max solutions in --all mode, -1 for unlimited (default: 100)
          --score-slack <int>           With --all, allow total_score down to optimal - slack (default: 0)
          --ace-slack <int>             With --all, allow ace_score down to optimal - slack (default: 0)
          --with-matchups               Include full hard-matchup tables in --all mode
          --json                        Output result as formatted JSON
      -h, --help                        Show this help
    """)
end

function _take_value(args::Vector{String}, i::Int, inline_val::Union{String, Nothing}, flag::AbstractString)
    if inline_val !== nothing
        return inline_val, i
    elseif i + 1 <= length(args)
        return args[i + 1], i + 1
    else
        error("Missing value for option $flag")
    end
end

function _split_opt(arg::String)
    if startswith(arg, "--") && occursin('=', arg)
        idx = findfirst('=', arg)
        return arg[1:prevind(arg, idx)], arg[nextind(arg, idx):end]
    end
    return arg, nothing
end

function _parse_general_args(args::Vector{String})
    opts = Dict{Symbol, Any}(
        :team_size => 6,
        :min_advantage => 4,
        :threshold => nothing,
        :slack => 0,
        :all => false,
        :with_matchups => false,
        :max_solutions => 1000,
        :time_limit => 60.0,
        :json => false,
        :help => false,
    )
    i = 1
    while i <= length(args)
        opt, inline_val = _split_opt(args[i])
        if opt == "-h" || opt == "--help"
            opts[:help] = true
        elseif opt == "-n" || opt == "--team-size"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:team_size] = parse(Int, v)
        elseif opt == "--min-advantage"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:min_advantage] = parse(Int, v)
        elseif opt == "--threshold"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:threshold] = parse(Int, v)
        elseif opt == "--slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:slack] = parse(Int, v)
        elseif opt == "-a" || opt == "--all"
            opts[:all] = true
        elseif opt == "--with-matchups"
            opts[:with_matchups] = true
        elseif opt == "-m" || opt == "--max-solutions"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:max_solutions] = parse(Int, v)
        elseif opt == "-t" || opt == "--time-limit"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:time_limit] = parse(Float64, v)
        elseif opt == "--json"
            opts[:json] = true
        else
            error("Unknown option for 'general': $(args[i])")
        end
        i += 1
    end
    return opts
end

function _parse_enemy_args(args::Vector{String})
    opts = Dict{Symbol, Any}(
        :enemy_file => nothing,
        :max_team_size => 6,
        :no_backups => false,
        :min_advantage => -48,
        :time_limit => 30.0,
        :all => false,
        :with_matchups => false,
        :max_solutions => 1000,
        :min_adv_slack => 0,
        :primary_slack => 0,
        :backup_slack => 0,
        :team_size_slack => 0,
        :json => false,
        :help => false,
    )
    i = 1
    while i <= length(args)
        opt, inline_val = _split_opt(args[i])
        if opt == "-h" || opt == "--help"
            opts[:help] = true
        elseif opt == "-n" || opt == "--max-team-size"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:max_team_size] = parse(Int, v)
        elseif opt == "--no-backups"
            opts[:no_backups] = true
        elseif opt == "--min-advantage"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:min_advantage] = parse(Int, v)
        elseif opt == "-t" || opt == "--time-limit"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:time_limit] = parse(Float64, v)
        elseif opt == "-a" || opt == "--all"
            opts[:all] = true
        elseif opt == "--with-matchups"
            opts[:with_matchups] = true
        elseif opt == "-m" || opt == "--max-solutions"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:max_solutions] = parse(Int, v)
        elseif opt == "--min-adv-slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:min_adv_slack] = parse(Int, v)
        elseif opt == "--primary-slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:primary_slack] = parse(Int, v)
        elseif opt == "--backup-slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:backup_slack] = parse(Int, v)
        elseif opt == "--team-size-slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:team_size_slack] = parse(Int, v)
        elseif opt == "--json"
            opts[:json] = true
        elseif startswith(opt, "-")
            error("Unknown option for 'enemy': $(args[i])")
        else
            opts[:enemy_file] === nothing || error("Unexpected positional argument: $(args[i])")
            opts[:enemy_file] = args[i]
        end
        i += 1
    end
    return opts
end

function _parse_ace_args(args::Vector{String})
    opts = Dict{Symbol, Any}(
        :data => default_data_path(),
        :ace_style => "sweeper",
        :ace => "",
        :list_aces => 0,
        :ace_moves => 4,
        :def_weight => nothing,
        :hard_thresh => nothing,
        :min_ace_speed => nothing,
        :min_ace_bst => 500,
        :min_support_bst => 480,
        :top_aces => 30,
        :support_count => 5,
        :support_floor => 8,
        :hard_support_floor => nothing,
        :allow_legendaries => false,
        :allow_megas => false,
        :cap => -1,
        :w_ace => 20,
        :w_hard => 10,
        :w_sup => 1,
        :time_limit => 60.0,
        :all => false,
        :max_solutions => 100,
        :score_slack => 0,
        :ace_slack => 0,
        :with_matchups => false,
        :json => false,
        :help => false,
    )
    i = 1
    while i <= length(args)
        opt, inline_val = _split_opt(args[i])
        if opt == "-h" || opt == "--help"
            opts[:help] = true
        elseif opt == "-d" || opt == "--data"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:data] = v
        elseif opt == "--ace-style"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:ace_style] = v
        elseif opt == "--ace"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:ace] = v
        elseif opt == "--list-aces"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:list_aces] = parse(Int, v)
        elseif opt == "--ace-moves"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:ace_moves] = parse(Int, v)
        elseif opt == "--def-weight"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:def_weight] = parse(Float64, v)
        elseif opt == "--hard-thresh"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:hard_thresh] = parse(Int, v)
        elseif opt == "--min-ace-speed"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:min_ace_speed] = parse(Int, v)
        elseif opt == "--min-ace-bst"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:min_ace_bst] = parse(Int, v)
        elseif opt == "--min-support-bst"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:min_support_bst] = parse(Int, v)
        elseif opt == "--top-aces"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:top_aces] = parse(Int, v)
        elseif opt == "--support-count"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:support_count] = parse(Int, v)
        elseif opt == "--support-floor"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:support_floor] = parse(Int, v)
        elseif opt == "--hard-support-floor"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:hard_support_floor] = parse(Int, v)
        elseif opt == "--allow-legendaries"
            opts[:allow_legendaries] = true
        elseif opt == "--allow-megas"
            opts[:allow_megas] = true
        elseif opt == "--cap"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:cap] = parse(Int, v)
        elseif opt == "--w-ace"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:w_ace] = parse(Int, v)
        elseif opt == "--w-hard"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:w_hard] = parse(Int, v)
        elseif opt == "--w-sup"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:w_sup] = parse(Int, v)
        elseif opt == "-t" || opt == "--time-limit"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:time_limit] = parse(Float64, v)
        elseif opt == "-a" || opt == "--all"
            opts[:all] = true
        elseif opt == "-m" || opt == "--max-solutions"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:max_solutions] = parse(Int, v)
        elseif opt == "--score-slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:score_slack] = parse(Int, v)
        elseif opt == "--ace-slack"
            v, i = _take_value(args, i, inline_val, opt)
            opts[:ace_slack] = parse(Int, v)
        elseif opt == "--with-matchups"
            opts[:with_matchups] = true
        elseif opt == "--json"
            opts[:json] = true
        else
            error("Unknown option for 'ace': $(args[i])")
        end
        i += 1
    end
    return opts
end

function _print_json(val)
    JSON.print(stdout, val, 2)
    println()
end

function _print_general_text(res::Dict{String, Any})
    println("Status:  ", res["status"])
    println("Elapsed: ", res["elapsed_sec"], "s")
    if haskey(res, "teams")
        println("Found:   ", res["count"], " team(s) (threshold=", res["threshold"],
            res["optimal_total_advantage"] === nothing ? "" : ", optimal=$(res["optimal_total_advantage"])",
            ", truncated=", res["truncated"], ")")
        for (idx, t) in enumerate(res["teams"])
            if t isa AbstractVector
                println("  $idx. ", join(t, ", "))
            else
                println("  $idx. [total=$(t["total_advantage"]), min=$(t["min_team_advantage"])] ", join(t["team"], ", "))
            end
        end
    else
        println("Team (", res["team_size"], "): ", join(res["team"], ", "))
        if haskey(res, "total_advantage")
            println("Total advantage above floor: ", res["total_advantage"], " (", res["total_advantage_mult"], "x)")
            println("Worst typing advantage:      ", res["min_team_advantage"], " (", res["min_team_advantage_mult"], "x)")
        end
    end
end

function _print_enemy_matchups(matchups::Vector{Dict{String, Any}})
    has_backup = !isempty(matchups) && haskey(matchups[1], "backup")
    if has_backup
        @printf("  %-14s  %-18s  %6s  %-18s  %6s\n", "Enemy", "Primary", "Adv", "Backup", "Adv")
        println("  ", "-"^68)
        for m in matchups
            @printf("  %-14s  %-18s  %+4d    %-18s  %+4d\n",
                m["enemy"], m["primary"], m["primary_adv"], m["backup"], m["backup_adv"])
        end
    else
        @printf("  %-14s  %-18s  %6s\n", "Enemy", "Primary", "Adv")
        println("  ", "-"^42)
        for m in matchups
            @printf("  %-14s  %-18s  %+4d\n", m["enemy"], m["primary"], m["primary_adv"])
        end
    end
end

function _print_enemy_text(res::Dict{String, Any})
    println("Status:  ", res["status"])
    println("Elapsed: ", res["elapsed_sec"], "s")
    if haskey(res, "teams")
        println("Optimal: size=", res["optimal_team_size"],
            ", min=", res["optimal_min_advantage"],
            ", primary=", res["optimal_primary_advantage"],
            res["optimal_backup_advantage"] === nothing ? "" : ", backup=$(res["optimal_backup_advantage"])")
        println("Found:   ", res["count"], " team(s) (truncated=", res["truncated"], ")")
        for (idx, t) in enumerate(res["teams"])
            if t isa AbstractVector
                println("  $idx. ", join(t, ", "))
            else
                println("\n  $idx. ", join(t["team"], ", "),
                    " [min=", t["min_advantage"], ", primary=", t["total_primary_advantage"],
                    haskey(t, "total_backup_advantage") ? ", backup=$(t["total_backup_advantage"])" : "", "]")
                _print_enemy_matchups(t["matchups"])
            end
        end
    else
        println("Team (", res["team_size"], "): ", join(res["team"], ", "))
        if res["min_advantage"] !== nothing
            println("Min adv: ", res["min_advantage"], " (", res["min_advantage_mult"], "x) | ",
                "Primary: ", res["total_primary_advantage"], " (", res["total_primary_mult"], "x)",
                haskey(res, "total_backup_advantage") ? " | Backup: $(res["total_backup_advantage"]) ($(res["total_backup_mult"])x)" : "")
            println()
            _print_enemy_matchups(res["matchups"])
        end
    end
end

function _print_ace_report(rep::Dict{String, Any})
    a = rep["ace"]
    println("Total Score: ", rep["total_score"],
        " (ace=", rep["ace_score"],
        ", hard_above_floor=", rep["hard_adv_above_floor"],
        ", sup_above_floor=", rep["sup_adv_above_floor"], ")")
    println("Ace: ", a["name"], " [", a["typing"], "] | Ability: ", a["ability"],
        " | BST: ", a["bst"], " | Spe: ", a["stats"]["spe"],
        " | Beats: ", a["typings_beaten"])
    println("  Moves: ", join(a["moves"], "; "))
    println("Supports:")
    @printf("  %-18s  %-15s  %4s  %s\n", "Typing", "Ability", "Hard", "Top Pokémon")
    println("  ", "-"^72)
    for s in rep["supports"]
        @printf("  %-18s  %-15s  %4d  %s\n", s["typing"], s["def_ability"], s["hard_covered"], s["top_pokemon"])
    end
    if !isempty(rep["hard_matchups"])
        println("Hard Matchups:")
        @printf("  %-18s  %8s  %-18s  %-15s  %5s\n", "Opponent", "AceScore", "Covered By", "Ability", "SupAdv")
        println("  ", "-"^72)
        for hm in rep["hard_matchups"]
            @printf("  %-18s  %8.1f  %-18s  %-15s  %+5d\n",
                hm["opponent_typing"], hm["ace_score"], hm["covered_by"], hm["ability"], hm["sup_adv"])
        end
    end
end

function _print_ace_text(res::Dict{String, Any})
    if haskey(res, "aces")
        println("Evaluated ", res["total_evaluated"], " Ace candidates:")
        @printf("  %-22s  %-16s  %-16s  %4s  %4s  %5s  %7s  %s\n",
            "Name", "Typing", "Ability", "BST", "Spe", "Score", "Beats", "Moves")
        println("  ", "-"^100)
        for a in res["aces"]
            @printf("  %-22s  %-16s  %-16s  %4d  %4d  %5d  %7s  %s\n",
                a["name"], a["typing"], a["ability"], a["bst"], a["spe"], a["ace_score"], a["typings_beaten"], a["moves"])
        end
        return
    end

    println("Status: ", res["status"])
    if haskey(res, "note")
        println("Note:   ", res["note"])
        return
    end
    if haskey(res, "teams")
        println("Optimal: total_score=", res["optimal_total_score"], ", ace_score=", res["optimal_ace_score"])
        println("Found:   ", res["count"], " team(s) (truncated=", res["truncated"], ")")
        for (idx, rep) in enumerate(res["teams"])
            println("\n--- Team #$idx ---")
            _print_ace_report(rep)
        end
    else
        _print_ace_report(res)
    end
end

function cli_main(args::Vector{String})::Int
    if isempty(args) || args[1] == "-h" || args[1] == "--help"
        _print_top_help()
        return 0
    end

    sub = args[1]
    rest = args[2:end]

    try
        if sub == "general"
            opts = _parse_general_args(rest)
            if opts[:help]
                _print_general_help()
                return 0
            end
            res = solve_general(;
                team_size = opts[:team_size],
                min_advantage = opts[:min_advantage],
                threshold = opts[:threshold],
                slack = opts[:slack],
                all = opts[:all],
                with_matchups = opts[:with_matchups],
                max_solutions = opts[:max_solutions],
                time_limit = opts[:time_limit],
            )
            opts[:json] ? _print_json(res) : _print_general_text(res)
            return 0
        elseif sub == "enemy"
            opts = _parse_enemy_args(rest)
            if opts[:help]
                _print_enemy_help()
                return 0
            end
            opts[:enemy_file] === nothing && error("Missing required argument <enemy_file>")
            res = solve_enemy(
                opts[:enemy_file];
                max_team_size = opts[:max_team_size],
                no_backups = opts[:no_backups],
                min_advantage = opts[:min_advantage],
                time_limit = opts[:time_limit],
                all = opts[:all],
                with_matchups = opts[:with_matchups],
                max_solutions = opts[:max_solutions],
                min_adv_slack = opts[:min_adv_slack],
                primary_slack = opts[:primary_slack],
                backup_slack = opts[:backup_slack],
                team_size_slack = opts[:team_size_slack],
            )
            opts[:json] ? _print_json(res) : _print_enemy_text(res)
            return 0
        elseif sub == "ace"
            opts = _parse_ace_args(rest)
            if opts[:help]
                _print_ace_help()
                return 0
            end
            res = solve_ace(;
                data = opts[:data],
                ace_style = opts[:ace_style],
                ace = opts[:ace],
                list_aces = opts[:list_aces],
                ace_moves = opts[:ace_moves],
                def_weight = opts[:def_weight],
                hard_thresh = opts[:hard_thresh],
                min_ace_speed = opts[:min_ace_speed],
                min_ace_bst = opts[:min_ace_bst],
                min_support_bst = opts[:min_support_bst],
                top_aces = opts[:top_aces],
                support_count = opts[:support_count],
                support_floor = opts[:support_floor],
                hard_support_floor = opts[:hard_support_floor],
                allow_legendaries = opts[:allow_legendaries],
                allow_megas = opts[:allow_megas],
                cap = opts[:cap],
                w_ace = opts[:w_ace],
                w_hard = opts[:w_hard],
                w_sup = opts[:w_sup],
                time_limit = opts[:time_limit],
                all = opts[:all],
                max_solutions = opts[:max_solutions],
                score_slack = opts[:score_slack],
                ace_slack = opts[:ace_slack],
                with_matchups = opts[:with_matchups],
            )
            opts[:json] ? _print_json(res) : _print_ace_text(res)
            return 0
        else
            println(stderr, "Unknown subcommand: $sub\n")
            _print_top_help()
            return 1
        end
    catch err
        println(stderr, "Error: ", sprint(showerror, err))
        return 1
    end
end
