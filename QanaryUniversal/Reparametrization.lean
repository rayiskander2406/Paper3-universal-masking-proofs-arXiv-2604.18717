/-
  QanaryUniversal.Reparametrization
  ==================================
  Universal versions of T2 (Boolean) and T3 (Arithmetic)
  reparametrization round-trip lemmas.

  Paper reference: §3.9.2 of Paper 1 (Structural Dependency Analysis).
  See README.md for full citation.

  Prior Z3/CVC5 proofs in Paper 1:
    T2: QF_BV, universal over {0,1}^24 × {0,1}^24
    T3: QF_BV (URem), universal for q=3329 (ML-KEM) and q=8380417 (ML-DSA)

  Lean 4 upgrade (this file):
    T2: Universal over BitVec k for arbitrary k
    T3: Universal over ZMod q for arbitrary q > 0 (uses ring axioms, no bit-vectors)
-/

import QanaryUniversal.Basic

/-! ## T2: Boolean Reparametrization Round-Trip

  For all x, s₁ ∈ {0,1}^k:  (x ⊕ s₁) ⊕ s₁ = x

  This is trivially true from XOR properties, but stating it
  explicitly establishes the pattern for the arithmetic case. -/

theorem bool_reparam_round_trip {k : ℕ} (x s₁ : BitVec k) :
    boolReparam (boolReparam x s₁) s₁ = x := by
  simp [boolReparam, BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

/-! ## T3: Arithmetic Reparametrization Round-Trip

  For all x, s₁ ∈ Z_q:  (x - s₁) + s₁ = x

  In QANARY's Z3 proof, this uses URem on bit-vectors with overflow checks.
  In Lean 4 with Mathlib's ZMod, this is immediate from ring axioms:
  subtraction and addition in ZMod q are modular by construction. -/

/-- T3: Arithmetic reparametrization round-trip.
    Universal over all q > 0 and all x, s₁ ∈ Z_q.
    This is a strict upgrade from the Z3 version which was limited to
    q ∈ {3329, 8380417} with 24-bit overflow checks. -/
theorem arith_reparam_round_trip {q : ℕ} [NeZero q] (x s₁ : ZMod q) :
    arithReparam q x s₁ + s₁ = x := by
  simp [arithReparam, sub_add_cancel]

/-- T3 corollary: the reparametrization is a bijection on Z_q for each
    fixed mask s₁. This is crucial for the marginal-count argument in
    Theorem 3.9.1 — it ensures that as x varies over Z_q, so does s₀. -/
theorem arith_reparam_bijective {q : ℕ} [NeZero q] (s₁ : ZMod q) :
    Function.Bijective (fun x => arithReparam q x s₁) := by
  constructor
  · -- Injective: if x - s₁ = x' - s₁ then x = x'
    intro x x' h
    simp [arithReparam] at h
    exact h
  · -- Surjective: for any s₀, the secret x = s₀ + s₁ maps to s₀
    intro s₀
    exact ⟨s₀ + s₁, by simp [arithReparam]⟩
