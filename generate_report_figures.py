"""
Generate flowchart (Monte Carlo simulation) and block diagram (MIMO IoMT) as PNG for BM520 report.
Requires: matplotlib
"""

import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
import os

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "report_figures")
os.makedirs(OUT_DIR, exist_ok=True)


def add_box(ax, xy, w, h, text, fc="#E8F4FC", ec="#2E86AB", fontsize=8):
    box = FancyBboxPatch(
        xy, w, h, boxstyle="round,pad=0.02,rounding_size=0.02",
        linewidth=1.2, edgecolor=ec, facecolor=fc, zorder=2,
    )
    ax.add_patch(box)
    ax.text(xy[0] + w / 2, xy[1] + h / 2, text, ha="center", va="center", fontsize=fontsize, wrap=True)


def add_diamond(ax, cx, cy, w, h, text, fc="#FFF9C4", ec="#C9A227", fontsize=7):
    from matplotlib.patches import Polygon
    pts = [
        (cx, cy + h / 2),
        (cx + w / 2, cy),
        (cx, cy - h / 2),
        (cx - w / 2, cy),
    ]
    poly = Polygon(pts, closed=True, facecolor=fc, edgecolor=ec, linewidth=1.2, zorder=2)
    ax.add_patch(poly)
    ax.text(cx, cy, text, ha="center", va="center", fontsize=fontsize)


def arrow(ax, x1, y1, x2, y2, text=""):
    arr = FancyArrowPatch(
        (x1, y1), (x2, y2), arrowstyle="-|>", mutation_scale=12,
        linewidth=1.0, color="#333333", zorder=1,
    )
    ax.add_patch(arr)
    if text:
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        ax.text(mx + 0.15, my, text, fontsize=6, color="#444444")


