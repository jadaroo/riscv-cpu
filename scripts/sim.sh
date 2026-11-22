#!/usr/bin/env bash
# Run lab testbenches with GHDL.
#
#   scripts/sim.sh              # run every *_tb.vhd in the repo
#   scripts/sim.sh alu mux4to1  # run only these labs (folders in labs/)
#   WAVE=1 scripts/sim.sh alu   # also dump labs/<lab>/wave.ghw for GTKWave
#
# Each lab folder is compiled on its own (all *.vhd in it, VHDL-2008),
# build files go to build/ghdl/<lab>. A testbench fails on any
# assertion of severity error or worse.
set -uo pipefail
shopt -s nullglob

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STOP_TIME="${STOP_TIME:-10ms}"
cd "$ROOT"

if (($#)); then labs=("$@"); else
    labs=()  # no mapfile: macOS ships bash 3.2
    while IFS= read -r lab; do labs+=("$lab"); done < <(
        for tb in labs/*/*_tb.vhd; do basename "$(dirname "$tb")"; done | sort -u)
fi

pass=0 fail=0 failed=()
for lab in "${labs[@]}"; do
    lab="labs/${lab#labs/}"; lab="${lab%/}"
    srcs=()
    for f in "$lab"/*.vhd; do [[ -s "$f" ]] && srcs+=("$f"); done  # skip empty files
    tbs=("$lab"/*_tb.vhd)
    ((${#tbs[@]})) || { echo "skip  $lab (no testbench)"; continue; }
    work="build/ghdl/$lab"
    rm -rf "$work" && mkdir -p "$work"
    ghdl -i --std=08 --workdir="$work" "${srcs[@]}" || { failed+=("$lab"); ((fail++)); continue; }
    for tb in "${tbs[@]}"; do
        top="$(basename "$tb" .vhd)"
        run_args=(--stop-time="$STOP_TIME" --assert-level=error)
        [[ -n "${WAVE:-}" ]] && run_args+=(--wave="$lab/wave.ghw")
        if ghdl -m --std=08 --workdir="$work" "$top" >/dev/null \
            && ghdl -r --std=08 --workdir="$work" "$top" "${run_args[@]}"; then
            echo "PASS  $lab/$top"; ((pass++))
        else
            echo "FAIL  $lab/$top"; ((fail++)); failed+=("$lab/$top")
        fi
    done
done

echo "----"
echo "$pass passed, $fail failed"
((fail == 0)) || { printf '  %s\n' "${failed[@]}"; exit 1; }
