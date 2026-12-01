# Advent of Code

My solutions for the yearly [Advent of Code](https://adventofcode.com) event.

## Layout

```
<year>/
├── examples/     # dayNN.example, from the puzzle text (committed)
├── inputs/       # dayNN.input, personal puzzle inputs (gitignored)
├── puzzles/      # dayNN.md, puzzle descriptions (gitignored)
└── <language>/   # solutions, one project per language
```

2024 and 2025 nest those three folders under `<year>/inputs/` instead, a
leftover from the Rust template's `data/` dir.

Puzzle inputs and puzzle text are **not** committed, per the
[AoC FAQ](https://adventofcode.com/about#faq_copying). Drop them into the
gitignored folders locally.

## Years

| Year | Languages                  | Progress            |
| ---- | -------------------------- | ------------------- |
| 2026 | Zig                        | —                   |
| 2025 | Python                     | Days 1–6            |
| 2024 | Rust, Python, Go, OCaml    | Days 1–6 (partial)  |

## Fetching puzzles

```sh
scripts/fetch.sh            # today's puzzle (input + description)
scripts/fetch.sh 3 2025     # specific day / year
scripts/fetch.sh -p         # refresh description only (e.g. after part 1, to get part 2)
```

Wraps [aoc-cli](https://github.com/scarvalhojr/aoc-cli). Needs your `session` cookie from
adventofcode.com in `ADVENT_OF_CODE_SESSION` or `~/.adventofcode.session`.

## Running

**Python** (`2025/python`, `2024/python`) — uses [uv](https://docs.astral.sh/uv/):

```sh
uv run main.py -d 1            # part 1, real input
uv run main.py -d 1 --bonus    # part 2
uv run main.py -d 1 -e         # 2025 only: run example input and check EXAMPLE_ANSWER
```

**Rust** (`2024/rust`) — [advent-of-code-rust](https://github.com/fspoettel/advent-of-code-rust) template:

```sh
cargo solve 1
cargo test --bin 01
```

**Go** (`2024/go`) — see `2024/go/README.md` (`task test`, `task run DAY=1`).

**OCaml** (`2024/ocaml`) — `dune exec aoc -- -d 1 [-bonus]`.
