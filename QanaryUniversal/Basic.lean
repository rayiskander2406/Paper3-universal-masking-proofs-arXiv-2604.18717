/-
  QanaryUniversal.Basic
  =====================
  Shared imports, notation, and ZMod utilities for the QANARY universal
  proof suite. Extends Mathlib's ZMod with definitions specific to
  masking verification.

  The `ValueIndependent` predicate and `arithReparam` function formalize
  the masking primitives used in Paper 1 (Structural Dependency
  Analysis) and Paper 2 (arXiv:2604.03813). See README.md for full
  citations.
-/

import Mathlib.Data.ZMod.Basic
import Mathlib.Data.ZMod.Defs
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Probability.ProbabilityMassFunction.Constructions

open BigOperators Finset

/-! ## Core Definitions for Masking Verification -/

/-- A wire function maps share pairs (s₀, s₁) to an output value.
    In the r-free sub-theorem, fresh randomness is handled by
    the law of total probability (see bridging argument in T1). -/
def WireFunction (q : ℕ) (β : Type*) := ZMod q → ZMod q → β

/-- Arithmetic reparametrization: given secret x and mask s₁,
    compute share s₀ = (x - s₁) mod q.
    This is the encoding used by QANARY's arithmetic SADC. -/
def arithReparam (q : ℕ) [NeZero q] (x s₁ : ZMod q) : ZMod q :=
  x - s₁

/-- A wire function w is value-independent of the secret x if,
    for every fixed mask s₁, the value of w does not change as x varies.

    Formally: ∀ s₁ x x', w(arithReparam x s₁, s₁) = w(arithReparam x' s₁, s₁)

    This is Definition 3 from the paper.
    Note: this is the r-free version. The full version with fresh
    randomness r follows by the law of total probability. -/
def ValueIndependent {q : ℕ} [NeZero q] {β : Type*}
    (w : WireFunction q β) : Prop :=
  ∀ (s₁ x x' : ZMod q),
    w (arithReparam q x s₁) s₁ = w (arithReparam q x' s₁) s₁

/-- The marginal count of a Boolean wire function for a given secret x,
    counting over all masks s₁ that produce output true.
    c(x) := |{s₁ ∈ Z_q : w(s₀(x, s₁), s₁) = true}| -/
noncomputable def marginalCount {q : ℕ} [NeZero q]
    (w : WireFunction q Bool) (x : ZMod q) : ℕ :=
  (Finset.univ.filter fun s₁ => w (arithReparam q x s₁) s₁).card

/-- Boolean reparametrization for k-bit shares.
    s₀ = x ⊕ s₁ (XOR masking). -/
def boolReparam {k : ℕ} (x s₁ : BitVec k) : BitVec k :=
  x ^^^ s₁
