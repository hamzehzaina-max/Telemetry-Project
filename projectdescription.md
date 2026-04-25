# BM520 Project Description (Final)

## Chosen Topic
Approach 1: Linear Decoders (ZF/MMSE) with AI refinement.

## Final Scope
- Baseline system uses **2x2 MIMO** and **BPSK** modulation.
- Channel model: Rayleigh fading + AWGN.
- Classical methods: ZF and MMSE.
- AI method: feedforward NN that refines MMSE outputs.

## Baseline Outputs
- BER vs SNR (classical vs ML).
- Noise/interference sensitivity.
- Runtime and rough complexity analysis.

## Outstanding Extensions Completed
1. LDPC coded vs uncoded BER.
2. No-CSI ML detector (NN without explicit channel matrix input).
3. CSI mismatch robustness analysis.

## Generated Outstanding Files
- `outstanding/Baseline_2x2_NoInterference.png`
- `outstanding/Baseline_2x2_WithInterference.png`
- `outstanding/LDPC_vs_Uncoded_MMSE_2x2.png`
- `outstanding/NoCSI_ML_vs_MMSE_2x2.png`
- `outstanding/CSI_Mismatch_Robustness_2x2.png`
- `outstanding/Outstanding_Summary_2x2.csv`

## Main MATLAB Scripts
- `run_project.m` for baseline results.
- `run_outstanding.m` for outstanding extensions.
- `train_nn_refiner.m` and `evaluate_methods.m` as helper functions.

## Short Conclusion
The project satisfies both required methods (classical + AI/ML) and adds all three outstanding enhancements requested in the booklet for Approach 1.