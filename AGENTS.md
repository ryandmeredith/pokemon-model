# AGENTS.md

## Project Overview

This repository finds optimal Pokémon team type-compositions using Mixed-Integer Linear Programming (MILP). It is implemented as a consolidated **Julia** package (`PokemonTeam`) using **JuMP** + **SCIP.jl** (`JuMP.direct_model(SCIP.Optimizer())`), packaged with a **Nix flake** built on Nixpkgs' `julia.withPackages` tooling.

The project currently targets the **Radical Red** ROM hack:
- Uses the 18-type Gen 9 type chart.
- `UNUSED_TYPING_KEYS` excludes only the 5 dual-type combinations absent in Radical Red (`normal/ice`, `normal/bug`, `normal/rock`, `normal/steel`, `ice/poison`), leaving **166** valid unordered typings (18 mono-types + 148 dual-types).
- Boss/trainer data files under `enemies/` reflect Radical Red typings and movesets (e.g., Bug/Fighting Ledian in `enemies/bugsly.dat`, Electric/Water Pincurchin in `enemies/lt-surge.dat`), alongside reference rosters (`enemies/brock.dat`, `enemies/cynthia.dat`).

There are three models sharing one type chart, threshold compression builder, and native SCIP solution-counting engine:
1. **General Team Model** (`src/general.jl` / `pokemon-team general`): Finds 6-Pokémon teams that cover all 166 valid typings with maximum overall matchup advantage.
2. **Enemy Counter Model** (`src/enemy.jl` / `pokemon-team enemy`): Finds optimal teams (single best or full enumeration) to counter a specific boss/trainer roster given each enemy Pokémon's typing and up to 4 move types.
3. **Ace + Support General Team Model** (`src/ace.jl` / `pokemon-team ace`): Uses `data.json` to find an optimal 1-Ace + 5-Support team where a strong coverage Ace handles most typings and 5 Supports cover every typing (especially the Ace's hard matchups).

---

## Repository Layout

| Path | Purpose |
| --- | --- |
| `flake.nix` / `flake.lock` | Nix flake (`packages.default`, `apps.default`, `devShells.default`) using `pkgs.julia.withPackages`. |
| `Project.toml` | Standard Julia package manifest for `PokemonTeam` (`JuMP`, `SCIP`, `JSON`, `Dates`, `Printf`, `Test`). |
| `bin/pokemon-team` | Local development CLI launcher (uses `julia` on `PATH` inside `nix develop`). |
| `src/PokemonTeam.jl` | Package module entrypoint and public exports. |
| `src/types.jl` | Single source of truth for the 18×18 type chart, 5 excluded typings, 166 canonical `TYPINGS`, `EFF_MATRIX`, `type_eff`, and `round_away`. |
| `src/solver.jl` | Shared `new_scip_model`, `build_compressed_thresholds`, and `count_solutions!` (native `SCIP.LibSCIP` `SCIPcount` + recursive `SCIP_VAR*` evaluation). |
| `src/general.jl` | Model 1 (`solve_general`): 6-Pokémon general coverage MILP + enumeration. |
| `src/enemy.jl` | Model 2 (`parse_enemies`, `solve_enemy`): lexicographic enemy-counter MILP + enumeration. |
| `src/ace.jl` | Model 3 (`list_aces`, `solve_ace`): Radical Red `data.json` loader, Ace pre-scoring, Support profiles, Ace+Support MILP + enumeration. |
| `src/cli.jl` | Unified subcommand CLI (`cli_main`: `general`, `enemy`, `ace`) with aligned text tables and `--json`. |
| `test/runtests.jl` | Unit and regression test suite covering all modules and CLI parsing. |
| `data.json` | Radical Red species, stats, learnsets, moves, abilities, types, evolutions, and area/cap encounter tables. |
| `enemies/*.dat` | Enemy roster definitions (`brock.dat`, `cynthia.dat`, `bugsly.dat`, `misty.dat`, `lt-surge.dat`, `brendan.dat`). |

---

## Environment & Tooling

- **Nix flake (`flake.nix`)**:
  - `pkgs.julia.withPackages` provides `JuMP`, `JSON`, `MathOptInterface`, `OpenBLAS32_jll`, `SCIP_PaPILO_jll`, and `SCIP_jll`.
  - `SCIP.jl` (`v0.12.8`) and `PokemonTeam` are loaded via `JULIA_LOAD_PATH` and precompiled into the package's Nix store depot during `nix build` (bypassing `SCIP.jl`'s no-op `deps/build.jl` so Nixpkgs' `minimal-julia-registry` doesn't fail on older `MathOptInterface/Deps.toml` entries).
  - Note: Nix flakes only include git-tracked (or `git add -N`) files when building.
