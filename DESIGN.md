# Design Notes: Universal Mechanization of Value-Independence for PQC Masking

This is the design document for the Lean 4 artifact accompanying
arXiv:2604.18717 ("From Finite Enumeration to Universal Proof:
Ring-Theoretic Foundations for PQC Hardware Masking Verification").
It documents theorem statements, the q=5 → universal lift, proof
strategy, Mathlib dependencies, and known gaps.

## The Precise Theorem Statement

### Theorem 3.9.1 (Universal, Arithmetic Masking)

Let q be a positive natural number. Let w : Z_q x Z_q -> beta be a wire
function for any type beta. Define arithmetic reparametrization:

    s_0(x, s_1) := x - s_1    (in Z_q)

**Definition (Value-Independence):**
w is value-independent of x if:

    forall s_1 x x' : Z_q,  w(x - s_1, s_1) = w(x' - s_1, s_1)

**Theorem:** If w is value-independent, then for all x, x' in Z_q and
all v in beta:

    |{s_1 in Z_q : w(x - s_1, s_1) = v}| = |{s_1 in Z_q : w(x' - s_1, s_1) = v}|

**Corollary (I(x; w) = 0):** Since P(w = v | x) = histogram(x, v) / q
and histogram is constant in x, the mutual information vanishes.

### What Changed from Paper 2

| Aspect | Paper 2 (Z3/CVC5) | Paper 3 (Lean 4) |
|--------|-------------------|-------------------|
| T1 domain | q=5 only | All q > 0 |
| T1 wire space | 2^25 Boolean functions | All functions Z_q x Z_q -> beta |
| T2 domain | k=24 bits | All k |
| T3 domain | q in {3329, 8380417} | All q > 0 |
| Proof method | SAT/SMT finite model checking | Structural proof from ring axioms |
| Trusted base | Z3 4.15.4, CVC5 1.3.3 | Lean 4 kernel |
| Converse (T6) | Exhibited at q=5 | Exhibited at q=5 (same) |

## Universal Forms of T2-T6

### T2 (Boolean Reparametrization)
**Paper 2:** forall x, s1 in {0,1}^24: (x XOR s1) XOR s1 = x
**Paper 3:** forall k, forall x, s1 in BitVec k: (x XOR s1) XOR s1 = x
**Status:** PROVEN in Lean 4 (one-line: XOR associativity + self-inverse)

### T3 (Arithmetic Reparametrization)
**Paper 2:** forall x, s1 in [0,q): URem(URem(x - s1 + q, q) + s1, q) = x
  (for q=3329 and q=8380417 with w=24 bit-vectors)
**Paper 3:** forall q > 0, forall x, s1 in Z_q: (x - s1) + s1 = x
**Status:** PROVEN in Lean 4 (sub_add_cancel in CommRing)
**Key insight:** ZMod handles modular arithmetic natively. The overflow
concern evaporates — it was an artifact of the bit-vector encoding.

### T3' (Reparametrization Bijectivity) — NEW
**Paper 2:** Not proven
**Paper 3:** forall q > 0, forall s1: the map x |-> x - s1 is bijective on Z_q
**Status:** PROVEN in Lean 4
**Significance:** Crucial for the marginal-count argument. Ensures that
as x varies over Z_q, so does s_0 — no collisions.

### T4 (No-Overflow)
**Paper 2:** 1 <= x - s1 + q < 2q < 2^w for 3 configurations
**Paper 3:** forall q > 0, forall x,s1 < q: 1 <= x + q - s1 < 2q (in N)
**Status:** PROVEN in Lean 4 (omega tactic)
**Note:** In ZMod, overflow is impossible by construction. T4 bridges to
the bit-vector implementation.

### T5 (Mask Uniformity Bias)
**Paper 2:** ML-KEM 12-bit RNG mod 3329 has bias ratio 2 (Python enumeration)
**Paper 3:** Same statement + universal bounds on ceil(N/q) and floor(N/q)
**Status:** PROVEN in Lean 4 (native_decide for ML-KEM instance; algebraic proofs
for universal upper/lower bounds via Finset.card_le_card_of_injOn)

### T6 (Non-Tightness Counterexample)
**Paper 2:** w(s0, s1) = bit_0(s0) at q=5: not value-independent but has constant marginal
**Paper 3:** Witness w(s0, _) = (s0 = 0) at q=5. HasConstantMarginal via
Finset.card_bij (translation bijection). Negation via decide on (1:ZMod 5) != 0.
**Status:** PROVEN in Lean 4

## Proof Strategy

### Core Result (T1 universal) — COMPLETE

The proof is surprisingly simple in the algebraic formulation:

1. Value-independence gives: forall s1, w(x - s1, s1) = w(x' - s1, s1)
2. Therefore the indicator [w(x - s1, s1) = v] equals [w(x' - s1, s1) = v] for each s1
3. The filter predicate is identical, so the filtered sets are equal
4. Therefore the cardinalities (marginal counts) are equal

This is a 5-line proof in Lean 4. The Z3/CVC5 version required enumerating
2^25 wire functions because SMT solvers cannot do structural induction —
they must check each instance. Lean 4's dependent type theory handles the
universal quantification natively.

### Proof Suite Status: ZERO-SORRY (completed 2026-04-12)

All theorems T1-T6 are kernel-verified with no sorry, admit, or axiom stubs.

| Theorem | Technique | Key Mathlib Dependency |
|---------|-----------|----------------------|
| T1 (main) | congr + ext + rw | Finset.mem_filter |
| T1' (general beta) | Same as T1 | Same |
| T2 (Boolean) | simp | BitVec.xor_assoc, xor_self |
| T3 (arithmetic) | simp | sub_add_cancel |
| T3' (bijection) | constructor | Function.Bijective |
| T4 (overflow) | omega | (built-in) |
| T5 (bias ratio) | native_decide | Finset.range, filter |
| T5 (bounds) | card_le_card_of_injOn | Nat.div_add_mod, add_mul_div_left |
| T6 (counterexample) | card_bij + decide | Finset.card_bij |

### Mathlib Lemmas Used

| Lemma | Import | Purpose |
|-------|--------|---------|
| sub_add_cancel | Mathlib.Algebra.Group.Basic | T3 round-trip |
| BitVec.xor_assoc, xor_self, xor_zero | Mathlib.Data.BitVec | T2 round-trip |
| Finset.filter ext | Mathlib.Data.Finset.Basic | T1 marginal equality |
| ZMod.instCommRing | Mathlib.Data.ZMod.Basic | Ring structure |
| omega | built-in | T4 overflow bounds |

### What Mathlib Does NOT Have (Gaps)

| Concept | Status | Impact on Paper 3 |
|---------|--------|--------------------|
| Shannon entropy H(X) | Not in Mathlib | Cannot state I(x;w)=0 directly in Lean |
| Mutual information I(X;Y) | Not in Mathlib | Same |
| PMF conditional distribution | Partial (PMF.bind exists) | Cannot formalize P(w|x) as a PMF |

**Workaround:** We prove the histogram-level statement (marginal count is
constant) which is equivalent to I(x;w)=0 but avoids needing entropy
definitions. The paper bridges this gap with a 3-line mathematical argument:
constant histogram => constant P(w=v|x) = histogram(x,v)/q => I(x;w) = 0.

## Further Reading

The paper accompanying this artifact — arXiv:2604.18717 — contains the
full technical narrative, the bridge from histogram-level to
information-theoretic statements, the relation to Paper 1 (structural
dependency analysis) and Paper 2 (partial-NTT security margin), and
discussion of scope, limitations, and directions for future work
(r-bearing extension, higher-order masking, glitch-extended probing
model).
