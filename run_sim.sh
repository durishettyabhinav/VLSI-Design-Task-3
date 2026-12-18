#!/usr/bin/env bash
# Reproduce: ./run_sim.sh   (requires Icarus Verilog 'iverilog' + python3)
set -e
cd "$(dirname "$0")"
python3 scripts/csv_to_vectors.py
iverilog -g2012 -o results/sim.vvp rtl/controller.v tb/tb_controller.v
vvp results/sim.vvp | tee results/sim_log.txt
python3 scripts/make_validation.py