- **Commands**:
  - Build CLI binary: `nix build` (creates `./result/bin/pokemon-team`)
  - Run via Nix: `nix run . -- <general|enemy|ace> [options]`
  - Dev shell & REPL: `nix develop` (sets `JULIA_PROJECT` and `JULIA_LOAD_PATH` so `./bin/pokemon-team ...` and `julia -e 'using PokemonTeam; ...'` work immediately).

---

## Model 1: General Team (`src/general.jl` / `general`)

- **Scale & Advantage**: `base = 4` scales effectiveness (`0, 0.25, 0.5, 1, 2, 4`) to exact integers (`0..16`). `advantage[t, u] = damage[t, u] - damage[u, t]`.
- **Constraints & Objective**:
  - Exactly `team_size` (default `6`) distinct typings.
  - Every one of the 166 typings must be countered by at least one team member with `advantage >= min_advantage` (default `4`).
  - Uses `build_compressed_thresholds` above `min_advantage` to maximize total advantage above floor across all 166 typings.
  - In count/enumeration mode (`--all` or `--threshold`), enforces `r_lower` (`sum counters <= team_size * reached[k]`) so `reached` is uniquely determined by `in_team` even when `--slack > 0` or `--threshold` is non-tight.

```bash
nix run . -- general
nix run . -- general --all --json
nix run . -- general --threshold 544 --all
```

---

## Model 2: Enemy Counter Team (`src/enemy.jl` / `enemy`)

### Enemy Data File Format (`enemies/*.dat`)
Whitespace-separated table with **7 columns per non-empty, non-comment line** (`#` starts comments):

```text
# name      type1     type2   move1     move2    move3    move4
spiritomb   ghost     dark    dark      psychic  ghost    none
milotic     water     none    water     ice      none     none
```

Rules enforced by `parse_enemies`:
- `name` must contain no whitespace and must be **unique within the file**.
- All types are lowercase and must be in `TYPE_INDEX` (18 standard types); use `"none"` for `type2` on mono-type Pokémon and for empty or non-damaging move slots.

### Damage, Advantage & Lexicographic Objective
- Scaled by `base = 8` with `stab = 1.5` (exact integers in `-48..48`; divide by `8` for `*_mult`).
- **Phase 1**: Exact integer weights (`w_min >> w_primary >> w_backup >> w_size`) lexicographically optimize: (1) worst primary matchup `min_adv`, (2) sum of primary matchups, (3) sum of distinct backup matchups (when enabled), (4) minimize team size.
- **Phase 2 (`--all`)**: Zero-objective count model locking `size_limit = min(max_team_size, opt.team_size + team_size_slack)`, enforcing `p_lower`/`b_lower` and Phase 1 thresholds minus any `--*-slack`, and calling `count_solutions!`.

```bash
nix run . -- enemy enemies/cynthia.dat
nix run . -- enemy enemies/brock.dat --all --with-matchups
nix run . -- enemy enemies/misty.dat -n 4 --no-backups
nix run . -- enemy enemies/lt-surge.dat --all --primary-slack 4 --max-solutions 50 --json
```

---

## Model 3: Ace + Support General Team (`src/ace.jl` / `ace`)

