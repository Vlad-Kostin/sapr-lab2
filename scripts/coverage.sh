#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

VERILATOR="${VERILATOR:-verilator}"
VERILATOR_COVERAGE="${VERILATOR_COVERAGE:-verilator_coverage}"

for mode in baseline extended; do
    if [[ "$mode" == baseline ]]; then
        extended=0
    else
        extended=1
    fi

    out="build/coverage/$mode"
    mdir="$out/obj_dir"
    dat="$out/coverage.dat"
    mkdir -p "$out"

    "$VERILATOR" --binary --timing --coverage --coverage-per-instance -fno-inline \
        --top-module coverage_top -GEXTENDED="$extended" \
        -CFLAGS '-O2 -std=gnu++20' --Mdir "$mdir" -Itb \
        rtl/apb_master.sv rtl/apb_slave.sv \
        tb/apb_tb.sv tb/apb_patterns_tb.sv tb/coverage_top.sv

    binary="$mdir/Vcoverage_top"
    if [[ -f "$binary.exe" ]]; then
        binary="$binary.exe"
    fi
    "$binary" +verilator+coverage+file+"$dat"
    "$VERILATOR_COVERAGE" --annotate-min 1 --annotate "$out/annotated" "$dat"
done
