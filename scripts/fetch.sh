#!/usr/bin/env bash
# Download an Advent of Code puzzle input + description for a given day.
# Wraps aoc-cli: https://github.com/scarvalhojr/aoc-cli
#
# Usage: scripts/fetch.sh [-p] [day] [year]
#   day   default: today (US Eastern), December only
#   year  default: current year (US Eastern)
#   -p    only refresh the puzzle description (e.g. to get part 2 after solving part 1)
#
# Writes (2026+):
#   <year>/inputs/dayNN.input    (downloaded once, never overwritten)
#   <year>/puzzles/dayNN.md      (always refreshed)
# Older years use the nested <year>/inputs/{inputs,puzzles,examples}/ layout.
#
# Session token (the `session` cookie from adventofcode.com), either:
#   export ADVENT_OF_CODE_SESSION=...      or
#   ~/.adventofcode.session  /  ~/.config/adventofcode.session

set -euo pipefail

usage() { sed -n '5,8p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }
die() { echo "error: $*" >&2; exit 1; }

puzzle_only=false
while getopts ":ph" opt; do
    case $opt in
        p) puzzle_only=true ;;
        h) usage 0 ;;
        *) usage 1 ;;
    esac
done
shift $((OPTIND - 1))
[[ $# -le 2 ]] || usage 1

command -v aoc >/dev/null || die "aoc-cli not found (cargo install aoc-cli)"

# AoC unlocks puzzles at midnight US Eastern.
read -r now_year now_month now_day < <(TZ=America/New_York date '+%Y %-m %-d')

year=${2:-$now_year}
if [[ -n ${1:-} ]]; then
    day=$1
elif [[ $now_month -eq 12 ]]; then
    day=$now_day
else
    die "not December; pass a day explicitly"
fi

[[ $day =~ ^[0-9]+$ ]] && ((10#$day >= 1 && 10#$day <= 25)) || die "invalid day: $day"
[[ $year =~ ^[0-9]{4}$ ]] && ((year >= 2015)) || die "invalid year: $year"
day=$((10#$day))

# Don't hit the server for puzzles that haven't unlocked yet.
if ((year > now_year)) || { ((year == now_year)) && { ((now_month < 12)) || ((day > now_day)); }; }; then
    die "$year day $day isn't unlocked yet"
fi

if [[ -z ${ADVENT_OF_CODE_SESSION:-} && ! -f ~/.adventofcode.session && ! -f ~/.config/adventofcode.session ]]; then
    die "no session token: set ADVENT_OF_CODE_SESSION or create ~/.adventofcode.session"
fi

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# 2024-2025 nest everything under inputs/ (legacy of the Rust template's data/ dir).
if ((year >= 2026)); then
    dir="$root/$year"
else
    dir="$root/$year/inputs"
fi
nn=$(printf '%02d' "$day")
input="$dir/inputs/day$nn.input"
puzzle="$dir/puzzles/day$nn.md"
example="$dir/examples/day$nn.example"
mkdir -p "$dir/inputs" "$dir/puzzles" "$dir/examples"

# Inputs never change, so only download once (AoC asks tools to cache them).
if ! $puzzle_only; then
    if [[ -s $input ]]; then
        echo "input:  ${input#"$root"/} (already exists, skipped)"
    else
        aoc download --quiet --year "$year" --day "$day" --input-only --input-file "$input" ||
            die "input download failed; a 400 usually means the session token expired"
        echo "input:  ${input#"$root"/}"
    fi
fi

# The description gains part 2 once part 1 is solved, so always refresh it.
# Download to a temp file first: with an expired session AoC still serves the
# page (logged out, without part 2), and we don't want that clobbering a good copy.
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
aoc download --quiet --year "$year" --day "$day" --puzzle-only --overwrite --puzzle-file "$tmp"
if grep -q 'please identify yourself' "$tmp"; then
    die "session token rejected (expired?); grab a fresh 'session' cookie from adventofcode.com"
fi
mv "$tmp" "$puzzle"
echo "puzzle: ${puzzle#"$root"/}"

[[ -s $example ]] || echo "next:   paste the example into ${example#"$root"/}"
