# Changes — arXiv v1 vs. vN/A

First arXiv version.

## Summary

Paper 3 of the Iskander-Kirah PQC hardware masking verification series. No prior arXiv history.

## Detail

- **Manuscript version at upload:** v1.5 (+ post-approval reference-list hardening pass committed 2026-04-22 as freeze precondition).
- **Approval:** Khaled Kirah approved v1.5 on 2026-04-20 after three iterations (v1.3 → v1.4 → v1.5) resolving a bibliography-ordering issue where series-convention Papers 1 and 2 must appear at references [1] and [2] despite not being first-cited in the body. v1.5 resolves this via a one-sentence abstract insertion (see `memory/series-convention-abstract-insertion.md`).
- **Arithmetic-correction note:** The arXiv abstract uses LaTeX math notation (e.g., `$2^{25}$`) rather than Word's visual "2^{25}" to avoid the 150,000× silent-corruption failure mode documented in `memory/arxiv-abstract-latex-not-ascii.md` (Word text extraction silently decays `2^{25}` to plain `225`).

## Prior correspondence trail

- `paper/correspondence/khaled/2026-04-17_sent_v1.0/` — SUPERSEDED (series-numbering bug)
- `paper/correspondence/khaled/2026-04-19_sent_v1.3/` — SUPERSEDED (I4 ordering warning)
- `paper/correspondence/khaled/2026-04-20_sent_v1.5/` — APPROVED
