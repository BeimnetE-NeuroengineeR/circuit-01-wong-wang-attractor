from pathlib import Path
import numpy as np, pandas as pd

def main():
    p_psych = Path("results/psychometric_chronometric.csv")
    p_bif = Path("results/bifurcation_2d_grid.csv")
    assert p_psych.exists() and p_bif.exists(), "Run scripts/run_circuit01.py first."

    df_p = pd.read_csv(p_psych).sort_values("coherence")
    acc = df_p["accuracy"].to_numpy()
    rt = df_p["mean_rt_sec"].to_numpy()
    assert abs(acc[0] - 0.50) < 0.06, f"Expected near-chance accuracy at c=0, got {acc[0]:.3f}"
    assert acc[-1] > 0.95, f"Expected >0.95 accuracy at highest coherence, got {acc[-1]:.3f}"
    assert np.all(np.diff(acc) >= -0.01), "Accuracy must rise with coherence."
    assert np.all(np.diff(rt) < 0.0), "Mean RT must strictly decrease with coherence."

    df_b = pd.read_csv(p_bif)
    low_exc = df_b[df_b["j_self"] <= 0.18]["steady_asymmetry"].mean()
    high_exc = df_b[df_b["j_self"] >= 0.32]["steady_asymmetry"].mean()
    assert high_exc > 3.0 * low_exc and high_exc > 0.30, "Expected clear winner-take-all bifurcation at high J_self."
    print("ALL CIRCUIT-01 VERIFICATION GATES PASSED.")

if __name__ == "__main__":
    main()
