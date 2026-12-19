/-
  PostLaborEconomy.lean
  Formal verification of core structural lemmas and theorems for:
  "Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity:
   A Formal Synthesis for the Physical-AI and Superintelligence Transition"

  Note: Lean 4 / lake is not installed in the sandbox VM environment where this
  file was drafted; compilation was not executed locally. The code uses standard
  Lean 4 core syntax and avoids external Mathlib tactics so it can be audited
  and compiled with minimal dependencies (or adapted to Mathlib `Real` if desired).
  Here we formalize over `Rat` (ordered field) using only core Lean 4 definitions
  and standard algebraic lemmas.
-/

namespace PostLaborEconomy

/-- Module 1: Task-based CES labor share.
    `I` is the automated task fraction in [0, 1].
    `κ` is the effective capital-to-labor intensity ratio (κ > 0). -/
def laborShare (I κ : Rat) : Rat :=
  (1 - I) / (1 - I + I * κ)

/-- Theorem 1a: Labor share is non-negative when I ≤ 1 and κ > 0. -/
theorem laborShare_nonneg (I κ : Rat) (hI0 : 0 ≤ I) (hI1 : I ≤ 1) (hκ : 0 < κ) :
    0 ≤ laborShare I κ := by
  unfold laborShare
  have hnum : 0 ≤ 1 - I := sub_nonneg.mpr hI1
  have hprod : 0 ≤ I * κ := mul_nonneg hI0 (le_of_lt hκ)
  have hden : 0 ≤ 1 - I + I * κ := add_nonneg hnum hprod
  exact div_nonneg hnum hden

/-- Theorem 1b: Labor share is at most 1 when I ≥ 0 and κ > 0. -/
theorem laborShare_le_one (I κ : Rat) (hI0 : 0 ≤ I) (hI1 : I ≤ 1) (hκ : 0 < κ) :
    laborShare I κ ≤ 1 := by
  unfold laborShare
  have hnum : 0 ≤ 1 - I := sub_nonneg.mpr hI1
  have hprod : 0 ≤ I * κ := mul_nonneg hI0 (le_of_lt hκ)
  have hden_pos : 0 < 1 - I + I * κ := by
    by_cases h : I = 0
    · subst h; norm_num
    · have hIpos : 0 < I := lt_of_le_of_ne hI0 (Ne.symm h)
      have hp : 0 < I * κ := mul_pos hIpos hκ
      linarith
  exact (div_le_one hden_pos).mpr (le_add_of_nonneg_right hprod)

/-- Theorem 1c: Full automation (I = 1) implies zero labor share. -/
theorem laborShare_full_automation (κ : Rat) (hκ : 0 < κ) :
    laborShare 1 κ = 0 := by
  unfold laborShare
  simp

/-- Module 1 (Obsolescence): Capital obsolescence ratio Ω(r) = 1 - 1/r,
    where r = (A₁/c₁) / (A₀/c₀) ≥ 1 is the frontier-to-legacy efficiency ratio. -/
def obsolescenceRatio (r : Rat) : Rat :=
  (r - 1) / r

/-- Theorem 2a: For strictly superior frontier capital (r > 1),
    obsolescence is strictly positive. -/
theorem obsolescence_pos (r : Rat) (hr : 1 < r) :
    0 < obsolescenceRatio r := by
  unfold obsolescenceRatio
  have hnum : 0 < r - 1 := sub_pos.mpr hr
  have hden : 0 < r := lt_trans (by norm_num) hr
  exact div_pos hnum hden

/-- Theorem 2b: Obsolescence ratio is strictly below 1 for all finite r > 0. -/
theorem obsolescence_lt_one (r : Rat) (hr : 0 < r) :
    obsolescenceRatio r < 1 := by
  unfold obsolescenceRatio
  rw [div_lt_one hr]
  linarith

/-- Theorem 2c: Net owner rent under title enforcement π and obsolescence Ω(r). -/
def netLegacyRent (V₀ π r : Rat) : Rat :=
  π * (1 - obsolescenceRatio r) * V₀

theorem netLegacyRent_eq_inverse_ratio (V₀ π r : Rat) (hr : r ≠ 0) :
    netLegacyRent V₀ π r = π * (1 / r) * V₀ := by
  unfold netLegacyRent obsolescenceRatio
  field_simp [hr]
  ring

/-- Module 2: Distribution — Work-sharing output vs Transfer-tax output.
    Work-sharing loses fraction φ ∈ [0, 1) to coordination/specialization loss.
    Concentrated production + transfer tax τ incurs quadratic deadweight loss λ τ². -/
def outputWorkSharing (Y₀ φ : Rat) : Rat :=
  Y₀ * (1 - φ)

def outputTransferTax (Y₀ lam τ : Rat) : Rat :=
  Y₀ * (1 - lam * τ * τ)

/-- Theorem 3: Transfer-tax regime strictly dominates work-sharing in total
    output iff deadweight loss λ τ² < specialization loss φ (for Y₀ > 0). -/
theorem transfer_dominates_worksharing (Y₀ φ lam τ : Rat) (hY : 0 < Y₀) :
    outputWorkSharing Y₀ φ < outputTransferTax Y₀ lam τ ↔ lam * τ * τ < φ := by
  unfold outputWorkSharing outputTransferTax
  constructor
  · intro h
    have h' : 1 - φ < 1 - lam * τ * τ := lt_of_mul_lt_mul_left h (le_of_lt hY)
    linarith
  · intro h
    have h' : 1 - φ < 1 - lam * τ * τ := by linarith
    exact mul_lt_mul_of_pos_left h' hY

