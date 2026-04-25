from docx import Document
from pptx import Presentation


def add_bullets_doc(doc, lines):
    for line in lines:
        doc.add_paragraph(line, style="List Bullet")


def build_report(path: str) -> None:
    doc = Document()
    doc.add_heading("BM520 Final Report (2x2 Baseline + Outstanding)", 0)
    doc.add_paragraph("Title: Classical and AI-Based MIMO Decoders for IoMT")
    doc.add_paragraph("Course: BM5201 Medical Telemetry")
    doc.add_paragraph("Baseline Configuration: 2x2 MIMO, BPSK")

    doc.add_heading("1. Objective", level=1)
    doc.add_paragraph(
        "This project compares classical ZF/MMSE decoders with an AI-assisted neural-network refiner in a 2x2 MIMO wireless channel for IoMT reliability analysis."
    )

    doc.add_heading("2. Methods", level=1)
    add_bullets_doc(
        doc,
        [
            "Classical method: ZF and MMSE detection.",
            "AI method: MMSE + feedforward neural network refinement.",
            "Channel model: Rayleigh fading + AWGN; additional interference scenario.",
            "Performance metric: BER vs SNR (0:2:20 dB).",
        ],
    )

    doc.add_heading("3. Baseline Results (2x2)", level=1)
    doc.add_paragraph("Use these generated figures:")
    add_bullets_doc(
        doc,
        [
            "outstanding/Baseline_2x2_NoInterference.png",
            "outstanding/Baseline_2x2_WithInterference.png",
        ],
    )
    doc.add_paragraph(
        "Observation: MMSE is consistently better than ZF; MMSE+NN is close to MMSE and stays competitive."
    )

    doc.add_heading("4. Outstanding Extensions", level=1)
    doc.add_paragraph("The following required outstanding tasks were implemented:")
    add_bullets_doc(
        doc,
        [
            "LDPC coding and coded-vs-uncoded BER comparison.",
            "No-CSI ML detection (NN uses received signal only, no explicit channel matrix).",
            "Robustness analysis under CSI mismatch.",
        ],
    )
    doc.add_paragraph("Use these generated figures:")
    add_bullets_doc(
        doc,
        [
            "outstanding/LDPC_vs_Uncoded_MMSE_2x2.png",
            "outstanding/NoCSI_ML_vs_MMSE_2x2.png",
            "outstanding/CSI_Mismatch_Robustness_2x2.png",
        ],
    )
    doc.add_paragraph("Use this table file in appendix/results:")
    add_bullets_doc(doc, ["outstanding/Outstanding_Summary_2x2.csv"])

    doc.add_heading("5. Key Quantitative Notes from Outstanding Run", level=1)
    add_bullets_doc(
        doc,
        [
            "LDPC-coded MMSE outperforms uncoded MMSE at medium/high SNR.",
            "No-CSI NN detector is significantly weaker than MMSE with perfect CSI (expected).",
            "Increasing CSI mismatch degrades MMSE BER, confirming robustness sensitivity.",
        ],
    )

    doc.add_heading("6. Requirement Coverage", level=1)
    add_bullets_doc(
        doc,
        [
            "ZF/MMSE implemented using matrix inversion and linear filtering: DONE.",
            "BER vs SNR comparison (classical vs ML): DONE.",
            "Runtime/complexity and sensitivity analysis included in baseline scripts: DONE.",
            "Outstanding items (LDPC, no-CSI ML, CSI mismatch): DONE.",
        ],
    )

    doc.add_heading("7. Conclusion", level=1)
    doc.add_paragraph(
        "The 2x2 baseline demonstrates correct and stable decoder behavior, with MMSE outperforming ZF and NN providing AI-assisted refinement. Outstanding extensions further demonstrate coding gain, no-CSI learning challenges, and CSI mismatch robustness trends."
    )

    doc.save(path)


def add_bullets_slide(slide, lines):
    body = slide.shapes.placeholders[1].text_frame
    body.clear()
    for i, line in enumerate(lines):
        p = body.paragraphs[0] if i == 0 else body.add_paragraph()
        p.text = line


def build_slides(path: str) -> None:
    prs = Presentation()

    s = prs.slides.add_slide(prs.slide_layouts[0])
    s.shapes.title.text = "BM520 Final Presentation"
    s.placeholders[1].text = "2x2 Baseline + Outstanding Extensions"

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Project Setup"
    add_bullets_slide(
        s,
        [
            "Baseline: 2x2 MIMO, BPSK, Rayleigh + AWGN",
            "Classical decoders: ZF and MMSE",
            "AI decoder: MMSE + NN refinement",
            "Metric: BER vs SNR",
        ],
    )

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Baseline Results (2x2)"
    add_bullets_slide(
        s,
        [
            "Use figure: Baseline_2x2_NoInterference.png",
            "Use figure: Baseline_2x2_WithInterference.png",
            "MMSE outperforms ZF",
            "MMSE+NN remains close to MMSE",
        ],
    )

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Outstanding 1: LDPC Coding"
    add_bullets_slide(
        s,
        [
            "Added LDPC-coded transmission pipeline",
            "Compared coded vs uncoded MMSE BER",
            "Use figure: LDPC_vs_Uncoded_MMSE_2x2.png",
        ],
    )

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Outstanding 2: No-CSI ML"
    add_bullets_slide(
        s,
        [
            "Trained NN without explicit channel knowledge",
            "Compared against MMSE with perfect CSI",
            "Use figure: NoCSI_ML_vs_MMSE_2x2.png",
        ],
    )

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Outstanding 3: CSI Mismatch Robustness"
    add_bullets_slide(
        s,
        [
            "Injected channel-estimation mismatch levels",
            "Measured BER degradation trend",
            "Use figure: CSI_Mismatch_Robustness_2x2.png",
        ],
    )

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Files Produced for Submission"
    add_bullets_slide(
        s,
        [
            "5 figures in outstanding folder",
            "Outstanding_Summary_2x2.csv table",
            "MATLAB scripts: run_project.m and run_outstanding.m",
        ],
    )

    s = prs.slides.add_slide(prs.slide_layouts[1])
    s.shapes.title.text = "Conclusion"
    add_bullets_slide(
        s,
        [
            "All required baseline items completed",
            "All requested outstanding items completed",
            "2x2 setup used consistently for final reporting",
        ],
    )

    prs.save(path)


if __name__ == "__main__":
    build_report(r"c:\Telemetry\BM520_Report_Final.docx")
    build_slides(r"c:\Telemetry\BM520_Presentation_Final.pptx")
    print("Generated final DOCX and PPTX successfully.")

