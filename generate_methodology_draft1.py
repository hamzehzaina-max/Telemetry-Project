"""Generate methodology_draft1.docx — theory + first-person plural (we implemented, we used)."""

from docx import Document
from docx.shared import Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH


def main():
    doc = Document()
    style = doc.styles["Normal"]
    style.font.name = "Calibri"
    style.font.size = Pt(12)

    doc.add_heading("Methodology", 0)

    doc.add_heading("1. System model", level=1)
    doc.add_paragraph(
        "We adopted a narrowband MIMO link with Nt transmit and Nr receive antennas. "
        "We modeled the discrete-time received vector as"
    )
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run("y = H x + n")
    doc.add_paragraph(
        "where x is the transmitted symbol vector (Nt × 1), H is the channel matrix (Nr × Nt), "
        "and n is circularly symmetric complex Gaussian noise with E{n n^H} = σ² I, as we assumed "
        "throughout our simulations."
    )
    doc.add_paragraph(
        "We used BPSK modulation, so each entry of x satisfies xi ∈ {−1, +1} (equivalently mapped from "
        "bits {0, 1}). We related the noise variance σ² to the signal-to-noise ratio (SNR) using a single "
        "consistent power normalization for symbols and channel across all SNR points."
    )

    doc.add_heading("2. Classical detection: ZF and MMSE", level=1)
    doc.add_paragraph(
        "We estimated x (and thus the transmitted bits) from y using linear detectors, assuming we knew "
        "H and the noise statistics (channel state information, CSI)."
    )
    doc.add_paragraph("Zero-forcing (ZF).", style="Heading 3")
    doc.add_paragraph(
        "We implemented ZF by applying the left pseudoinverse of H to cancel inter-stream interference:"
    )
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run("x̂_ZF = H† y")
    doc.add_paragraph(
        "where H† is the Moore–Penrose pseudoinverse. We applied hard decisions by mapping each scalar "
        "estimate to the nearest BPSK constellation point."
    )
    doc.add_paragraph("Minimum mean square error (MMSE).", style="Heading 3")
    doc.add_paragraph(
        "We implemented the linear MMSE receiver, which minimizes E{||x − W y||²} over linear W and yields"
    )
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run("x̂_MMSE = (H^H H + σ² I)^(−1) H^H y")
    doc.add_paragraph(
        "We used the same hard-decision rule as for ZF. Compared with ZF, MMSE includes σ² I in the "
        "matrix inverse, which we relied on to limit noise enhancement when H is ill-conditioned."
    )
    doc.add_paragraph("Channel model (baseline).", style="Heading 3")
    doc.add_paragraph(
        "We modeled Rayleigh fading by drawing the entries of H as zero-mean complex Gaussian random "
        "variables. We modeled AWGN as described above. Where we studied interference, we added an "
        "extra random term to y in line with our simulation setup."
    )

    doc.add_heading("3. AI / ML method (conceptual and mathematical)", level=1)
    doc.add_paragraph(
        "We addressed the project’s AI/ML requirements in three complementary ways, consistent with the "
        "course booklet:"
    )
    doc.add_paragraph(
        "(a) Hybrid refinement. We trained a parametric function fθ(·) (a feedforward neural network) to "
        "refine the MMSE output. We formed features φ from x̂_MMSE (we used stacked real and imaginary "
        "parts) and wrote"
    )
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run("x̃ = fθ( φ(x̂_MMSE) )")
    doc.add_paragraph(
        "We learned θ by minimizing a supervised loss—mean squared error between x̃ and the true x—over "
        "many independent draws of H, n, and SNR."
    )
    doc.add_paragraph(
        "(b) No-CSI learning. For the outstanding extension, we trained a separate mapping gψ(·) that "
        "takes only φ(y), without feeding H explicitly:"
    )
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run("x̃ = gψ( φ(y) )")
    doc.add_paragraph(
        "We compared this detector to MMSE with perfect CSI to illustrate data-driven detection when "
        "explicit channel knowledge is not provided to the network."
    )
    doc.add_paragraph(
        "(c) LDPC coding. We encoded information bits with an LDPC code, mapped coded bits to BPSK "
        "symbols, transmitted them through the same MIMO channel, and after detection we decoded and "
        "compared the bit error rate of coded versus uncoded streams."
    )
    doc.add_paragraph(
        "(d) CSI mismatch. We replaced the true H by an estimate Ĥ = H + E in the ZF/MMSE formulas, "
        "where E models estimation error. We evaluated how BER increased with the severity of mismatch "
        "to study robustness."
    )

    doc.add_heading("4. Performance metric and step-by-step implementation in MATLAB", level=1)
    doc.add_paragraph(
        "We used the bit error rate (BER), defined as the ratio of incorrectly decided bits to the total "
        "number of transmitted bits, estimated by Monte Carlo averaging over many channel and noise "
        "realizations."
    )
    doc.add_paragraph(
        "Below is our step-by-step implementation plan for both classical and AI/ML methods in MATLAB."
    )
    doc.add_paragraph(
        "Baseline (ZF, MMSE, MMSE + NN refiner): We set simulation parameters (e.g., 2×2 MIMO, BPSK, SNR list, "
        "number of training and test samples). We trained the refiner network on MMSE features and targets using "
        "our training routine, then evaluated ZF, MMSE, and MMSE+NN over the SNR grid, recorded BER, and saved "
        "figures and tables from the main baseline script."
    )
    doc.add_paragraph(
        "Outstanding extensions: We ran a separate script that (i) saved baseline BER plots with and without "
        "interference, (ii) compared LDPC-coded versus uncoded MMSE BER, (iii) trained and evaluated a no-CSI "
        "detector from y only, and (iv) swept CSI mismatch levels for MMSE, exporting a summary table."
    )
    doc.add_paragraph("Numbered procedure common to both method families:")
    for step in [
        "Set the random seed for reproducibility; add the project folder to the MATLAB path if needed.",
        "Define Nt, Nr, modulation, SNR vector, and Monte Carlo trial counts.",
        "For AI/hybrid runs, generate training pairs (features and true symbols), train the neural network, and validate convergence.",
        "For each SNR, compute noise variance σ² consistently with the chosen SNR definition.",
        "For each trial, generate bits and symbols x, draw Rayleigh H, form AWGN n (and optional interference), and compute y = Hx + n.",
        "Classical path: compute ZF and MMSE estimates and hard decisions; count bit errors.",
        "AI path: feed MMSE-based features (or y-only features) through the trained network, threshold to bits, and count errors.",
        "Optional: run LDPC encoding/decoding and CSI-mismatch branches as in the outstanding script.",
        "Aggregate BER per SNR, plot BER versus SNR, and export PNG figures and CSV summaries for the report.",
    ]:
        doc.add_paragraph(step, style="List Number")

    doc.add_heading("5. Flowchart of processing steps (§3.4)", level=1)
    doc.add_paragraph(
        "The course template asks for a graphical depiction of input → preprocessing → processing → "
        "reconstruction → evaluation. We map these stages to our telemetry simulation as follows."
    )
    for step in [
        "Input: information bits (standing in for IoMT payload bits in our simulation).",
        "Preprocessing: optional LDPC encoding; mapping bits to BPSK symbols; framing parameters and SNR loop.",
        "Processing: MIMO channel (H), AWGN, optional interference; linear detection (ZF/MMSE) and optional AI stages.",
        "Reconstruction: hard decisions; optional LDPC decoding; optional NN refinement or y-only detection output.",
        "Evaluation: BER computation, Monte Carlo averaging, plots and tables versus SNR.",
    ]:
        doc.add_paragraph(step, style="List Bullet")
    doc.add_paragraph("Prompt for figure generation (flowchart):", style="Heading 3")
    doc.add_paragraph(
        "Draw a vertical flowchart for a BM520 IoMT MIMO MATLAB simulation. Stages in order: (1) Input block: "
        "binary information source. (2) Preprocessing: optional LDPC encoder, BPSK mapping, parameter/SNR initialization. "
        "(3) Processing: generate H and noise, form y = Hx + n, compute ZF and MMSE, branch to optional AI "
        "(MMSE refinement or y-only NN). (4) Reconstruction: decision devices, optional LDPC decoder. "
        "(5) Evaluation: error counters, BER vs SNR plot, export results. Use arrows between boxes; show nested loops "
        "for SNR and trials. No code snippets—labels only."
    )

    doc.add_heading("6. Block diagram (§3.5)", level=1)
    doc.add_paragraph(
        "The course template asks for system components including sensors, preprocessing, compressor, "
        "decompressor, and output. Our work is software-only; we interpret these generically for IoMT telemetry."
    )
    for step in [
        "Sensors / source: abstract IoMT data source represented by random information bits (no physical sensor hardware in simulation).",
        "Preprocessing: optional channel encoding (LDPC), bit-to-symbol mapping (BPSK).",
        "Compressor / channel (interpretation): we do not use source compression; the “compression” stage in the booklet is represented by the channel and transmit chain: MIMO mapping, channel H, AWGN, optional interference.",
        "Decompressor / receiver processing: parallel classical detectors (ZF, MMSE) and AI detectors (MMSE+NN, y-only NN); optional LDPC decoder; CSI mismatch uses Ĥ at the receiver where applicable.",
        "Output: recovered bits/symbols compared to the source; BER and exported figures for the report.",
    ]:
        doc.add_paragraph(step, style="List Bullet")
    doc.add_paragraph("Prompt for figure generation (block diagram):", style="Heading 3")
    doc.add_paragraph(
        "Draw a single high-level block diagram for an IoMT MIMO telemetry simulation. Left to right: "
        "Data source (bits) → optional LDPC encoder → BPSK modulator → MIMO channel block with inputs H, AWGN σ², "
        "optional interference → received y. Split into parallel receiver branches: (A) ZF + decision + optional "
        "LDPC decoder, (B) MMSE + decision + optional LDPC decoder, (C) AI MMSE-refinement, (D) AI y-only detector. "
        "All branches feed a BER performance block. Label classical vs AI clearly. Do not show sensors as physical "
        "devices; label as “IoMT / bit source (simulated).” Style: clean engineering blocks, arrows labeled with y, H, σ²."
    )

    out = r"c:\Telemetry\methodology_draft1.docx"
    doc.save(out)
    print(f"Saved: {out}")


if __name__ == "__main__":
    main()
