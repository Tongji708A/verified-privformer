# Verified PrivFormer ReLU-Attention Honest-Majority 3PC Transformer Inference in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-privformer/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-privformer/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *PrivFormer: Privacy-Preserving Transformer with MPC* by Yoshimasa Akimoto, Kazuto Fukuchi, Youhei Akimoto, and Jun Sakuma (8th IEEE European Symposium on Security and Privacy — IEEE EuroS&P 2023, pp. 392–410), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PrivFormer** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Non-Negativity & Strict Zero-Divide Immunity of `ε`-Regularized ReLU-Attention (`ReLUAttentionSimplexBound.lean`)**: Proves `0 < ∑ max(0, s_j) + ε` for all `ε > 0` even when all `s_j < 0`.
- **Exact `3`-Way Local Cross-Term Decomposition of Replicated `3PC` Multiplication (`Replicated3PCSinglePartyPrivacy.lean`)**: Proves `(x0+x1+x2)(y0+y1+y2) = (x0*y0+x0*y1+x1*y0) + (x1*y1+x1*y2+x2*y1) + (x2*y2+x2*y0+x0*y2)` over any `CommRing`.
- **`1` Ring Element Per Party Communication Law (`ConstantRoundDivSqrtFusion.lean`)**: Verifies `3` ring elements total per `3PC` multiplication vs Beaver-triple preprocessing.
- **All-Negative Row `ε = 0` Zero-Denominator & `2`-of-`3` Collusion Exposure Counterexamples (`PrivFormerSoundnessExtractor.lean`)**: Machine-checks `max 0 (-3) + max 0 (-1) = 0` and `(x0, x1) ∪ (x1, x2) ↦ x0 + x1 + x2`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PrivFormer's EuroS&P'23 ReLU-attention replacement (`replacing `exp(s_i)` with `max(0, s_i)` in `3`-party replicated secret sharing over `ℤ_{2^{64}}` where `MSB` sign test costs only `O(log k)` parallel prefix rounds!`!): proving `0 ≤ ReLU(s_i)` and exact bounded unit-sub-simplex sum `0 ≤ ∑_i ReLU(s_i) / (∑_j ReLU(s_j) + ε) < 1` for `ε > 0`! | `relu_nonneg_all`, `eps_regularized_relu_row_denominator_strictly_positive`, `eps_regularized_relu_coord_strictly_below_denominator` | [`ReLUAttentionSimplexBound.lean`](VerifiedPrivFormer/ReLUAttentionSimplexBound.lean) |
| PrivFormer's Araki-Furukawa-Ohara-style `2`-out-of-`3` replicated secret sharing (`P_0` holds `(x_0, x_1)`, `P_1` holds `(x_1, x_2)`, `P_2` holds `(x_2, x_0)` with `x = x_0 + x_1 + x_2`): proving `1`-multiplication local cross-term expansion `(x_0+x_1+x_2)(y_0+y_1+y_2) = ∑_{i=0}^2 (x_i y_i + x_i y_{i+1} + x_{i+1} y_i)` (`1` ring element sent per party!) and exact `1`-corruption information-theoretic privacy! | `replicated_3pc_nine_term_local_partition`, `single_party_view_hides_secret_via_missing_third_share_bijection`, `missing_third_share_unique` | [`Replicated3PCSinglePartyPrivacy.lean`](VerifiedPrivFormer/Replicated3PCSinglePartyPrivacy.lean) |
| PrivFormer's LayerNorm + Attention inverse-square-root and reciprocal round budget over `ℤ_{2^{64}}`: replacing `exp` + `div` with `ReLU` + `1` Newton-Goldschmidt reciprocal cuts per-token attention communication! | `replicated_3pc_sends_3_ring_elements_total_per_multiplication`, `log2_64_parallel_prefix_msb_rounds_beats_64_sequential_ripple_carry_rounds`, `one_masked_ring_element_per_party_and_zero_beaver_triples` | [`ConstantRoundDivSqrtFusion.lean`](VerifiedPrivFormer/ConstantRoundDivSqrtFusion.lean) |
| TWO EuroS&P'23 counterexamples: (1) **Omitting `ε > 0` in `ReLU(s_i) / (∑ ReLU(s_j) + ε)` Triggers `0 / 0` Undefined Division Whenever All Row Scores Are Negative (`s_j ≤ 0`), Whereas `exp(s_j) > 0` Never Vanished!**, and (2) **Collusion of `2` Parties in `3`-Party Replicated Sharing Reconstructs All `3` Shares `(x_0, x_1, x_2)` Completely!** | `all_negative_attention_scores_yield_zero_relu_sum_without_epsilon`, `epsilon_one_makes_all_negative_relu_denominator_positive`, `two_colluding_parties_in_3pc_recover_exact_secret` | [`PrivFormerSoundnessExtractor.lean`](VerifiedPrivFormer/PrivFormerSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why `ReLU`-Attention MUST Add `+ε` in the Denominator Whereas `Softmax` Did Not! ([`PrivFormerSoundnessExtractor.lean`](VerifiedPrivFormer/PrivFormerSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In standard `Softmax`, `exp(s_j) > 0` for all finite `s_j`, so `∑_j exp(s_j) > 0` is guaranteed. What happens when `exp` is replaced by `ReLU(s) = max(0, s)`?
   - **Our Solution**: If every key in a row has negative dot product `Q_i · K_j^T ≤ 0`, then `∑_j ReLU(s_j) = 0`, causing a catastrophic `0 / 0` division fault in MPC! Adding `+ε` (`ε > 0`) guarantees a strictly positive denominator and cleanly outputs uniform `0` attention for all-negative rows!
