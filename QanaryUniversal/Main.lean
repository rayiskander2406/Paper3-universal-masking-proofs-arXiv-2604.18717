/-
  QanaryUniversal — Theorem Index
  ================================
  Universal formal proof suite for QANARY's masking verification framework.

  Companion artifact for the paper "Machine-Checked Proofs for Masking
  Verification in Post-Quantum Hardware: From Finite Instances to
  Universal Theorems" (Iskander & Kirah, 2026). See README.md for full
  citation.

  Extends the Z3/CVC5 proof suite from Paper 1 (Structural Dependency
  Analysis) by lifting finite-domain machine checks to universal Lean 4
  + Mathlib proofs.

  Theorem Index:
  ─────────────────────────────────────────────────────────────────
  T1  ValueIndependence.value_independence_implies_constant_marginal
      Theorem 3.9.1 (r-free): value-independence ⟹ constant marginal.
      UNIVERSAL over all q > 0, all wire functions, all x, x'.
      Upgrade from: Z3/CVC5 finite expansion at q=5, 2^25 wires.
      STATUS: PROVEN ✓

  T1' ValueIndependence.value_independence_implies_constant_histogram
      Theorem 3.9.1 (general β): extends T1 to arbitrary output types.
      STATUS: PROVEN ✓

  T2  Reparametrization.bool_reparam_round_trip
      Boolean reparametrization: (x ⊕ s₁) ⊕ s₁ = x.
      UNIVERSAL over BitVec k for arbitrary k.
      Upgrade from: Z3 QF_BV at k=24.
      STATUS: PROVEN ✓

  T3  Reparametrization.arith_reparam_round_trip
      Arithmetic reparametrization: (x - s₁) + s₁ = x in Z_q.
      UNIVERSAL over all q > 0.
      Upgrade from: Z3 QF_BV (URem) at q ∈ {3329, 8380417}.
      STATUS: PROVEN ✓

  T3' Reparametrization.arith_reparam_bijective
      Reparametrization is a bijection for each fixed s₁.
      STATUS: PROVEN ✓

  T4  NoOverflow.no_overflow_bounds
      Overflow bounds: 1 ≤ x + q - s₁ < 2q for x, s₁ < q.
      UNIVERSAL over all q > 0.
      STATUS: PROVEN ✓

  T4a NoOverflow.mlkem_width_sufficient
      ML-KEM: 2 * 3329 < 2^24.
      STATUS: PROVEN ✓

  T4b NoOverflow.mldsa_width_sufficient
      ML-DSA: 2 * 8380417 < 2^24.
      STATUS: PROVEN ✓

  T5a MaskUniformity.mlkem_bias_ratio_is_two
      ML-KEM RNG counts: max = 2, min = 1 for 12-bit → Z_3329.
      STATUS: PROVEN ✓ (native_decide)

  T5b MaskUniformity.mlkem_bias_ratio_eq_two
      ML-KEM max-to-min ratio is exactly 2 (kernel-only).
      STATUS: PROVEN ✓

  T6  ValueIndependence.converse_fails_universal
      Non-tightness: ∀ q ≥ 2, ∃ wire with constant marginal but NOT value-independent.
      UNIVERSAL over all q ≥ 2.
      STATUS: PROVEN ✓ (Finset.card_bij + one_ne_zero)
  ─────────────────────────────────────────────────────────────────

  Zero-sorry proof suite: ALL theorems (T1, T1', T2, T3, T3', T4, T5, T6)
  are kernel-verified with no sorry, admit, or axiom stubs.
-/

import QanaryUniversal.Basic
import QanaryUniversal.Reparametrization
import QanaryUniversal.NoOverflow
import QanaryUniversal.ValueIndependence
import QanaryUniversal.MaskUniformity