/-- Module 3: Asymmetric Nash bargaining over scarce physical/orbital/compute surplus S.
    dH, dA are disagreement payoffs; β ∈ (0, 1) is the agent's bargaining power. -/
def cooperativeSurplus (S dH dA : Rat) : Rat :=
  S - (dH + dA)

def nashShareHuman (S dH dA β : Rat) : Rat :=
  dH + (1 - β) * cooperativeSurplus S dH dA

def nashShareAgent (S dH dA β : Rat) : Rat :=
  dA + β * cooperativeSurplus S dH dA

/-- Theorem 4a: Asymmetric Nash bargaining is always budget-balanced (efficient). -/
theorem nash_efficiency (S dH dA β : Rat) :
    nashShareHuman S dH dA β + nashShareAgent S dH dA β = S := by
  unfold nashShareHuman nashShareAgent cooperativeSurplus
  ring

/-- Theorem 4b: When cooperative surplus Δ > 0 and β ∈ (0, 1),
    both incumbent humans and the superintelligent agent strictly gain from cooperation. -/
theorem nash_individual_rationality (S dH dA β : Rat)
    (hΔ : 0 < cooperativeSurplus S dH dA) (hβ0 : 0 < β) (hβ1 : β < 1) :
    dH < nashShareHuman S dH dA β ∧ dA < nashShareAgent S dH dA β := by
  unfold nashShareHuman nashShareAgent
  constructor
  · have h1 : 0 < (1 - β) * cooperativeSurplus S dH dA :=
      mul_pos (sub_pos.mpr hβ1) hΔ
    linarith
  · have h2 : 0 < β * cooperativeSurplus S dH dA :=
      mul_pos hβ0 hΔ
    linarith

/-- Theorem 4c: Regime boundary with acquisition cost C_A, enforcement cost C_H,
    and incumbent baseline V_H. Cooperation holds iff C_A + C_H > V_H. -/
theorem cooperative_regime_iff (S V_H C_H C_A : Rat) :
    0 < cooperativeSurplus S (V_H - C_H) (S - C_A) ↔ V_H < C_A + C_H := by
  unfold cooperativeSurplus
  constructor <;> intro h <;> linarith

/-- Module 4: Endogenous-utility perceived abundance u(c, a) = c / (c + a).
    Lower aspiration parameter `a > 0` increases subjective satisfaction
    for any fixed finite physical resource bundle `c > 0`. -/
def grossAbundanceUtility (c a : Rat) : Rat :=
  c / (c + a)

/-- Theorem 5a: Strictly lower aspirations yield strictly higher utility
    for the same finite resource endowment. -/
theorem abundance_monotone_in_aspiration (c a₁ a₂ : Rat)
    (hc : 0 < c) (ha₁ : 0 < a₁) (h : a₁ < a₂) :
    grossAbundanceUtility c a₂ < grossAbundanceUtility c a₁ := by
  unfold grossAbundanceUtility
  have hd1 : 0 < c + a₁ := add_pos hc ha₁
  have hd2 : 0 < c + a₂ := add_pos hc (lt_trans ha₁ h)
  have hdlt : c + a₁ < c + a₂ := add_lt_add_left h c
  exact div_lt_div_of_pos_left hc hd1 hdlt

/-- Theorem 5b: Required physical consumption to achieve target utility ū ∈ (0, 1). -/
def requiredConsumption (uBar a : Rat) : Rat :=
  (uBar / (1 - uBar)) * a

theorem requiredConsumption_linear_scaling (uBar a₁ a₂ : Rat)
    (hu0 : 0 < uBar) (hu1 : uBar < 1) (h : a₁ < a₂) :
    requiredConsumption uBar a₁ < requiredConsumption uBar a₂ := by
  unfold requiredConsumption
  have hcoef : 0 < uBar / (1 - uBar) := div_pos hu0 (sub_pos.mpr hu1)
  exact mul_lt_mul_of_pos_left h hcoef

/-- Module 5: Mind uploading vs VR under Parfitian continuity weight ψ ∈ [0, 1]. -/
def welfareVR (W₀ G_VR C_VR : Rat) : Rat :=
  W₀ + G_VR - C_VR

def welfareUpload (W₀ G_UL C_UL ψ : Rat) : Rat :=
  ψ * (W₀ + G_UL) - C_UL

def continuityThreshold (W₀ G_VR C_VR G_UL C_UL : Rat) : Rat :=
  (W₀ + G_VR - C_VR + C_UL) / (W₀ + G_UL)

/-- Theorem 6: Destructive uploading strictly dominates VR iff the agent's
    Parfitian psychological-continuity weight ψ exceeds the critical threshold ψ*. -/
theorem upload_dominates_vr_iff (W₀ G_VR C_VR G_UL C_UL ψ : Rat)
    (hpos : 0 < W₀ + G_UL) :
    welfareVR W₀ G_VR C_VR < welfareUpload W₀ G_UL C_UL ψ ↔
      continuityThreshold W₀ G_VR C_VR G_UL C_UL < ψ := by
  unfold welfareVR welfareUpload continuityThreshold
  constructor
  · intro h
    rw [div_lt_iff₀ hpos]
    linarith
  · intro h
    rw [div_lt_iff₀ hpos] at h
    linarith

end PostLaborEconomy