def make_flowchart():
    fig, ax = plt.subplots(1, 1, figsize=(8.5, 11))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 14)
    ax.axis("off")
    ax.set_title("Fig. Y — Monte Carlo simulation workflow (MATLAB)", fontsize=11, fontweight="bold", pad=12)

    y = 13.0
    add_box(ax, (3.2, y - 0.45), 3.6, 0.55, "START\nInitialize: Nt, Nr, SNR grid,\ntrials, seed, options", fc="#D4EDDA", ec="#28A745")

    y -= 1.0
    add_diamond(ax, 5.0, y, 2.8, 0.7, "More\nSNR\nvalues?")
    arrow(ax, 5.0, 12.55, 5.0, y + 0.35)

    y -= 1.1
    add_box(ax, (3.0, y - 0.4), 4.0, 0.55, "Set σ² for current SNR", fc="#E8F4FC", ec="#2E86AB")
    arrow(ax, 5.0, y + 0.75, 5.0, y + 0.4)

    y -= 0.95
    add_diamond(ax, 5.0, y, 2.6, 0.65, "More\ntrials?")
    arrow(ax, 5.0, y + 0.85, 5.0, y + 0.32)

    y -= 1.05
    add_box(ax, (2.8, y - 0.5), 4.4, 0.6, "Generate x, H, n  →  y = Hx + n\n(+ optional interference)", fc="#E8F4FC", ec="#2E86AB")
    arrow(ax, 5.0, y + 0.82, 5.0, y + 0.5)

    y -= 1.0
    add_box(ax, (2.8, y - 0.45), 4.4, 0.55, "ZF estimate  |  MMSE estimate", fc="#E8F4FC", ec="#2E86AB")
    arrow(ax, 5.0, y + 0.85, 5.0, y + 0.45)

    y -= 0.95
    add_diamond(ax, 5.0, y, 3.0, 0.7, "AI / LDPC\nbranches\nenabled?")
    arrow(ax, 5.0, y + 0.88, 5.0, y + 0.35)

    y -= 1.1
    add_box(ax, (0.5, y - 0.55), 3.0, 0.6, "Optional:\nMMSE + NN\nrefinement", fc="#E3F2FD", ec="#1565C0")
    add_box(ax, (3.75, y - 0.55), 2.5, 0.6, "Optional:\ny-only NN", fc="#E3F2FD", ec="#1565C0")
    add_box(ax, (6.45, y - 0.55), 3.0, 0.6, "Optional:\nLDPC decode", fc="#E3F2FD", ec="#1565C0")
    arrow(ax, 5.0, y + 1.05, 2.0, y + 0.3)
    arrow(ax, 5.0, y + 1.05, 5.0, y + 0.55)
    arrow(ax, 5.0, y + 1.05, 8.0, y + 0.3)

    y -= 1.05
    add_box(ax, (3.0, y - 0.45), 4.0, 0.55, "Hard decisions  →  update bit error counters", fc="#E8F4FC", ec="#2E86AB")
    arrow(ax, 2.0, y + 1.0, 4.0, y + 0.55)
    arrow(ax, 5.0, y + 1.0, 5.0, y + 0.55)
    arrow(ax, 8.0, y + 1.0, 6.0, y + 0.55)

    y -= 1.0
    add_box(ax, (3.2, y - 0.4), 3.6, 0.5, "Next trial (loop)", fc="#FFF3E0", ec="#E65100")
    arrow(ax, 5.0, y + 0.9, 5.0, y + 0.4)
    # loop back hint
    ax.annotate("", xy=(1.0, 8.2), xytext=(1.0, 9.5),
                arrowprops=dict(arrowstyle="-|>", color="#666", lw=0.8))
    ax.text(0.4, 8.85, "trial loop", fontsize=6, rotation=90, va="center")

    y -= 0.85
    add_box(ax, (3.0, y - 0.45), 4.0, 0.55, "Next SNR (outer loop)", fc="#FFF3E0", ec="#E65100")
    arrow(ax, 5.0, y + 0.95, 5.0, y + 0.45)

    y -= 0.9
    add_box(ax, (2.8, y - 0.45), 4.4, 0.55, "Compute BER  →  plot BER vs SNR  →  export PNG / CSV", fc="#D4EDDA", ec="#28A745")
    arrow(ax, 5.0, y + 0.9, 5.0, y + 0.45)

    y -= 0.75
    add_box(ax, (3.5, y - 0.35), 3.0, 0.45, "END", fc="#D4EDDA", ec="#28A745")
    arrow(ax, 5.0, y + 0.85, 5.0, y + 0.35)

    fig.tight_layout()
    path = os.path.join(OUT_DIR, "Fig_MonteCarlo_Flowchart.png")
    fig.savefig(path, dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    return path


def make_block_diagram():
    fig, ax = plt.subplots(1, 1, figsize=(11, 6))
    ax.set_xlim(0, 14)
    ax.set_ylim(0, 8)
    ax.axis("off")
    ax.set_title("Fig. X — MIMO IoMT telemetry: system block diagram (simulation)", fontsize=11, fontweight="bold", pad=10)

    # Transmitter row
    add_box(ax, (0.4, 5.5), 1.6, 0.9, "IoMT bit\nsource\n(simulated)", fc="#E8F5E9", ec="#2E7D32")
    add_box(ax, (2.3, 5.5), 1.5, 0.9, "Optional\nLDPC\nencoder", fc="#E3F2FD", ec="#1565C0")
    add_box(ax, (4.1, 5.5), 1.4, 0.9, "BPSK\nmodulator", fc="#E8F4FC", ec="#2E86AB")
    add_box(ax, (5.9, 5.35), 2.2, 1.2, "MIMO channel\ny = Hx + n\n+ AWGN σ²\n+ opt. interf.", fc="#FFF3E0", ec="#E65100")

    arrow(ax, 2.0, 5.95, 2.3, 5.95)
    arrow(ax, 3.8, 5.95, 4.1, 5.95)
    arrow(ax, 5.5, 5.95, 5.9, 5.95)
    ax.text(6.9, 6.85, "H", fontsize=8, ha="center")

    # Split to receivers
    y_rx = 3.0
    add_box(ax, (0.3, y_rx - 0.35), 2.0, 0.75, "ZF detector\n+ decision\n+ opt. LDPC dec.", fc="#E8F4FC", ec="#2E86AB")
    add_box(ax, (2.6, y_rx - 0.35), 2.0, 0.75, "MMSE detector\n+ decision\n+ opt. LDPC dec.", fc="#E8F4FC", ec="#2E86AB")
    add_box(ax, (4.9, y_rx - 0.35), 2.2, 0.75, "AI: MMSE +\nNN refinement\n+ decision", fc="#E3F2FD", ec="#1565C0")
    add_box(ax, (7.4, y_rx - 0.35), 2.0, 0.75, "AI: y-only\nNN detector\n+ decision", fc="#E3F2FD", ec="#1565C0")

    # Arrows from channel down
    for cx in (1.3, 3.6, 6.0, 8.4):
        arrow(ax, 6.95, 5.35, cx, y_rx + 0.4)

    add_box(ax, (4.5, 0.85), 5.0, 0.75, "BER evaluation & comparison (classical vs AI, coded vs uncoded)", fc="#D4EDDA", ec="#28A745")
    for cx in (1.3, 3.6, 6.0, 8.4):
        arrow(ax, cx, y_rx - 0.35, 7.0, 1.6)

    ax.text(7.0, 4.5, "Received y", fontsize=8, ha="center", style="italic")
    ax.text(12.2, 5.8, "CSI: H or Ĥ\n(for mismatch)", fontsize=7, color="#555555")

    fig.tight_layout()
    path = os.path.join(OUT_DIR, "Fig_MIMO_Block_Diagram.png")
    fig.savefig(path, dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    return path


def main():
    try:
        import matplotlib
    except ImportError:
        print("Please install matplotlib: pip install matplotlib")
        return
    p1 = make_flowchart()
    p2 = make_block_diagram()
    print("Saved:")
    print(" ", p1)
    print(" ", p2)


if __name__ == "__main__":
    main()
