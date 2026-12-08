# circuit-01-wong-wang-attractor

## Executive Summary

This project reproduces the reduced two-variable biophysical decision circuit of Wong and Wang (2006) across stimulus coherences (`0.0000` to `0.5120`, four seeds of 250 trials each) and extends it with a 2D parameter sweep over recurrent self-excitation (`J_self` in `0.16` to `0.34 nA`) and cross-inhibition (`J_cross` in `0.01` to `0.11 nA`) at zero coherence (`c' = 0`).

Choice accuracy rises from `0.4960` at zero coherence to `0.8010` at `0.064` coherence and `1.0000` at `0.256` and `0.512` coherence, while mean reaction time decreases monotonically from `0.3949 s` to `0.1637 s`. In the 2D zero-coherence sweep, high recurrent excitation (`J_self >= 0.32 nA`) transitions the circuit from symmetric/indecisive states into winner-take-all attractor separation.

## Method & Verification

- **Simulation engine (`src/wong_wang_attractor.jl`)**: Integrates NMDA synaptic gating variables (`s1`, `s2`), AMPA-filtered stochastic fluctuations, and nonlinear firing-rate transfer functions in Julia to compute psychometric/chronometric curves and the 2D `J_self` vs. `J_cross` bifurcation map.
- **Runner & plotting (`scripts/run_circuit01.py`)**: Executes the Julia solver and saves `results/psychometric_chronometric.csv`, `results/bifurcation_2d_grid.csv`, and `figures/circuit01_wong_wang_bifurcation.png`.
- **Verification gate (`tests/verify_circuit01.py`)**: Checks near-chance accuracy at zero coherence, high accuracy at peak coherence, monotonic accuracy/RT trends across coherence, and strong asymmetry emergence at high recurrent excitation.

## Reference & AI-Use Disclosure

- **Reference**: Wong, K.-F., & Wang, X.-J. (2006). A recurrent network mechanism of time integration in perceptual decisions. *Journal of Neuroscience*, 26(4), 1314–1328.
- **AI-use disclosure**: Simulated benchmark code, verification scripts, and documentation were drafted with AI assistance and verified locally by execution and automated assertions.

## Reproducibility

```bash
python3 scripts/run_circuit01.py
python3 tests/verify_circuit01.py
```

![circuit-01 Wong-Wang Bifurcation](figures/circuit01_wong_wang_bifurcation.png)
