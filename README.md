# Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity

**A Formal Synthesis for the Physical-AI and Superintelligence Transition**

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

## Quick Verification & Building PDF/Figures

Run the numerical verification suite and regenerate all 5 figures:

```bash
pytest -v simulations/verify_model.py
python3 simulations/verify_model.py
```

Compile the LaTeX paper (`paper/paper.tex` + `paper/references.bib`) to PDF after generating figures:

```bash
cd paper
pdflatex paper.tex
bibtex paper
pdflatex paper.tex
pdflatex paper.tex
```

### Build Status
- **Python verification (`simulations/verify_model.py`):** 6/6 tests passing (`pytest`), 5 figures generated locally.
- **Lean 4 (`Formalization/PostLaborEconomy.lean`):** Core syntax carefully drafted over `Rat`; Lean 4 / `lake` was **not** installed in the authoring sandbox VM, so local compilation was not executed.
- **LaTeX (`paper/paper.tex`):** Verified compiling cleanly with `pdflatex` + `bibtex` (11 pages, zero errors/undefined citations).

## Licensing
- **Code, Lean 4 formalization, and scripts:** MIT License.
- **Paper text and figures:** Creative Commons Attribution 4.0 International (CC BY 4.0).

## Disclosure
Drafting, literature verification, LaTeX typesetting, Lean 4 encoding, and simulation code received AI research assistance. No automated submissions to external preprint servers have been made; see `submission/PREPRINT_CHECKLIST.md`.
