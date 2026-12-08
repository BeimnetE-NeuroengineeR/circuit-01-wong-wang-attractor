import shutil, subprocess
from pathlib import Path
import matplotlib.pyplot as plt, pandas as pd

RESULTS_DIR, FIGURES_DIR = Path("results"), Path("figures")
JULIA_SRC = Path("src/wong_wang_attractor.jl")

def main() -> None:
    RESULTS_DIR.mkdir(exist_ok=True); FIGURES_DIR.mkdir(exist_ok=True)
    psych_csv = RESULTS_DIR / "psychometric_chronometric.csv"
    bifurc_csv = RESULTS_DIR / "bifurcation_2d_grid.csv"
    assert shutil.which("julia") and JULIA_SRC.exists(), "Julia runtime and src/wong_wang_attractor.jl required."
    subprocess.run(["julia", str(JULIA_SRC), str(psych_csv), str(bifurc_csv)], check=True)

    df_p = pd.read_csv(psych_csv).sort_values("coherence")
    df_b = pd.read_csv(bifurc_csv)
    piv = df_b.pivot(index="j_cross", columns="j_self", values="steady_asymmetry")

    plt.rcParams.update({"font.family": "sans-serif", "font.size": 10})
    fig, axes = plt.subplots(1, 3, figsize=(14.5, 4.2), dpi=300)

    axes[0].plot(df_p["coherence"], df_p["accuracy"], marker="o", linewidth=2.2, color="#1f77b4")
    axes[0].axhline(0.5, linestyle="--", color="#7f7f7f", linewidth=1.0)
    axes[0].set_title("A. Psychometric Curve (Wong & Wang)", fontweight="bold", loc="left")
    axes[0].set_xlabel("Stimulus Coherence c'"); axes[0].set_ylabel("Choice Accuracy")
    axes[0].set_ylim(0.42, 1.03); axes[0].grid(True, linestyle=":", alpha=0.5)

    axes[1].plot(df_p["coherence"], df_p["mean_rt_sec"], marker="s", linewidth=2.2, color="#d95f02", label="All trials")
    axes[1].plot(df_p["coherence"], df_p["correct_rt_sec"], marker="^", linestyle="--", linewidth=1.6, color="#2a9d8f", label="Correct")
    axes[1].set_title("B. Chronometric Curve (Mean RT)", fontweight="bold", loc="left")
    axes[1].set_xlabel("Stimulus Coherence c'"); axes[1].set_ylabel("Reaction Time (s)")
    axes[1].legend(frameon=False, fontsize=8.5); axes[1].grid(True, linestyle=":", alpha=0.5)

    im = axes[2].imshow(piv.values, origin="lower", aspect="auto", cmap="viridis",
                        extent=[piv.columns.min(), piv.columns.max(), piv.index.min(), piv.index.max()])
    axes[2].set_title("C. 2D Bifurcation: |S1 - S2| at c'=0", fontweight="bold", loc="left")
    axes[2].set_xlabel("Recurrent Excitation J_self (nA)"); axes[2].set_ylabel("Cross-Inhibition J_cross (nA)")
    cbar = plt.colorbar(im, ax=axes[2]); cbar.set_label("Steady-State Asymmetry |S1 - S2|")

    plt.tight_layout()
    fig.savefig(FIGURES_DIR / "circuit01_wong_wang_bifurcation.png", bbox_inches="tight")
    print("Completed circuit-01 Wong-Wang psychometric, chronometric, and 2D bifurcation analysis.")

if __name__ == "__main__":
    main()
