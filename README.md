# Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity

**A Formal Synthesis for the Physical-AI and Superintelligence Transition**

Author: **Hyeon-Geun Oh (오현근)**, Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea · ORCID: [https://orcid.org/0009-0007-6327-2520](https://orcid.org/0009-0007-6327-2520)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25415111.svg)](https://doi.org/10.5281/zenodo.25415111)
[![Paper License: CC BY 4.0](https://img.shields.io/badge/Paper-CC%20BY%204.0-lightgrey.svg)](LICENSE)
[![Code License: MIT](https://img.shields.io/badge/Code-MIT-blue.svg)](LICENSE)

This repository contains an original academic working paper, verified BibTeX bibliography (24 real references), Lean 4 formalization, Python numerical verification suite, and publication-style figures examining five interconnected pillars of the post-labor and superintelligence transition:

1. **Labor-Share Collapse & Capital Obsolescence** — CES task-based automation, craft tools vs. automated factories, and legal property-rights persistence vs. economic rent erosion.
2. **Distribution Regimes** — Work-sharing vs. concentrated production with redistributive transfers under Bergson–Samuelson welfare and myopic political cycles.
3. **Asymmetric Nash Bargaining** — Pre- vs. post-superintelligence bargaining over scarce physical, energy, computational, and orbital endowments (cooperative vs. adversarial regimes).
4. **Endogenous Preferences & Perceived Abundance** — Aspiration-dependent utility under finite physical throughput and autonomous vs. adaptive preference shifts.
5. **Mind Uploading, VR, & Personal Identity** — Parfitian psychological-continuity thresholds governing augmentation choices.

## Repository Structure

```text
.
├── PAPER.md                              # Readable Markdown working paper
├── paper/
│   ├── paper.tex                         # Complete LaTeX source
│   └── references.bib                    # 24 verified academic references (DOI/ISBN/arXiv)
├── Formalization/
│   └── PostLaborEconomy.lean             # Lean 4 formalization of Theorems 1–6
├── simulations/
│   └── verify_model.py                   # pytest numerical verification & figure generator
├── submission/
│   └── PREPRINT_CHECKLIST.md             # Metadata, categories, & profile snippet
├── LICENSE                               # Dual license (MIT for code, CC BY 4.0 for paper)
└── .gitignore
```

## Quick Verification

Run the numerical verification suite:

```bash
pytest -v simulations/verify_model.py
```

## LaTeX Build & arXiv / Overleaf Packaging

### 1. Generate the 5 figures and compile locally

`paper/paper.tex` references `../simulations/figures/fig1_labor_share_obsolescence.png` through `fig5_uploading_vs_vr.png`. Generate them from the repository root, then run `pdflatex` + `bibtex` + `pdflatex` × 2 inside `paper/`:

```bash
python3 simulations/verify_model.py

cd paper
pdflatex paper.tex
bibtex paper
pdflatex paper.tex
pdflatex paper.tex
cd ..
```

### 2. Create an arXiv-ready `.tar.gz` bundle

arXiv expects the main `.tex` file at the top level of the archive and prefers relative paths without `../`. Build a clean bundle from the repository root with `paper.tex`, `references.bib`, and the 5 generated figures under `figures/`:

```bash
rm -rf arxiv_bundle && mkdir -p arxiv_bundle/figures
cp paper/paper.tex paper/references.bib arxiv_bundle/
cp simulations/figures/fig1_labor_share_obsolescence.png \
   simulations/figures/fig2_distribution_welfare.png \
   simulations/figures/fig3_nash_bargaining_regimes.png \
   simulations/figures/fig4_endogenous_abundance.png \
   simulations/figures/fig5_uploading_vs_vr.png \
   arxiv_bundle/figures/
sed -i 's|\.\./simulations/figures/|figures/|g' arxiv_bundle/paper.tex
tar -czvf post-labor-asi-arxiv.tar.gz -C arxiv_bundle .
```

*(Optional for Overleaf:* upload `post-labor-asi-arxiv.tar.gz` directly as a new project — or zip `paper/` and `simulations/figures/` together to keep the original `../simulations/figures/` paths unchanged — and set `paper.tex` as the main document with `pdfLaTeX`.)

### Build Status
- **Python verification (`simulations/verify_model.py`):** 6/6 tests passing (`pytest`), 5 figures generated locally.
- **Lean 4 (`Formalization/PostLaborEconomy.lean`):** Stated over `Rat`; compiled with Lean 4.37.1 on 26 December 2026 (exit code 0, no `sorry`, no added axiom).
- **LaTeX (`paper/paper.tex`):** Verified compiling cleanly with `pdflatex` + `bibtex` (11 pages, zero errors/undefined citations).

## How to Cite

> Oh, H.-G. (2026). *Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity: A Formal Synthesis for the Physical-AI and Superintelligence Transition* (Version v0.1.1). Zenodo. https://doi.org/10.5281/zenodo.25415111

```bibtex
@software{oh2026postlabor,
  author       = {Oh, Hyeon-Geun},
  title        = {Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity: A Formal Synthesis for the Physical-AI and Superintelligence Transition},
  year         = {2026},
  version      = {v0.1.1},
  publisher    = {Zenodo},
  doi          = {10.5281/zenodo.25415111},
  url          = {https://doi.org/10.5281/zenodo.25415111}
}
```

## Licensing
- **Code, Lean 4 formalization, and scripts:** MIT License.
- **Paper text and figures:** Creative Commons Attribution 4.0 International (CC BY 4.0).

## Disclosure
Portions of literature verification, drafting, LaTeX formatting, Lean 4 encoding, and Python verification scripts received AI research assistance; the human author remains fully responsible for all claims, citations, proofs, and interpretations. The Lean file was compiled with Lean 4.37.1 on 26 December 2026 (exit code 0). No automated submissions to external preprint servers have been made; see `submission/PREPRINT_CHECKLIST.md`.

---

**중국어판 / 中文译本:** [PDF](paper/paper.zh.pdf) · [LaTeX](paper/paper.zh.tex) — 내용이 다르면 영어판을 따릅니다. 内容如有出入，以英文版为准。
