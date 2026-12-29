#!/usr/bin/env bash
# Imports the project and tests it without a display: the rules, every screen on every kind of device, then the whole game played
# through its interface with real input events. Exits with an error when something fails or a run ends without a verdict.
#
#   tools/build/test.sh              everything, about two minutes
#   tools/build/test.sh <filter>     only rules tests whose "file:test" contains it, for example test_run.gd:test_red
#
# Needs only the editor (tools/build/setup.sh editor), no export templates.
set -euo pipefail

# shellcheck source=tools/build/lib.sh
. "$(dirname "$0")/lib.sh"

[ $# -le 1 ] || usage
find_godot

say "Importing the project"
quietly import "$GODOT" --headless --path "$GAME" --import

# run <verdict> <Godot arguments...>: shows what the run prints and expects its last word to match the verdict.
# --quit-after: a script that breaks before its own quit() would otherwise wait forever, and then leave with exit code 0.
run() {
	local verdict=$1 log=$BUILD/logs/test.log
	shift
	"$GODOT" --headless --path "$GAME" "$@" 2>&1 | tee "$log" | { grep -vE '^Godot Engine|^$|leaked|still in use at exit|at: (cleanup|clear|_free_rids) ' || true; }
	grep -Eq "$verdict" "$log" || die "The tests failed or did not finish."
	! grep -q 'SCRIPT ERROR' "$log" || die "A script is broken, see above."
}

if [ $# -eq 0 ]; then
	say "Reading every script and shader"
	run '^[1-9][0-9]* files, 0 broken' --quit-after 2000 res://tests/load_all.tscn
fi

say "Testing the rules"
run '^[1-9][0-9]* passed, 0 failed' --quit-after 20000 res://tests/run_tests.tscn ${1:+-- "$1"}
[ $# -eq 0 ] || exit 0

say "Fitting every screen on every device"
run '^fit: ok' --quit-after 200000 --fixed-fps 60 res://tests/fit.tscn

say "Playing with fingers and with tilt"
run '^drills: [1-9][0-9]* passed, 0 failed' --quit-after 20000 --fixed-fps 60 res://tests/drills.tscn

say "Playing"
run '^ui bot: ok' --quit-after 900000 --fixed-fps 60 res://tests/ui_bot.tscn -- --runs=3 --seed=2
run '^ui bot: ok' --quit-after 900000 --fixed-fps 60 res://tests/ui_bot.tscn -- --runs=1 --seed=5 --easy
run '^ui bot: ok' --quit-after 900000 --fixed-fps 60 res://tests/ui_bot.tscn -- --runs=2 --seed=9 --size=1133x744
