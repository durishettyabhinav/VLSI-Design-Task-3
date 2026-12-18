# Task 03 – Simulate Testbench (VLSI Design Internship)

All data is **synthetic** (fictional digital controller). No credentials or personal data.

## Workflow (original -> output)
`data/practice-data.csv` (original, unmodified) + `data/synthetic_cases.csv` (my 3 labeled synthetic cases)
-> `scripts/csv_to_vectors.py` -> `data/vectors.txt`
-> `tb/tb_controller.v` drives `rtl/controller.v` in Icarus Verilog
-> `results/observed_output.csv`, `results/sim_log.txt`, `results/waves.vcd`
-> `scripts/make_validation.py` -> `results/validation-results.csv` (filled from observed output, not hand-typed)

## How to reproduce
Requires `iverilog` (v12 used) and Python 3. From this folder: `bash run_sim.sh`

## Design assumptions
- Fields: reset, enable, input_a, input_b = 1-bit inputs (active-high reset); output = 1-bit. No units/clock.
- Behaviour inferred from the 16 practice rows: `output = ~reset & enable & input_a & input_b`
  (reset has priority; only row T08 expects 1). Implemented combinationally.
- `data-dictionary.csv` was referenced by the learning guide but **was not supplied**; field meanings above are my inference.

## Documented constraints
1. Every input must be a single bit: `0` or `1`.
2. Empty/missing input is never defaulted: it is driven as `X` and the output must stay `X` (not silently 0/1).
3. A non-1-bit value (e.g. `2`) violates constraint 1: the vector is REJECTED and the DUT is not driven.

## Validation (results/validation-results.csv)
| ID | Case | Expected | Observed | Result |
|----|------|----------|----------|--------|
| T01 | Normal (0,1,1,1) | 1 | 1 | PASS |
| T02 | Missing input_b | x | x | PASS |
| T03 | input_a = 2 (violation) | REJECT | REJECT | PASS |
| T04 | 16-row practice table | 16/16 | 16/16 | PASS |
| T05 | Independent Python model | 0 mismatches | 0 over 17 vectors | PASS |

Total: 19/19 vectors pass. **Negative check:** with the DUT deliberately broken (`&` -> `|` on enable), the testbench
reports 9 FAILs (`results/mutation_check_log.txt`), showing it can detect real errors.

## Limitations
- DUT is a small inferred model, not a real client design; sequential/clocked behaviour is not tested.
- Simulation only (no synthesis or timing). The `x` and `REJECT` expectations are my own documented conventions.
- Screenshot of the waveform is not included; open `results/waves.vcd` in GTKWave to add one.