1. **Precomputation (`_prepare_ace_and_support_data`)**:
   - Reads `data.json` (defaults to `./data.json`, falling back to `joinpath(pkgdir(PokemonTeam), "data.json")`).
   - Filters fully-evolved, non-Mega, non-legendary species (configurable via `--allow-megas`, `--allow-legendaries`, `--cap`, `--min-ace-bst`, `--min-ace-speed`, `--min-support-bst`).
   - Scores each Ace's best 1–4 move coverage set across all 166 typings with offensive/defensive ability hooks and computes `ace_score` and `hard_mask` against `--hard-thresh`.
   - Groups eligible Supports into `(typing, def_ability)` profiles (`ground_immune`, `thick_fat`, `se_075`, etc.).
2. **Joint MILP (`_build_ace_milp`)**:
   - Selects **1 Ace** + `--support-count` Supports (default `5`), enforcing distinct typings across all 6 slots and at most 1 Mega when `--allow-megas` is passed.
   - Fainting insurance: Supports alone cover all 166 typings at `>= support_floor` (default `8` = `+1.0x`), plus optional stricter `--hard-support-floor` on Ace hard matchups.
   - Objective (`w_ace=20`, `w_hard=10`, `w_sup=1`): maximizes `w_ace * ace_score + w_hard * sum(hard_adv_above_floor) + w_sup * sum(sup_adv_above_floor)`.
   - Supports `--all` enumeration with `--score-slack` and `--ace-slack`.

```bash
nix run . -- ace --list-aces 10
nix run . -- ace --ace Dragapult --json
nix run . -- ace --ace Dragapult --all --max-solutions 10 --json
nix run . -- ace --ace Garchomp --ace-style balanced --json
nix run . -- ace --ace Garchomp --cap 6 --allow-megas --json
nix run . -- ace --json
```

---

## Key Invariants & Maintenance Gotchas

1. **Single source of truth (`src/types.jl`)**:
   - The 18×18 `TYPE_CHART`, `UNUSED_TYPING_KEYS`, 166 `TYPINGS`, `type_eff`, and `round_away` (`RoundNearestTiesAway`) live only in `src/types.jl`. All three models and evaluators read from them directly.

2. **Preserve 1-to-1 bijection in count mode (`count_solutions!`)**:
   - SCIP `SCIPcount` enumerates feasible assignments to *all* model variables.
   - Every auxiliary indicator variable (`reached` in `general.jl`, `p_reach`/`b_reach` in `enemy.jl`, `s_reach`/`h_reach` in `ace.jl`) must remain uniquely determined by the team decision variables in `count_mode = true` via `*_lower` constraints, and optimization-only variables (`min_adv`) must not be added to count-mode models.

3. **Keep `count_solutions!` presolve-safe (`src/solver.jl`)**:
   - `SCIPgetCountedSparseSols` returns only active (unfixed, unaggregated) transformed `SCIP_VAR*` pointers. `count_solutions!` maps every tracked variable with `SCIPgetTransformedVar` and evaluates `FIXED`, `NEGATED`, `AGGREGATED`, and `MULTAGGR` statuses recursively via `_eval_scip_var`, as well as handling all-fixed presolve cases via `SCIPgetNCountedSols`.
   - Models must use `JuMP.direct_model(SCIP.Optimizer())` so `JuMP.backend(model)` exposes `SCIP.Optimizer` and `opt.inner.scip[]` directly.

4. **Watch lexicographic weight magnitudes (`src/enemy.jl`)**:
   - `w_min`, `w_primary`, `w_backup`, `w_size` grow multiplicatively with `length(enemies)` and `max_team_size`. They are exact in `Float64` for standard 1–6 Pokémon battles, but much larger enemy rosters could exceed 53-bit integer exactness in `Float64`.

---

## Verification

Run the automated test suite and Nix flake checks after edits:
- Build Nix package: `nix build`
- Run full test suite: `nix develop -c julia --startup-file=no test/runtests.jl`
- Smoke-test CLI subcommands:
  - `nix run . -- general`
  - `nix run . -- enemy enemies/cynthia.dat`
  - `nix run . -- ace --ace Dragapult`