2. **Why Replicated `3PC` Multiplies Two Secrets by Sending Only `1` Ring Element Per Party ([`Replicated3PCSinglePartyPrivacy.lean`](VerifiedPrivFormer/Replicated3PCSinglePartyPrivacy.lean))**:
   - **Open Problem During Verification**: Expanding `(x_0+x_1+x_2)(y_0+y_1+y_2)` produces `9` cross-terms — yet each party `P_i` holding `(x_i, x_{i+1}, y_i, y_{i+1})` can locally compute `3` of those `9` terms (`x_i y_i + x_i y_{i+1} + x_{i+1} y_i`), partitioning all `9` terms cleanly across `P_0, P_1, P_2`!

## Scope

This repository mechanizes PrivFormer's `ε`-regularized ReLU-attention positivity, `3PC` replicated `9`-term multiplication partition and single-party privacy, and all-negative `ε=0` zero-divide / `2`-party collusion counterexamples.

## Axiom Audit

[`VerifiedPrivFormer/Audit/Axioms.lean`](VerifiedPrivFormer/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPrivFormer/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_privformer,
  author       = {Xu, Hao},
  title        = {{Verified PrivFormer}: A {Lean~4} Formalization of ReLU-Normalized Attention (`ReLU(Q K^T / √d)_i / (∑_j ReLU(Q K^T / √d)_j + ε)` Eliminating MPC Exponential Circuits via Fast Ring `Z_{2^k}` MSB Sign Extraction!), Replicated `3`-Party `(x_1, x_2, x_3)` Zero-Leakage Pairwise Share View (`x = x_1 + x_2 + x_3` Where Any Single Party Holding `(x_i, x_{i+1})` Has Uniform Missing Share `x_{i+2}`!), and Unregularized All-Negative ReLU Row Zero-Divide Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-privformer}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *PrivFormer: Privacy-Preserving Transformer with MPC* by Yoshimasa Akimoto, Kazuto Fukuchi, Youhei Akimoto, and Jun Sakuma (8th IEEE European Symposium on Security and Privacy — IEEE EuroS&P 2023, pp. 392–410). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
