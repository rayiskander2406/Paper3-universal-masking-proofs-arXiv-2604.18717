# QanaryUniversal

**Universal Lean 4 Proof Suite for PQC Hardware Masking Verification**

[![Lean 4](https://img.shields.io/badge/Lean_4-v4.30.0--rc1-blue)](https://lean-lang.org)
[![Mathlib](https://img.shields.io/badge/Mathlib-322515540d7f-green)](https://github.com/leanprover-community/mathlib4)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Sorry-Free](https://img.shields.io/badge/sorry-0-brightgreen)]()
[![arXiv](https://img.shields.io/badge/arXiv-2604.18717-b31b1b.svg)](https://arxiv.org/abs/2604.18717)

Machine-checked universal proofs for the soundness of arithmetic masking
verification in post-quantum cryptographic (PQC) hardware.

This is the artifact repository for:

> R. Iskander, K. Kirah. "From Finite Enumeration to Universal Proof:
> Ring-Theoretic Foundations for PQC Hardware Masking Verification."
> [arXiv:2604.18717](https://arxiv.org/abs/2604.18717), 2026.

The theorems proved here close the finite-domain gap left open in two
prior papers in this series:

- **Paper 1** — R. Iskander, K. Kirah. "Structural Dependency Analysis
  for Masked NTT Hardware: Scalable Pre-Silicon Verification of
  Post-Quantum Cryptographic Accelerators."
  [arXiv:2604.15249](https://arxiv.org/abs/2604.15249), 2026.
  *Introduces the core soundness theorem (Theorem 3.9.1) and
  machine-checks it at modulus q = 5 only, via exhaustive enumeration
  of 2^25 Boolean wire functions.*
- **Paper 2** — R. Iskander, K. Kirah. "Partial Number Theoretic
  Transform Masking in Post-Quantum Cryptography (PQC) Hardware: A
  Security Margin Analysis."
  [arXiv:2604.03813](https://arxiv.org/abs/2604.03813), 2026. *Uses
  Theorem 3.9.1 as a premise in its security margin analysis and
  re-checks it at q = 5 in that artifact's proof suite.*

This repository lifts Theorem 3.9.1 (r-free sub-theorem) to universal
Lean 4 + Mathlib proofs valid for all q > 0, eliminating the q = 5
ceiling.

## Theorem Index

| ID | Statement | Domain | Lean Identifier | File |
|----|-----------|--------|-----------------|------|
| T1 | Value-independence implies constant marginal (Bool) | All q > 0 | `value_independence_implies_constant_marginal` | `ValueIndependence.lean` |
| T1' | Value-independence implies constant histogram (general beta) | All q > 0 | `value_independence_implies_constant_histogram` | `ValueIndependence.lean` |
| T2 | Boolean reparametrization round-trip | All k | `bool_reparam_round_trip` | `Reparametrization.lean` |
| T3 | Arithmetic reparametrization round-trip | All q > 0 | `arith_reparam_round_trip` | `Reparametrization.lean` |
| T3' | Arithmetic reparametrization is bijective | All q > 0 | `arith_reparam_bijective` | `Reparametrization.lean` |
| T4 | No-overflow bounds for bit-vector encoding | All q > 0 | `no_overflow_bounds` | `NoOverflow.lean` |
| T4a | ML-KEM width sufficient (2*3329 < 2^24) | Concrete | `mlkem_width_sufficient` | `NoOverflow.lean` |
| T4b | ML-DSA width sufficient (2*8380417 < 2^24) | Concrete | `mldsa_width_sufficient` | `NoOverflow.lean` |
| T5a | ML-KEM RNG max count 2, min count 1 (q=3329, 12-bit) | q=3329 | `mlkem_bias_ratio_is_two` | `MaskUniformity.lean` |
| T5b | ML-KEM max-to-min bias ratio is exactly 2 | q=3329 | `mlkem_bias_ratio_eq_two` | `MaskUniformity.lean` |
| T5+ | Universal RNG bias upper/lower bounds | All q > 0 | `rng_bias_upper_bound`, `rng_bias_lower_bound` | `MaskUniformity.lean` |
| T5= | Uniform when q divides N | All q > 0 | `rng_uniform_when_divides` | `MaskUniformity.lean` |
| T6 | Non-tightness: converse of T1 fails for all q >= 2 | All q >= 2 | `converse_fails_universal` | `ValueIndependence.lean` |

The table above lists the 13 headline Lean identifiers. `reproduce.py`
also enforces the presence of two helper lemmas — `soundness`
(`ValueIndependence.lean`, restates T1' as a `HasConstantMarginal`
conclusion) and `no_overflow_mod_correct` (`NoOverflow.lean`, modular
reduction correctness) — for a total of **16 tracked identifiers**.

All theorems and lemmas are **sorry-free** and **kernel-verified** (T5a
uses `native_decide` for the q=3329 ML-KEM instance; all others,
including T5b, use kernel-only tactics).

## Building

Requires [elan](https://github.com/leanprover/elan) (Lean toolchain
manager).

```bash
# Install elan (if not already installed)
curl https://elan.lean-lang.org/elan-init.sh -sSf | sh

# Clone and build
git clone https://github.com/rayiskander2406/qanary-universal-masking-proofs-arXiv-2604.18717.git
cd qanary-universal-masking-proofs-arXiv-2604.18717
lake build
```

First build downloads Mathlib (~30 minutes). Subsequent builds are
incremental.

## Reproduction

```bash
# Full verification: build + zero-sorry scan + theorem check (~30 min cold, <1 min warm)
python3 reproduce.py

# Quick check: skip build, verify existing artifacts (<5 seconds)
python3 reproduce.py --check
```

The script enforces the following pass gates:

| # | Check | Expected |
|---|-------|----------|
| 1 | `lean-toolchain` exists and pins `leanprover/lean4:` | pass |
| 2 | `lakefile.lean` pins Mathlib to commit `322515540d7f` | pass |
| 3 | `lake build` exits with code 0 (skipped with `--check`) | pass |
| 4 | Zero `sorry` occurrences in tracked `.lean` sources | 0 found |
| 5 | Zero `admit` occurrences in tracked `.lean` sources | 0 found |
| 6 | All 16 expected theorem identifiers present in correct files | 16/16 |
| 7 | Repository structure complete (16 required files) | 16/16 |
| 8 | No `.docx`, `.tex`, `.bib`, `.pdf` files tracked in git | clean |
| 9 | No AI attribution tokens in tracked sources | 0 found |

Any failure prints a detailed `[FAIL]` line and returns non-zero exit code.

## Project Structure

```
QanaryUniversal/
  Basic.lean              -- Definitions: WireFunction, ValueIndependent,
                             arithReparam, boolReparam, marginalCount,
                             marginalHistogram
  ValueIndependence.lean  -- T1, T1', soundness theorem, T6 counterexample
  Reparametrization.lean  -- T2 (Boolean), T3 (Arithmetic), T3' (Bijection)
  NoOverflow.lean         -- T4, T4a (ML-KEM), T4b (ML-DSA)
  MaskUniformity.lean     -- T5 (ML-KEM instance), T5+ (universal bounds)
  Main.lean               -- Top-level imports and theorem index
paper/
  arxiv/v1/               -- Frozen bytes of the arXiv:2604.18717v1 submission
                             (manuscript.docx + OpenTimestamps proof +
                             rendered PDF + metadata)
```

## Key Insight

The Z3/CVC5 proof at q=5 required enumerating 2^25 = 33,554,432
Boolean wire functions. The Lean 4 proof of the same theorem requires
five lines:

```lean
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
```

The brevity follows from `ZMod q` being a commutative ring where
modular arithmetic is definitional. The reparametrization `s₀ = x - s₁`
is a ring identity (`sub_add_cancel`), not a computational procedure.

## Scope and Limitations

- **r-free sub-theorem.** T1 proves the version without fresh
  randomness. The extension via the law of total probability is a
  standard argument deferred to future work.
- **First-order masking only.** The current suite covers d=1 (two
  shares).
- **Standard probing model.** No glitch-extended model.

## Reproducibility Notes

- **Pinned toolchain.** `lean-toolchain` pins `leanprover/lean4:v4.30.0-rc1`
  and `lakefile.lean` pins Mathlib to commit `322515540d7f`. Builds are
  bit-reproducible up to Lean's kernel output.
- **Cold build time.** First `lake build` downloads Mathlib and its
  transitive dependencies (~1.3 GB, ~25-40 minutes depending on network
  and CPU). Subsequent incremental builds complete in under 30 seconds.
- **Cache re-use.** `lake exe cache get` populates the pre-built Mathlib
  olean cache (~4 GB) and reduces cold build time to under 5 minutes.
- **Disk footprint.** Full build tree (`.lake/`) is ~6.9 GB. The source
  artifact itself is ~45 KB of Lean + metadata.
- **Native decide.** Theorem T5 uses `native_decide` for the ML-KEM
  12-bit / q=3329 instance. This compiles a decision procedure to native
  code; trusting T5 also means trusting the Lean native code generator
  for that one theorem. T5+/T5= (universal bounds) use only the kernel.
- **Platform.** Verified on macOS (Apple Silicon and Intel) and Linux
  x86_64. Windows is expected to work via WSL2.
- **Python version.** `reproduce.py` is Python 3 standard library only;
  no external packages required.

## Design Document

See [DESIGN.md](DESIGN.md) for the proof strategy, theorem-by-theorem
progression from finite SMT to universal Lean, and a discussion of
open questions (r-bearing extension, Shannon entropy formalization,
Boolean masking as a special case).

## arXiv Submission

The frozen bytes uploaded to arXiv:2604.18717v1 on 2026-04-22 are
preserved under `paper/arxiv/v1/`:

- `manuscript.docx` — exact bytes submitted to arXiv
- `manuscript.docx.ots` — OpenTimestamps (Bitcoin-anchored) provenance proof
- `arxiv_rendered.pdf` — PDF as rendered by arXiv
- `arxiv_metadata.md` — title, abstract, categories, comments field text
- `CHANGES.md` — version history

## Citation

If you use this artifact, please cite the paper:

```bibtex
@article{IskanderKirah2026UniversalMasking,
  author  = {Ray Iskander and Khaled Kirah},
  title   = {From Finite Enumeration to Universal Proof:
             Ring-Theoretic Foundations for PQC Hardware
             Masking Verification},
  journal = {arXiv preprint},
  year    = {2026},
  eprint  = {2604.18717},
  archivePrefix = {arXiv},
  primaryClass  = {cs.CR},
}
```

See [CITATION.cff](CITATION.cff) for the machine-readable citation.

## License

MIT. See [LICENSE](LICENSE).

## Authors

Ray Iskander (Verdict Security), Khaled Kirah (Ain Shams University)
