/-
  QanaryUniversal.ValueIndependence
  ==================================
  The main theorem: Theorem 3.9.1 from Paper 1 (Structural Dependency
  Analysis). See README.md for full citation.

  Value-independence implies first-order distributional security.

  Paper 1 machine-verified Theorem 3.9.1 only for q = 5 via Z3/CVC5
  finite expansion over 2^25 Boolean wire functions. This file states
  and proves the UNIVERSAL version for arbitrary q > 0.

  This is the core contribution of the companion paper.
-/

import QanaryUniversal.Basic
import QanaryUniversal.Reparametrization

open BigOperators Finset

/-! ## Theorem 3.9.1: Value-Independence ⟹ Constant Marginal Count

  The r-free sub-theorem: if a wire function w is value-independent
  of the secret x, then the marginal count c(x) is constant in x.

  c(x) := |{s₁ ∈ Z_q : w(x - s₁, s₁) = true}|

  The key proof idea: value-independence means that for each fixed s₁,
  the map x ↦ w(x - s₁, s₁) is constant. Therefore the indicator
  1[w(x - s₁, s₁) = true] does not depend on x, and summing over s₁
  gives the same count for every x.

  NOTE: This is the r-free sub-theorem (no fresh randomness r). The full
  version with r follows by the law of total probability: if the r-free
  marginal is constant in x for every fixed r, then marginalizing over r
  preserves the property. This bridging step is not formalized here. -/

/-- **Theorem 3.9.1 (Boolean wire, r-free sub-theorem).**
    If w is value-independent of x, then the marginal count c(x) is
    the same for all secrets x, x'.

    Universal over: all q > 0, all wire functions w, all x, x'.

    This is a strict upgrade from T1 which was limited to q=5 and
    2^25 Boolean wire functions via finite expansion. -/
theorem value_independence_implies_constant_marginal
    {q : ℕ} [NeZero q]
    (w : WireFunction q Bool) (hw : ValueIndependent w)
    (x x' : ZMod q) :
    marginalCount w x = marginalCount w x' := by
  unfold marginalCount
  -- The key step: the filter predicate is the same for x and x'
  -- because value-independence makes w(x - s₁, s₁) = w(x' - s₁, s₁) for all s₁
  congr 1
  ext s₁
  simp only [mem_filter, mem_univ, true_and]
  constructor
  · intro h; rw [← hw s₁ x x']; exact h
  · intro h; rw [hw s₁ x x']; exact h

/-! ## Extension to General Output Types

  The Boolean case above extends to any finite output type β.
  Instead of marginal count, we prove that the marginal distribution
  (histogram over all s₁) is constant in x. -/

/-- Marginal histogram: for each output value v, count how many masks
    s₁ produce that output. -/
noncomputable def marginalHistogram {q : ℕ} [NeZero q] {β : Type*} [DecidableEq β]
    (w : WireFunction q β) (x : ZMod q) (v : β) : ℕ :=
  (Finset.univ.filter fun s₁ => w (arithReparam q x s₁) s₁ = v).card

/-- **Theorem 3.9.1 (General output type, r-free).**
    Value-independence implies the full marginal histogram is constant in x.
    This immediately gives I(x; w) = 0 since P(w = v | x) = histogram(x, v) / q
    and histogram is constant. -/
theorem value_independence_implies_constant_histogram
    {q : ℕ} [NeZero q] {β : Type*} [DecidableEq β]
    (w : WireFunction q β) (hw : ValueIndependent w)
    (x x' : ZMod q) (v : β) :
    marginalHistogram w x v = marginalHistogram w x' v := by
  unfold marginalHistogram
  congr 1
  ext s₁
  simp only [mem_filter, mem_univ, true_and]
  exact ⟨fun h => by rw [← hw s₁ x x']; exact h,
         fun h => by rw [hw s₁ x x']; exact h⟩

/-! ## Soundness and Non-Tightness

  Theorem 3.9.1 establishes the sufficient direction:
    Value-independent ⟹ Distributional security (I(x;w) = 0)

  The converse does NOT hold (T6 counterexample): a wire that IS
  value-dependent can still have constant marginal distribution
  (threshold-implementation rebalancing effect).

  This is why SADC labels such wires INSECURE_CONSERVATIVE rather
  than INSECURE — the analysis is sound but not tight. -/

/-- A wire has constant marginal if the histogram does not depend on x.
    This is the distributional security property. -/
def HasConstantMarginal {q : ℕ} [NeZero q] {β : Type*} [DecidableEq β]
    (w : WireFunction q β) : Prop :=
  ∀ (x x' : ZMod q) (v : β), marginalHistogram w x v = marginalHistogram w x' v

/-- Theorem 3.9.1 restated: value-independence implies constant marginal. -/
theorem soundness {q : ℕ} [NeZero q] {β : Type*} [DecidableEq β]
    (w : WireFunction q β) (hw : ValueIndependent w) :
    HasConstantMarginal w :=
  fun x x' v => value_independence_implies_constant_histogram w hw x x' v

/-- **T6 (Universal non-tightness).** The converse of Theorem 3.9.1 is
    false for every q ≥ 2: there exist wires with constant marginal
    that are NOT value-independent. The witness w(s₀, _) = (s₀ = 0)
    works universally — the translation bijection s₁ ↦ s₁ + (x' - x)
    is valid over any ZMod q, and (1 : ZMod q) ≠ 0 when q ≥ 2. -/
theorem converse_fails_universal {q : ℕ} [NeZero q] (hq : 2 ≤ q) :
    ∃ (w : WireFunction q Bool),
      HasConstantMarginal w ∧ ¬ValueIndependent w := by
  refine ⟨fun s₀ _ => decide (s₀ = (0 : ZMod q)), ?_, ?_⟩
  · -- HasConstantMarginal: translation bijection works for any q
    intro x x' v
    unfold marginalHistogram arithReparam
    apply Finset.card_bij (fun s₁ _ => s₁ + (x' - x))
    · intro s₁ hs₁
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hs₁ ⊢
      have : x' - (s₁ + (x' - x)) = x - s₁ := by ring
      rw [this]; exact hs₁
    · intro s₁ _ s₂ _ h
      exact add_right_cancel h
    · intro t₁ ht₁
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at ht₁
      refine ⟨t₁ + (x - x'), Finset.mem_filter.mpr ⟨Finset.mem_univ _, ?_⟩, by ring⟩
      have : x - (t₁ + (x - x')) = x' - t₁ := by ring
      rw [this]; exact ht₁
  · -- ¬ValueIndependent: w(0, 0) = true but w(1, 0) = false when q ≥ 2
    intro h
    haveI : Fact (1 < q) := ⟨by omega⟩
    have h01 := h (0 : ZMod q) (0 : ZMod q) (1 : ZMod q)
    simp only [arithReparam, sub_zero] at h01
    -- h01 : decide True = decide ((1 : ZMod q) = 0)
    rw [show decide True = true from rfl, eq_comm, decide_eq_true_eq] at h01
    -- h01 : (1 : ZMod q) = 0
    exact absurd h01 one_ne_zero
