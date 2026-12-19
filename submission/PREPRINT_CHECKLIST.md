# Preprint Submission Checklist & Profile Snippet

No automated submission has been made to arXiv, SSRN, Zenodo, ORCID, Google Scholar, or your GitHub profile README. Review and approve before posting publicly.

## Recommended Preprint Metadata

- **Title:** Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity: A Formal Synthesis for the Physical-AI and Superintelligence Transition
- **Author:** Hyeon-Geun Oh (Cheongju University)
- **License:** CC BY 4.0 (paper text & figures) / MIT (code & Lean 4)
- **Keywords:** post-labor economy, task automation, capital obsolescence, asymmetric Nash bargaining, superintelligence governance, endogenous preferences, personal identity, Parfitian continuity
- **JEL Codes:** D63, E25, O33, P16, C78, D91

### Suggested Categories
- **arXiv:** `econ.TH` (Theoretical Economics) or `cs.CY` (Computers and Society), cross-list `econ.GN` / `cs.GT` (Computer Science and Game Theory).
- **SSRN:** Political Economy, Innovation & Technological Change, Welfare Economics.
- **Zenodo:** Open Working Paper + Software/Code Archive linked to the GitHub release tag (generates a permanent DOI automatically).

### Pre-Submission Checklist
- [ ] Run `lake build` or `lean Formalization/PostLaborEconomy.lean` locally with a Lean 4 toolchain to verify proofs end-to-end.
- [ ] Run `python3 simulations/verify_model.py` and recompile `paper/paper.tex` if you want to attach `paper/paper.pdf` to a release tag.
- [ ] Review all 24 citations in `paper/references.bib` and verify author affiliation formatting.
- [ ] Confirm compliance with the target venue's **AI-assistance disclosure policy** (a draft disclosure statement is included in Section 5 / Acknowledgements of `paper/paper.tex` and `PAPER.md`).
- [ ] Create a tagged GitHub release (e.g., `v1.0.0`) before archiving to Zenodo for a DOI.
- [ ] Submit manually to arXiv / SSRN / Zenodo once finalized.

## Ready-to-Paste Profile Snippet (GitHub Profile README / Portfolio)

```markdown
- **Working Paper (2026):** *Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity: A Formal Synthesis for the Physical-AI and Superintelligence Transition* — Unified formal model (6 theorems), Lean 4 specification, verified 24-reference bibliography, and Python simulation suite. [Repo](https://github.com/ohhyeongeun/post-labor-asi-political-economy)
```
