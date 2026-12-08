#!/usr/bin/env bash
# Compile the CPU and run its testbenches with GHDL (used by CI).
#
#   scripts/sim.sh                # run every testbench in cpu/tb/
#   scripts/sim.sh tb_report      # run only these testbench entities
#
# All of cpu/src/*.vhd and cpu/tb/*.vhd are compiled together (VHDL-2008).
# The program in cpu/prog.hex is used as-is (no assembler needed); to
# assemble and run a program and check its registers, use cpu/run.sh.
# GHDL runs inside cpu/sim_build/ so instr_memory finds "../prog.hex".
# A testbench fails on any assertion of severity error or worse.
set -uo pipefail
shopt -s nullglob

CPU="$(cd "$(dirname "${BASH_SOURCE[0]}")/../cpu" && pwd)"
STOP_TIME="${STOP_TIME:-1ms}"

if (($#)); then tops=("$@"); else
    # testbench entity names, read from the "entity <name> is" lines
    tops=()
    for f in "$CPU"/tb/*.vhd; do
        tops+=("$(sed -nE 's/^[[:space:]]*entity[[:space:]]+([A-Za-z0-9_]+)[[:space:]]+is.*/\1/p' "$f" | head -1)")
    done
fi

mkdir -p "$CPU/sim_build"
cd "$CPU/sim_build"
rm -rf ci_work && mkdir ci_work
ghdl -i --std=08 -Wno-hide --workdir=ci_work ../src/*.vhd ../tb/*.vhd || exit 1

pass=0 fail=0 failed=()
for top in "${tops[@]}"; do
    if ghdl -m --std=08 -Wno-hide --workdir=ci_work "$top" >/dev/null \
        && ghdl -r --std=08 --workdir=ci_work "$top" \
               --stop-time="$STOP_TIME" --assert-level=error >/dev/null; then
        echo "PASS  $top"; ((pass++))
    else
        echo "FAIL  $top"; ((fail++)); failed+=("$top")
    fi
done

echo "----"
echo "$pass passed, $fail failed"
((fail == 0)) || { printf '  %s\n' "${failed[@]}"; exit 1; }
