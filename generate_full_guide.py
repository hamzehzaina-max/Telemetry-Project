from docx import Document


def add_heading(doc, text, level=1):
    doc.add_heading(text, level=level)


def add_bullets(doc, items):
    for item in items:
        doc.add_paragraph(item, style="List Bullet")


def main():
    doc = Document()
    doc.add_heading("BM520 Project Full Explanation (A to Z)", 0)
    doc.add_paragraph(
        "Project Theme: Design of Classical and AI-Based MIMO Decoders for IoMT Systems"
    )
    doc.add_paragraph(
        "Chosen Approach: Approach 1 (Linear Decoders: ZF/MMSE) + AI refinement with a simple Neural Network"
    )

    add_heading(doc, "1) What this project is actually about", 1)
    doc.add_paragraph(
        "Your project is a communication-system simulation in MATLAB. You send digital symbols through a noisy wireless channel "
        "and try to recover them at the receiver. You must compare two families of methods:"
    )
    add_bullets(
        doc,
        [
            "Classical methods: ZF and MMSE",
            "AI/ML method: a neural network that refines MMSE output",
        ],
    )
    doc.add_paragraph(
        "The main question is: Which method gives lower BER (Bit Error Rate) across SNR values?"
    )

    add_heading(doc, "2) Why this is related to medical telemetry (IoMT)", 1)
    doc.add_paragraph(
        "Medical devices (wearables, bedside monitors, smart patches) transmit health data wirelessly. "
        "If wireless decoding is poor, bits are corrupted and medical information quality drops. "
        "So your simulation studies reliability of wireless transmission for medical data."
    )
    doc.add_paragraph(
        "Important: For this simple version, you do not need real ECG/EEG waveforms unless your instructor explicitly asks. "
        "Using random bits as payload is valid to evaluate channel-decoder reliability."
    )

    add_heading(doc, "3) The two required methods in simple words", 1)
    add_heading(doc, "3.1 ZF (Zero-Forcing)", 2)
    doc.add_paragraph(
        "ZF uses matrix inversion to cancel interference between transmit antennas. "
        "It is simple but can amplify noise, especially when the channel matrix is ill-conditioned."
    )
    doc.add_paragraph("Formula: x_hat_ZF = pinv(H) * y")

    add_heading(doc, "3.2 MMSE (Minimum Mean Square Error)", 2)
    doc.add_paragraph(
        "MMSE is similar to ZF but includes noise power in the equation. "
        "This makes it more robust in noisy settings."
    )
    doc.add_paragraph("Formula: x_hat_MMSE = (H' * H + sigma2 * I)^(-1) * H' * y")

    add_heading(doc, "3.3 AI/ML method (MMSE + NN)", 2)
    doc.add_paragraph(
        "The neural network is not replacing the whole system. It only takes MMSE estimates and learns small corrections. "
        "This is called a hybrid method and is easier than end-to-end deep models."
    )

    add_heading(doc, "4) Key terms you should know", 1)
    add_bullets(
        doc,
        [
            "MIMO: Multiple transmit and receive antennas.",
            "2x2 MIMO: 2 transmit antennas and 2 receive antennas.",
            "BPSK: simplest modulation, maps bit 0/1 to symbol -1/+1.",
            "Rayleigh fading: random wireless channel model.",
            "AWGN: additive white Gaussian noise.",
            "SNR (dB): signal-to-noise ratio; higher SNR usually means better BER.",
            "BER: fraction of bits decoded incorrectly.",
            "CSI: channel state information. In this project, CSI is assumed known (perfect).",
        ],
    )

    add_heading(doc, "5) What each MATLAB file does", 1)
    add_bullets(
        doc,
        [
            "run_project.m: master script. Sets parameters, trains NN, evaluates BER, plots and prints results.",
            "train_nn_refiner.m: generates training data and trains the feedforward NN.",
            "evaluate_methods.m: computes BER for ZF, MMSE, and MMSE+NN over SNR values.",
        ],
    )

    add_heading(doc, "6) End-to-end workflow (what executes when you run)", 1)
    add_bullets(
        doc,
        [
            "Step A: Set simulation parameters (Nt, Nr, SNR list, train/test sample counts).",
            "Step B: Generate random bits and MIMO channel samples for NN training.",
            "Step C: Compute MMSE estimates and train NN to map MMSE output to true symbols.",
            "Step D: For each SNR point, run Monte-Carlo trials for ZF, MMSE, and MMSE+NN.",
            "Step E: Count bit errors and compute BER for each method.",
            "Step F: Plot BER vs SNR and print BER table.",
        ],
    )

    add_heading(doc, "7) How to run the project", 1)
    add_bullets(
        doc,
        [
            "Open MATLAB.",
            "Set current folder to c:\\Telemetry.",
            "Run command: run_project",
            "Wait for NN training to finish (early stop around epoch 10-20 is normal).",
            "Wait for BER evaluation stage.",
            "Save BER figure as PNG and keep BER table for report.",
        ],
    )

    add_heading(doc, "8) Understanding your current result", 1)
    doc.add_paragraph(
        "Your run already completed successfully and printed BER values from 0 to 20 dB."
    )
    doc.add_paragraph("Observed pattern:")
    add_bullets(
        doc,
        [
            "BER decreases with SNR for all methods (correct behavior).",
            "MMSE outperforms ZF (expected).",
            "MMSE+NN is close to MMSE and sometimes slightly better/worse (normal).",
        ],
    )
    doc.add_paragraph(
        "This is enough to satisfy the assignment requirement of comparing classical and AI methods."
    )

    add_heading(doc, "9) Common issues and fixes", 1)
    add_bullets(
        doc,
        [
            "Training stops at epoch 14: normal (validation early stopping).",
            "Simulation is slow: reduce nTrain and nTestPerSnr in run_project.m.",
            "fitnet not found: install Deep Learning Toolbox.",
            "No BER plot appears: check for runtime errors in Command Window.",
        ],
    )

    add_heading(doc, "10) Fast mode vs final mode", 1)
    doc.add_paragraph("Use these settings during development (fast mode):")
    add_bullets(doc, ["nTrain = 3000", "nTestPerSnr = 800"])
    doc.add_paragraph("Use these settings for final figures (final mode):")
    add_bullets(doc, ["nTrain = 12000", "nTestPerSnr = 4000"])

    add_heading(doc, "11) What to include in your report", 1)
    add_bullets(
        doc,
        [
            "Introduction (problem and motivation for IoMT reliability).",
            "Classical method section (ZF/MMSE equations and logic).",
            "AI/ML method section (NN refinement design).",
            "Simulation setup (2x2 MIMO, BPSK, Rayleigh, AWGN, SNR range).",
            "Results (BER figure + BER table).",
            "Discussion (why MMSE is better than ZF, behavior of MMSE+NN).",
            "Conclusion and future work.",
        ],
    )

    add_heading(doc, "12) What your presentation/video should show", 1)
    doc.add_paragraph(
        "The booklet deliverable means short demo + presentation (usually 6-8 minutes), not a movie-style production."
    )
    add_bullets(
        doc,
        [
            "Slide 1: Objective and problem statement.",
            "Slide 2: System model (Tx -> Channel -> Decoder -> BER).",
            "Slide 3: ZF and MMSE overview.",
            "Slide 4: AI method (MMSE + NN).",
            "Slide 5: BER plot and table.",
            "Slide 6: Conclusion and future work.",
            "Live/recorded demo: run run_project.m and show final outputs.",
        ],
    )

    add_heading(doc, "13) Viva questions you may get", 1)
    add_bullets(
        doc,
        [
            "Why is MMSE usually better than ZF?",
            "What does BER mean physically?",
            "Why did training stop before 60 epochs?",
            "Why is AI result close to MMSE and not dramatically better?",
            "How would you improve this project in future work?",
        ],
    )
    doc.add_paragraph("Suggested short answers:")
    add_bullets(
        doc,
        [
            "MMSE includes noise term, ZF does not.",
            "BER is fraction of wrong bits after decoding.",
            "Training used validation early stopping to avoid overfitting.",
            "Simple NN and simple feature set lead to modest gains.",
            "Use QPSK/16-QAM, larger MIMO, imperfect CSI, or coding.",
        ],
    )

    add_heading(doc, "14) Final checklist before submission", 1)
    add_bullets(
        doc,
        [
            "MATLAB files run without error.",
            "BER figure saved and readable.",
            "BER table included in report.",
            "Classical vs AI comparison clearly written.",
            "References formatted in IEEE style.",
            "Presentation prepared and timed (6-8 minutes).",
        ],
    )

    add_heading(doc, "15) One-paragraph plain summary", 1)
    doc.add_paragraph(
        "You built a MATLAB simulation to test how well different decoders recover transmitted bits in a noisy MIMO channel. "
        "You compared classical ZF and MMSE detectors, then added a small neural network to refine MMSE outputs. "
        "You evaluated BER over SNR, observed that MMSE is better than ZF, and that MMSE+NN performs competitively. "
        "This fulfills the project requirement of implementing both a classical and an AI-based method for IoMT communication reliability."
    )

    out_path = r"c:\Telemetry\BM520_Full_Project_Explanation.docx"
    doc.save(out_path)
    print(f"Saved: {out_path}")


if __name__ == "__main__":
    main()

