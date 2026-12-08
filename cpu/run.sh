#!/usr/bin/env bash
# Assemble a RISC-V program, run it on the datapath in GHDL and print the result.
#
#   cpu/run.sh                         # runs cpu/programs/test.s
#   cpu/run.sh cpu/programs/other.s    # runs another program
#   cpu/run.sh -w                      # also writes cpu/wave.ghw   (gtkwave cpu/wave.ghw)
#   CYCLES=50000 cpu/run.sh            # run longer (default 10000 cycles)
#
# Program paths may be given relative to where you are or to cpu/
# (so "programs/other.s" also works).
#
# The testbench runs the program for CYCLES clock cycles, then prints
# the registers.
# A line like
#   # expect: x31=0 x10=21 x1=0
# in the .s file is checked against the final registers (values may be
# decimal, negative or 0x.. hex; "pc=" works too).
# Exit code 0 = all expectations met, 1 = otherwise.
#
# Needs clang + llvm-objcopy (RISC-V target) and ghdl.
# Writes cpu/prog.hex (read by src/instr_memory.vhd as "../prog.hex", which
# works both from cpu/quartus/ and from cpu/sim_build/, where GHDL runs).
# Build files go to cpu/sim_build/.
set -euo pipefail

wave=0
if [[ ${1:-} == -w ]]; then wave=1; shift; fi
src=${1:-programs/test.s}
name=$src  # as typed, for messages
# accept a path relative to the current folder: make it absolute before cd
[[ -f $src ]] && src="$(cd "$(dirname "$src")" && pwd)/$(basename "$src")"
cd "$(dirname "${BASH_SOURCE[0]}")"
[[ -f $src ]] || { echo "error: no such file: $src" >&2; exit 1; }

red=$'\e[31m' grn=$'\e[32m' dim=$'\e[2m' off=$'\e[0m'
[[ -t 1 ]] || red='' grn='' dim='' off=''

# ---- 1. assemble: test.s -> prog.hex -------------------------------------
mkdir -p sim_build
clang --target=riscv32 -march=rv32i -mno-relax -c "$src" -o sim_build/prog.o
llvm-objcopy -O binary -j .text sim_build/prog.o sim_build/prog.bin
od -An -v -tx4 sim_build/prog.bin | tr -s ' ' '\n' | sed '/^$/d' > prog.hex
llvm-objdump -d -M no-aliases sim_build/prog.o > sim_build/disasm.txt 2>/dev/null || true

n=$(wc -l < prog.hex)
rom=$(sed -nE 's/.*array \(([0-9]+) downto 0\).*/\1/p' src/instr_memory.vhd | head -1)
rom=$((rom + 1))
echo "assembled  $name: $n instructions (instruction memory holds $rom)"
if ((n > rom)); then
    echo "${red}error: program does not fit; enlarge mem_array in src/instr_memory.vhd${off}" >&2
    exit 1
fi

# ---- 2. simulate ---------------------------------------------------------
# GHDL runs inside sim_build/ so "../prog.hex" finds cpu/prog.hex and any
# object files / executables it writes stay out of the repo.
rm -rf sim_build/work && mkdir -p sim_build/work
cd sim_build
ghdl -i --std=08 -Wno-hide --workdir=work ../src/*.vhd ../tb/*.vhd
ghdl -m --std=08 -Wno-hide --workdir=work tb_report > /dev/null

run_args=(-gCYCLES="${CYCLES:-10000}")
((wave)) && run_args+=(--wave=../wave.ghw)
out=$(ghdl -r --std=08 --workdir=work tb_report "${run_args[@]}" 2>&1) && sim_ok=1 || sim_ok=0
cd ..
if ((!sim_ok)); then
    grep -v 'metavalue detected' <<< "$out"
    echo "${red}simulation failed${off}"
    exit 1
fi

status=$(grep -oE 'DONE pc=[0-9A-F]+ cycles=[0-9]+' <<< "$out")
read -r _ pcf cyf <<< "$status"
pc=$((16#${pcf#pc=})) cycles=${cyf#cycles=}

declare -a reg
while read -r _ i h; do reg[i]=$((16#$h)); done < <(grep -oE 'REG [0-9]+ [0-9A-F]{8}' <<< "$out")

signed() { local v=$1; ((v >= 2**31)) && v=$((v - 2**32)); echo "$v"; }

printf 'simulated  %d cycles, pc=0x%x at the end\n' "$cycles" "$pc"
((wave)) && echo "waveform   cpu/wave.ghw"

# ---- 3. registers --------------------------------------------------------
echo
echo "registers  ${dim}(zero registers not shown)${off}"
shown=0
for i in {1..31}; do
    v=${reg[i]:-0}
    ((v == 0)) && continue
    printf '  x%-2d = %11d  0x%08x\n' "$i" "$(signed "$v")" "$v"
    shown=1
done
((shown)) || echo "  all zero"

# ---- 4. expectations -----------------------------------------------------
fail=0
expect=$(sed -nE 's/^[[:space:]]*#[[:space:]]*expect:[[:space:]]*//p' "$src" | head -1)
if [[ -n $expect ]]; then
    echo
    echo "expect     $expect"
    for kv in $expect; do
        key=${kv%%=*} val=${kv#*=}
        want=$(( val & 0xFFFFFFFF ))
        case $key in
            pc)  got=$pc ;;
            x*)  got=${reg[${key#x}]:-0} ;;
            *)   echo "  ${red}?? unknown name '$key' in expect line${off}"; fail=1; continue ;;
        esac
        if ((got == want)); then
            printf '  %sok%s    %-4s = %d\n' "$grn" "$off" "$key" "$(signed "$got")"
        else
            printf '  %sFAIL%s  %-4s = %d, expected %d\n' "$red" "$off" "$key" \
                "$(signed "$got")" "$(signed "$want")"
            fail=1
        fi
    done
fi

echo
if ((fail)); then echo "${red}FAIL${off}"; exit 1; fi
if [[ -n $expect ]]; then echo "${grn}PASS${off}"; else echo "done (no \"# expect:\" line to check)"; fi
