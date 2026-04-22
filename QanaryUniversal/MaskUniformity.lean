/-
  QanaryUniversal.MaskUniformity
  ================================
  Universal version of T5: Mask uniformity bias quantification.

  Paper reference: T5 in Paper 1 (Structural Dependency Analysis),
  formal proof suite, Limitation L9 (§6). See README.md for full
  citation.

  When a k-bit RNG produces uniform values on {0, ..., 2^k - 1} and
  reduces modulo q, the resulting distribution on Z_q is biased unless
  q divides 2^k. T5 quantifies this bias for ML-KEM (k=12, q=3329).

  For the universal Theorem 3.9.1, assumption A2 requires the mask s₁
  to be uniform on Z_q. T5 characterizes what happens when this
  assumption is violated by a naive RNG implementation.
-/

import QanaryUniversal.Basic

/-! ## T5: RNG Bias Characterization

  For a k-bit RNG reduced mod q:
  - N = 2^k total values
  - Residue r gets count: ⌈(N - r) / q⌉
  - Max count: ⌈N/q⌉ (for residues 0 ≤ r < N mod q)
  - Min count: ⌊N/q⌋ (for residues N mod q ≤ r < q)
  - Bias ratio: ⌈N/q⌉ / ⌊N/q⌋

  For ML-KEM: N=4096, q=3329
  - ⌈4096/3329⌉ = 2, ⌊4096/3329⌋ = 1
  - Bias ratio = 2
  - Residues 0-766: count 2, probability 2/4096
  - Residues 767-3328: count 1, probability 1/4096 -/

/-- Count of k-bit RNG values that reduce to residue r mod q. -/
def rngResidueCount (N q r : ℕ) : ℕ :=
  (Finset.range N).filter (fun v => v % q = r) |>.card

/-- T5 for ML-KEM: the max residue count is 2 and the min is 1. -/
theorem mlkem_bias_ratio_is_two :
    rngResidueCount 4096 3329 0 = 2 ∧
    rngResidueCount 4096 3329 767 = 1 := by
  native_decide

/-- T5 corollary: the max-to-min bias ratio equals 2 exactly, i.e. the
    most frequent residue appears twice as often as the least frequent.
    Stated as `max = 2 * min` to avoid division over ℕ. -/
theorem mlkem_bias_ratio_eq_two :
    rngResidueCount 4096 3329 0 = 2 * rngResidueCount 4096 3329 767 := by
  obtain ⟨h0, h767⟩ := mlkem_bias_ratio_is_two
  omega

/-- Universal bias bound: for any N and q with q > 0,
    every residue count is at most ⌈N/q⌉. -/
theorem rng_bias_upper_bound (N q : ℕ) (hq : q > 0) (r : ℕ) (hr : r < q) :
    rngResidueCount N q r ≤ (N + q - 1) / q := by
  unfold rngResidueCount
  rw [← Finset.card_range ((N + q - 1) / q)]
  apply Finset.card_le_card_of_injOn (· / q)
  · -- v / q maps into Finset.range ((N + q - 1) / q)
    intro v hv
    simp only [Finset.mem_coe, Finset.mem_filter, Finset.mem_range] at hv
    simp only [Finset.mem_coe, Finset.mem_range]
    have hvN := hv.1
    have hN : 0 < N := by omega
    have step1 : v / q ≤ (N - 1) / q := Nat.div_le_div_right (by omega)
    -- (N + q - 1) / q = (N - 1 + q) / q = (N - 1) / q + 1
    have step2 : (N + q - 1) / q = (N - 1) / q + 1 := by
      rw [show N + q - 1 = N - 1 + q from by omega, Nat.add_div_right (N - 1) hq]
    omega
  · -- InjOn: v₁ % q = v₂ % q and v₁ / q = v₂ / q implies v₁ = v₂
    intro v₁ hv₁ v₂ hv₂ heq
    simp only [Finset.mem_coe, Finset.mem_filter] at hv₁ hv₂
    -- heq : v₁ / q = v₂ / q (after beta reduction)
    change v₁ / q = v₂ / q at heq
    have h1 := Nat.div_add_mod v₁ q  -- q * (v₁ / q) + v₁ % q = v₁
    have h2 := Nat.div_add_mod v₂ q  -- q * (v₂ / q) + v₂ % q = v₂
    rw [hv₁.2, heq] at h1  -- h1: q * (v₂ / q) + r = v₁
    rw [hv₂.2] at h2        -- h2: q * (v₂ / q) + r = v₂
    linarith

/-- Universal bias lower bound: for any N ≥ q and q > 0,
    every residue count is at least ⌊N/q⌋. -/
theorem rng_bias_lower_bound (N q : ℕ) (hq : q > 0) (hNq : N ≥ q) (r : ℕ) (hr : r < q) :
    N / q ≤ rngResidueCount N q r := by
  unfold rngResidueCount
  rw [← Finset.card_range (N / q)]
  apply Finset.card_le_card_of_injOn (fun k => r + k * q)
  · -- r + k * q lands in the filter set
    intro k hk
    simp only [Finset.mem_coe, Finset.mem_range] at hk
    show r + k * q ∈ ↑((Finset.range N).filter (fun v => v % q = r))
    simp only [Finset.mem_filter, Finset.mem_range]
    constructor
    · -- r + k * q < N
      have h1 : k * q + q ≤ N := by
        have h2 : (k + 1) * q ≤ N :=
          calc (k + 1) * q ≤ (N / q) * q := Nat.mul_le_mul_right q (by omega)
            _ ≤ N := Nat.div_mul_le_self N q
        linarith [show (k + 1) * q = k * q + q from by ring]
      linarith
    · -- (r + k * q) % q = r
      rw [show r + k * q = r + q * k from by ring]
      rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hr]
  · -- Injective
    intro k₁ _ k₂ _ h
    change r + k₁ * q = r + k₂ * q at h
    have hmul : q * k₁ = q * k₂ := by linarith
    exact Nat.eq_of_mul_eq_mul_left hq hmul

/-- When q divides N exactly, the mask is perfectly uniform. -/
theorem rng_uniform_when_divides (N q : ℕ) (hq : q > 0) (hdvd : q ∣ N) (r : ℕ) (hr : r < q) :
    rngResidueCount N q r = N / q := by
  rcases Nat.eq_zero_or_pos N with rfl | hN
  · simp [rngResidueCount]
  · apply Nat.le_antisymm
    · -- ≤ N/q: upper bound gives ≤ ⌈N/q⌉, and ⌈N/q⌉ = N/q when q ∣ N
      have hub := rng_bias_upper_bound N q hq r hr
      suffices h : (N + q - 1) / q = N / q from h ▸ hub
      obtain ⟨d, rfl⟩ := hdvd
      rw [show q * d + q - 1 = (q - 1) + q * d from by omega]
      rw [Nat.add_mul_div_left (q - 1) d hq, Nat.div_eq_of_lt (by omega : q - 1 < q)]
      simp [Nat.mul_div_cancel_left d hq]
    · exact rng_bias_lower_bound N q hq (Nat.le_of_dvd hN hdvd) r hr
