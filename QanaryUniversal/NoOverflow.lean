/-
  QanaryUniversal.NoOverflow
  ===========================
  Universal version of T4: No-overflow precondition for arithmetic
  reparametrization.

  Paper reference: T4 in Paper 1 (Structural Dependency Analysis),
  formal proof suite, §3.9. See README.md for full citation.

  In the Z3/CVC5 proof, this ensures that the bit-vector URem encoding
  does not wrap around: 1 ≤ (x - s₁ + q) < 2q < 2^w.

  In Lean 4 with ZMod, overflow is impossible by construction (ZMod q
  is the quotient ring Z/qZ, not a bit-vector encoding). However, we
  state the analogous property for completeness and to bridge to the
  bit-vector implementation.

  The key insight: T4 becomes trivial in the algebraic formulation
  because ZMod handles modular arithmetic natively. The overflow
  concern only exists in the bit-vector encoding used by the Z3 proofs
  and the actual hardware.
-/

import QanaryUniversal.Basic

/-! ## T4: No-Overflow for Bit-Vector Encoding

  When implementing arithmetic reparametrization in hardware (or in Z3's
  QF_BV theory), we compute: intermediate = x - s₁ + q (as unsigned integers)
  then take URem(intermediate, q) to get s₀.

  The precondition is: 1 ≤ intermediate < 2q < 2^w

  Lower bound: x ≥ 0 and s₁ < q, so x - s₁ + q ≥ 0 + 0 + q - (q-1) = 1
  Upper bound: x < q and s₁ ≥ 0, so x - s₁ + q < q + q = 2q
  Bit width:   2q < 2^w must hold for the chosen w

  In ZMod, none of this matters — but we prove the natural number
  version for bridging to the implementation. -/

/-- The intermediate value x - s₁ + q (computed in ℕ with the +q shift
    to avoid underflow) is always in [1, 2q). -/
theorem no_overflow_bounds {q : ℕ} (hq : q > 0) (x s₁ : ℕ)
    (hx : x < q) (hs : s₁ < q) :
    1 ≤ x + q - s₁ ∧ x + q - s₁ < 2 * q := by
  constructor
  · omega
  · omega

/-- The intermediate value reduces correctly: (x + q - s₁) % q = (x + q - s₁) mod q,
    and this equals x - s₁ mod q. -/
theorem no_overflow_mod_correct {q : ℕ} (hq : q > 0) (x s₁ : ℕ)
    (hx : x < q) (hs : s₁ < q) :
    (x + q - s₁) % q = (x + (q - s₁)) % q := by
  congr 1
  omega

/-- For ML-KEM: 2 * 3329 < 2^24. -/
theorem mlkem_width_sufficient : 2 * 3329 < 2 ^ 24 := by decide

/-- For ML-DSA (chosen 24-bit encoding width): 2 * 8380417 < 2^24. -/
theorem mldsa_width_sufficient : 2 * 8380417 < 2 ^ 24 := by decide
