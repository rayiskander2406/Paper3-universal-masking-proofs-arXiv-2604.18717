---
title: "gist.science Summary — Paper 3"
subtitle: "From Finite Enumeration to Universal Proof: Ring-Theoretic Foundations for PQC Hardware Masking Verification"
author:
  - Ray Iskander
  - Khaled Kirah
date: April 2026
---

\ 

**Paper:** "From Finite Enumeration to Universal Proof: Ring-Theoretic Foundations for PQC Hardware Masking Verification"

**Authors:** Ray Iskander, Khaled Kirah

**Series:** Paper 3 of 6 — the algebraic foundations of the QANARY program. Following Paper 1 (Security Margin Analysis, arXiv:2604.03813) and Paper 2 (Structural Dependency Analysis); preceding Paper 4 (butterfly composition), Paper 5 (Barrett 1-Bit Barrier), and Paper 6 (pipeline composition theorems).

**Read time:** ~7 minutes

---

# THE GIST

## The 33 Million Case Problem

Imagine you're a building inspector. You've checked every door in a five-story building and confirmed they're all fireproof. Great. But now someone asks: "What about a 3,329-story building? Or an 8,380,417-story building?" Checking every door in those buildings would take longer than the age of the universe.

That's exactly the position the QANARY verification framework was in after Paper 2. Its core safety guarantee — "if our tool says a wire is secure, it truly leaks nothing" — had been machine-checked by two independent solvers (Z3 and CVC5), but only at a toy modulus of *q* = 5. At that modulus, there are 33,554,432 possible wire functions to check. The solvers checked every single one. Zero disagreements. Strong evidence.

But the actual chips use *q* = 3,329 (ML-KEM, the new encryption standard) and *q* = 8,380,417 (ML-DSA, the new signature standard). At those moduli, the number of wire functions to check has *eleven million digits*. No computer that will ever exist can enumerate them.

## The Wrong Language

Here's the twist: the 33-million-case brute force wasn't necessary because the theorem was hard. It was necessary because the *proof language* was wrong.

Think of it like trying to prove that "reversing a reversal gives you back the original" for any sentence in any language. One approach: write out every possible sentence in every possible language, reverse it twice, check each one. That's what the SMT solvers were doing. The other approach: notice that reversal is its own inverse — that's a structural fact about the operation, not about any particular sentence.

The QANARY soundness theorem has the same character. The secret-mask split *x* = *s*₀ + *s*₁ is just modular addition. Subtracting *s*₁ and adding it back gives you *x*. That's not a property you need to *check* — it's a consequence of what addition *means* in a ring. But SMT solvers work with bit strings and remainders, so they can't see the algebraic structure. They enumerate instead of understanding.

## Five Lines

