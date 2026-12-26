# Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity: A Formal Synthesis for the Physical-AI and Superintelligence Transition

**Author:** Hyeon-Geun Oh (오현근), Department of Land Management, College of Humanities and Social Sciences, Cheongju University, Cheongju, Republic of Korea  
**ORCID:** [https://orcid.org/0009-0007-6327-2520](https://orcid.org/0009-0007-6327-2520)  
**Repository:** `https://github.com/ohhyeongeun/post-labor-asi-political-economy`  
**Status:** Working Paper — December 2026  
**License:** Paper text & figures CC BY 4.0 | Code, Lean 4, & simulations MIT  
**JEL Codes:** D63, E25, O33, P16, C78, D91

---

## Abstract

As embodied artificial intelligence (physical AI) and autonomous cognitive systems expand the automated frontier across both mental and manual tasks, standard macroeconomic, institutional, and philosophical frameworks face structural discontinuities. This working paper develops a unified, formally analyzed synthesis spanning five coupled dimensions of the post-labor and superintelligence transition:

1. Task-based labor-share collapse and economic obsolescence of legacy capital (contrasting complementary craft tools against self-contained automated factories and evaluating property-rights persistence versus rent erosion);
2. Distributional regimes comparing work-sharing against concentrated production with redistributive transfers under equity–equality trade-offs and myopic political cycles;
3. Pre- versus post-superintelligence political economy modeled as asymmetric Nash bargaining over scarce physical, energy, computational, and orbital endowments;
4. Endogenous-preference allocation equilibria demonstrating how voluntary shifts in aspiration levels generate perceived abundance under finite physical throughput; and
5. Personal identity trade-offs between non-destructive virtual augmentation and destructive mind uploading under Parfitian psychological-continuity weights.

Six core theorems are derived analytically, encoded in Lean 4 (`Formalization/PostLaborEconomy.lean`; compiled with Lean 4.37.1), and verified numerically in Python (`simulations/verify_model.py`, 6/6 tests passing).

---

## 1. Introduction

Historically, technological progress reshaped labor markets while leaving the aggregate labor share roughly constant through the reinstatement of new labor-intensive tasks (Acemoglu & Restrepo, 2018, 2019). Yet empirical evidence documents a secular global decline in the corporate labor share linked to falling relative investment prices (Karabarbounis & Neiman, 2014), and growth analyses of transformative AI suggest that general automation can disrupt balanced-growth regularities altogether (Aghion, Jones, & Jones, 2019; Trammell & Korinek, 2023; Korinek & Suh, 2024).

When AI extends from software to embodied robotics (physical AI), manual and dexterous tasks also become substitutable by reproducible capital. Rather than treating labor economics, redistribution, superintelligence governance, endogenous preferences, and personal identity separately, this paper unifies all five within a single formal synthesis centered on exact analytical regime thresholds.

---

## 2. Literature Synthesis

- **Automation, Labor Shares, and Transformative Growth:** Zeira (1998) modeled machine-for-labor task substitution; Acemoglu & Restrepo (2018, 2019) formalized displacement vs. reinstatement effects; Karabarbounis & Neiman (2014) documented declining global labor shares; Aghion, Jones, & Jones (2019), Trammell & Korinek (2023), and Korinek & Suh (2024) analyzed growth and factor-share collapse under transformative AI and AGI.
- **Distribution, Equity, and Institutions:** Korinek & Stiglitz (2019) highlighted redistribution as AI's central economic challenge; Bergson (1938), Rawls (1971), and Sen (1999) ground social welfare, maximin equity, and capabilities; Acemoglu, Johnson, & Robinson (2005) and Nordhaus (1975) capture institutional power and electoral myopia.
- **Asymmetric Bargaining and Superintelligence:** Nash (1950), Kalai (1977), and Binmore, Rubinstein, & Wolinsky (1986) formalize axiomatic and strategic bargaining; Bostrom (2014, 2019) examines decisive strategic advantages and civilizational vulnerability under high-capability technologies.
- **Endogenous Preferences:** Bowles (1998) surveys institutional shaping of preferences; Elster (1983) distinguishes autonomy from adaptive preferences ("sour grapes").
- **Mind Uploading and Identity:** Sandberg & Bostrom (2008), Hanson (2016), and Chalmers (2010) analyze whole brain emulation and uploading; Parfit (1984) shifts normative focus from strict numerical identity to psychological connectedness and continuity (Relation *R*).

All 24 references are verified with exact venues, years, DOIs/ISBNs/arXiv IDs in [`paper/references.bib`](paper/references.bib).

---

## 3. Formal Model and Core Theorems

### Theorem 1 — Task-Based Labor-Share Collapse
With automated task fraction $I \in [0, 1]$ and effective capital-to-labor intensity $\kappa = (A_K K / (A_L L))^\rho > 0$ ($\sigma > 1, \rho \in (0,1)$):

$$s_L(I, \kappa) = \frac{1 - I}{1 - I + I \kappa}.$$

- $0 \le s_L(I, \kappa) \le 1$, strictly decreasing in $I$ and (for $0 < I < 1$) in $\kappa$.
- At full automation ($I = 1$), $s_L(1, \kappa) = 0$.

### Theorem 2 — Capital Obsolescence and Rent Erosion
Comparing complementary craft tools $(A_0, c_0)$ against automated factories $(A_1, c_1)$ via the efficiency ratio $r = (A_1 c_0)/(A_0 c_1) \ge 1$, the obsolescence ratio is $\Omega(r) = (r - 1)/r$. Under property-rights enforcement $\pi \in [0, 1]$:

$$R_{\text{net}}(V_0, \pi, r) = \pi (1 - \Omega(r)) V_0 = \frac{\pi V_0}{r}.$$

Even perfect legal title ($\pi = 1$) cannot prevent legacy asset rent from vanishing as $r \to \infty$.

### Theorem 3 — Output Dominance: Work-Sharing vs. Transfer Tax
Comparing work-sharing output $Y_W = Y_0 (1 - \phi)$ against concentrated frontier production with transfer tax $\tau \in [0, 1)$ and deadweight leakage $\lambda \tau^2$:

$$Y_T(\tau) > Y_W \iff \lambda \tau^2 < \phi \iff \tau < \sqrt{\phi / \lambda}.$$

Under isoelastic Bergson–Samuelson social welfare, short-term electoral cycles ($\beta_P < \beta_S$) induce persistent under-provision of transfers relative to the social optimum.

### Theorem 4 — Asymmetric Nash Bargaining Over Scarce Endowments
Incumbent humans ($H$) and a superintelligent agent ($A$) bargain over surplus $S > 0$ (land, minerals, energy, compute, orbital slots) with disagreement payoffs $d_H = V_H^0 - C_H$, $d_A = S - C_A$, and agent bargaining power $\beta \in (0, 1)$. Setting $\Delta = S - (d_H + d_A)$:

$$x_H^* = d_H + (1 - \beta)\Delta, \qquad x_A^* = d_A + \beta\Delta.$$

- **Efficiency:** $x_H^* + x_A^* = S$.
- **Individual rationality:** $\Delta > 0$ and $\beta \in (0,1)$ guarantee strict gains over disagreement for both parties.
- **Cooperative vs. Adversarial Regime Boundary:** $\Delta = C_A + C_H - V_H^0 > 0 \iff C_A + C_H > V_H^0$. Collapse of unilateral acquisition cost ($C_A \to 0$) tips the equilibrium into adversarial extraction when $V_H^0 > C_H$.

### Theorem 5 — Endogenous Preferences and Perceived Abundance
For finite consumption $c > 0$ and endogenous aspiration level $a > 0$, gross satisfaction is $u(c, a) = c / (c + a)$ (with net utility $U(c, a) = u(c, a) - \gamma(a_0 - a)^2$).

- $u(c, a)$ is strictly decreasing in $a$.
- Sustaining target satisfaction $\bar{u} \in (0, 1)$ requires physical consumption $c^*(a) = \frac{\bar{u}}{1 - \bar{u}} a$, scaling strictly linearly in $a$.
- Normative validity requires distinguishing autonomous voluntary minimalism from coercive adaptive preference compression (Elster, 1983).

### Theorem 6 — Mind Uploading vs. VR under Parfitian Identity
Comparing non-destructive VR ($W_{\text{VR}} = W_0 + G_{\text{VR}} - C_{\text{VR}}$) against destructive mind uploading ($W_{\text{UL}}(\psi) = \psi(W_0 + G_{\text{UL}}) - C_{\text{UL}}$) with Parfitian psychological-continuity weight $\psi \in [0, 1]$:

$$W_{\text{UL}}(\psi) > W_{\text{VR}} \iff \psi > \psi^* \equiv \frac{W_0 + G_{\text{VR}} - C_{\text{VR}} + C_{\text{UL}}}{W_0 + G_{\text{UL}}}.$$

---

## 4. Verification Status

- **Lean 4 (`Formalization/PostLaborEconomy.lean`):** Formalizes Theorems 1–6 over `Rat`. The file was compiled with Lean 4.37.1 on 26 December 2026 (exit code 0, no `sorry`, no added axiom).
- **Python (`simulations/verify_model.py`):** 6/6 pytest verification checks passed; run `python3 simulations/verify_model.py` to generate Figures 1–5.
- **LaTeX (`paper/paper.tex` / `paper/references.bib`):** Compiled with `pdflatex` and `bibtex` (11 pages, zero errors/undefined citations).

---

## Conclusion

Six results were derived in one framework. As automation widens, the labour share falls and older capital loses its rents even where legal title survives, so distribution comes to depend on transfers and on bargaining over scarce physical resources. Transfers outperform work-sharing only while their efficiency loss stays below the output that sharing gives up. Lower aspirations can make finite output feel abundant, though the same mechanism would also describe coerced contentment. These are properties of the model. Estimating the automation frontier and transfer losses from task-level data would show which of them matter in practice.

## 5. AI-Assistance Disclosure

Portions of literature verification, drafting, LaTeX formatting, Lean 4 encoding, and Python verification scripts received AI research assistance; the human author remains fully responsible for all claims, citations, proofs, and interpretations. The Lean file was compiled with Lean 4.37.1 on 26 December 2026 (exit code 0).

In the revision of 26 December 2026, Claude (Anthropic) was used to check the bibliographic records against Crossref, to compile the Lean file (Lean 4.37.1, exit code 0), and to draft the added source notes and conclusion.
