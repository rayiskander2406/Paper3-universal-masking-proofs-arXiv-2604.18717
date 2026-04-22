# arXiv v1 metadata — 2604.18717

## Title

From Finite Enumeration to Universal Proof: Ring-Theoretic Foundations for PQC Hardware Masking Verification

## Authors

Ray Iskander, Khaled Kirah

## Abstract

Formal verification of masking in post-quantum cryptographic (PQC) hardware relies on SMT solvers over finite domains. Our prior work established structural dependency analysis at scale [1] and quantified the security margin of partial NTT masking [2]. QANARY, our structural dependency analysis framework, verified 1.17 million cells across 30 modules of the Adams Bridge ML-DSA/ML-KEM accelerator [3, 4], but its core soundness result (Theorem 3.9.1) was machine-checked only at $q = 5$ via $2^{25}$ Boolean wire functions. This left portability to ML-KEM ($q = 3{,}329$, FIPS 203 [5]) and ML-DSA ($q = 8{,}380{,}417$, FIPS 204 [6]) as an open gap. NIST IR 8547 [7] (March 2025) motivates closing such gaps. We present the first machine-checked universal proof of the $r$-free sub-theorem of Theorem 3.9.1: for every $q > 0$, every wire function, and every pair of secrets, value-independence implies identical marginal distributions. The proof, in Lean 4 [8] with Mathlib [9], requires five lines versus $2^{25}$ finite evaluations. It is sorry-free, reducing the trusted base from \{Z3 [10], CVC5 [11], Python\} to the Lean 4 kernel. We provide nine theorems (T1--T6, T1', T3') covering reparametrization, bijectivity, overflow bounds, RNG bias, and a universal non-tightness counterexample for all $q \geq 2$. The results establish commutative ring axioms of $\mathbb{Z}/q\mathbb{Z}$ as the natural abstraction layer for arithmetic masking verification.

_Abstract source: `../../manuscripts/v1.5/arxiv_abstract.txt` (LaTeX-safe, per the learning that Word math notation silently corrupts on arXiv text extract — see `memory/arxiv-abstract-latex-not-ascii.md`)._

## Categories

- Primary: cs.CR (Cryptography and Security)
- Secondary: cs.LO (Logic in Computer Science)

## Comments field text

First arXiv version. Machine-checked Lean 4 + Mathlib proof of the r-free sub-theorem of QANARY Theorem 3.9.1, covering all moduli q > 0. Paper 3 in the Iskander-Kirah PQC hardware masking verification series (Papers 1 and 2 at arXiv:2604.15249 and arXiv:2604.03813).

## MSC-class / ACM-class / journal-ref / DOI

- MSC-class: 68Q60 (specification and verification), 94A60 (cryptography)
- ACM-class: D.2.4 (Software / Program Verification); F.3.1 (Logics and Meanings of Programs / Specifying and Verifying Programs)
- journal-ref: (none — preprint)
- DOI: (none yet — Zenodo deposit pending)