We rewrote the theorem in Lean 4, a language designed for mathematical proof. In Lean, modular arithmetic (ℤ/*q*ℤ) is a *commutative ring* by construction — overflow is impossible because the type itself enforces modular reduction. The reparametrization (*x* − *s*₁) + *s*₁ = *x* isn't a computation to verify; it's a ring axiom called `sub_add_cancel`.

The result: the core theorem that required 33,554,432 evaluations at *one* modulus now takes **five lines** and covers *every* modulus simultaneously. Every *q* > 0. Every wire function. Every possible output type. One proof, universal, forever.

## Beyond the Core: Nine Theorems, Zero Gaps

The five-line proof is the headline, but the paper delivers a complete suite of nine theorems:

- **Round-trips work** (T2, T3): Both Boolean (XOR) and arithmetic (modular subtraction) masking can be undone — for all bit-widths and all moduli.

- **No collisions** (T3′): The masking map is a bijection, so no two secrets map to the same share pair.

- **No overflow** (T4): Hardware implementations won't wrap around unexpectedly.

- **RNG bias is bounded** (T5): When a random number generator's range doesn't divide evenly by *q*, the resulting bias is at most a factor of 2 — proven for any *q*, with an exact check for ML-KEM.

- **The tool is conservative, not perfect** (T6): For every modulus *q* ≥ 2, there exists a wire that is actually secure but that QANARY flags as potentially insecure. This isn't a bug — it's a mathematical guarantee that the tool errs on the side of caution.

Every theorem is *sorry-free*: 1,739 build tasks completed, zero unfinished proofs, zero errors. The trusted base shrinks from two massive SMT solvers plus a Python runtime to a single compact kernel: the Lean 4 proof checker.

## Why This Matters

Post-quantum cryptography is being deployed *now*. NIST finalized ML-KEM and ML-DSA in August 2024. NIST IR 8547 (March 2025) recommends formal methods for implementation validation. If a chip designer builds hardware for *q* = 3,329 today and the standard changes to *q* = 4,591 tomorrow, every bit-vector proof becomes invalid. The universal proof doesn't care — it works for all *q*, present and future.

The deeper message: the simplicity of the proof is the point. When 33 million cases collapse to five lines, the right reaction isn't "that was easy." It's "we were working in the wrong formalism all along." Ring theory — not bit-vector enumeration — is the natural language for arithmetic masking. And once you speak the right language, the proof writes itself.

\newpage

# TECHNICAL SUMMARY

## Problem Statement

The QANARY structural dependency analysis (SADC) framework verifies masking countermeasures in PQC hardware by checking value-independence of wire functions. The soundness theorem (Theorem 3.9.1 from Paper 2): value-independence of a wire function implies constant marginal distribution, yielding zero mutual information with the secret.

**Finite-domain ceiling.** This theorem was machine-checked by Z3 and CVC5 at *q* = 5 only (2²⁵ Boolean wire functions). Extension to production moduli (*q* = 3,329 for ML-KEM/FIPS 203; *q* = 8,380,417 for ML-DSA/FIPS 204) is structurally impossible via SMT enumeration — the wire space at *q* = 3,329 has 2^(3329²) elements.

**Question.** Can SADC's soundness be established universally, for all *q* > 0, eliminating the finite-domain gap?

## Methodology

- **Formalization in Lean 4 with Mathlib:** Arithmetic masking encoded over ZMod *q* (the quotient ring ℤ/*q*ℤ), where modular arithmetic is definitional — no bit-vector overflow concerns.

- **Proof strategy:** Exploit the algebraic structure (CommRing axioms) to replace finite enumeration with structural reasoning.

- **Trusted computing base:** Lean 4 kernel for T1–T4, T5 bounds, T6; native compiler additionally for T5 ML-KEM instance.

- **Artifact:** 1,739 build tasks, 0 sorry, 0 errors. Lean 4.30.0-rc1, Mathlib commit 322515540d7f. Publicly available at github.com/rayiskander2406/qanary-universal.

## Key Contributions

1. **Universal proof of the *r*-free sub-theorem of Theorem 3.9.1.** For every *q* > 0, every wire function *w* : ℤ_*q* × ℤ_*q* → β (arbitrary output type with decidable equality), and every pair of secrets *x*, *x*′: value-independence implies identical marginal histograms. Five-line proof using `congr`, `ext`, and rewrite from the value-independence hypothesis.

2. **Complete supporting suite (T2–T6).** Boolean reparametrization round-trip (all bit-widths *k*), arithmetic reparametrization round-trip and bijectivity (all *q* > 0), no-overflow bounds bridging to hardware, RNG bias characterization (universal bounds + ML-KEM exact instance), universal non-tightness counterexample (all *q* ≥ 2).

3. **Methodological insight.** The reparametrization identity (*x* − *s*₁) + *s*₁ = *x* is `sub_add_cancel` in CommRing — a ring axiom, not a computational procedure. Bit-vector SAT introduces accidental complexity (URem, overflow guards, width-specific encoding) that obscures the algebraic triviality.

4. **Trusted base reduction.** From {Z3, CVC5, Python runtime} (hundreds of thousands of lines combined) to the Lean 4 kernel (~5,000 lines of C++).

## Key Results

**Theorem 4.1 (Main Result — 5-line proof):**

> For all *q* > 0, all wire functions *w* : ℤ_*q* × ℤ_*q* → β, all secrets *x*, *x*′ ∈ ℤ_*q*, and all outputs *v* ∈ β: if *w* is value-independent, then |{*s*₁ : *w*(*x* − *s*₁, *s*₁) = *v*}| = |{*s*₁ : *w*(*x*′ − *s*₁, *s*₁) = *v*}|.

**Scope comparison:**

| Aspect | Paper 2 (Z3/CVC5) | This Work (Lean 4) |
|---|---|---|
| Modulus coverage | *q* = 5 | All *q* > 0 |
| Wire functions | 2²⁵ Boolean | All *w* : ℤ_*q* × ℤ_*q* → β |
| Trusted base | Z3 + CVC5 + Python | Lean 4 kernel |
| Proof method | Exhaustive enumeration | Ring-theoretic (5 lines) |
| Parameter portability | Re-verify per *q* | Universal |

**T6 (Non-tightness).** The witness *w*(*s*₀, *s*₁) = [*s*₀ = 0] has constant marginal (by translation bijection on ℤ_*q*) but is not value-independent (since 1 ≠ 0 in ℤ_*q* for *q* ≥ 2). This proves SADC's conservatism is inherent, not an implementation artifact.

**T5 (RNG bias).** Universal bounds ⌊*N*/*q*⌋ ≤ count(*r*) ≤ ⌈*N*/*q*⌉ for any *N*, *q* > 0. ML-KEM instance: 12-bit RNG mod 3,329 yields bias ratio exactly 2.

## Significance & Implications

**For FIPS 140-3 certification.** A single kernel-verified proof covers all current and future NIST PQC parameter sets. CMVP laboratories need not re-verify SADC soundness when parameters change.

**For design portability.** Post-standardization parameter changes — updating *q* in response to cryptanalytic advances or adopting new lattice schemes — do not invalidate the soundness guarantee.

**For tool trust.** The qualitative shift from "two complex solvers agree on 33 million instances" to "a compact proof kernel verifies a universally quantified statement" matters for high-assurance applications where the SMT solver itself is part of the attack surface.

**For the field.** The paper provides evidence that ring theory — specifically, the CommRing axioms of ℤ/*q*ℤ — is the natural abstraction layer for arithmetic masking verification. The authors conjecture that NTT butterfly composition preserves first-order probing security via the ring homomorphism structure of NTT stages, stated as a precise open problem for Paper 5.

**Scope limitation.** The formalization covers the *r*-free sub-theorem (deterministic, structural semantics matching SADC). The extension to fresh randomness (*r*-bearing version) follows by the law of total probability and is closed by Paper 4 (`t1_r_bearing` theorem). The conjectured NTT butterfly composition is also proved in Paper 4; Barrett reduction's nonlinear leakage characterization is closed in Paper 5 (the 1-Bit Barrier); and full pipeline composition with fresh inter-stage masking is proved in Paper 6.

---

\ 

*This summary was prepared for gist.science to accompany the full paper. The complete Lean 4 artifact is available at github.com/rayiskander2406/qanary-universal.*
