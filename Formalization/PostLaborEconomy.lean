/-
  PostLaborEconomy.lean
  Formal verification of core structural lemmas and theorems for:
  "Post-Labor Political Economy, Asymmetric Bargaining, and Endogenous Identity:
   A Formal Synthesis for the Physical-AI and Superintelligence Transition"

  Pure core Lean 4 (zero external Mathlib dependency).
  All theorems formalized over `Rat` using core `Init.Data.Rat` lemmas.
-/

namespace PostLaborEconomy

section RatHelpers

private theorem rat_sub_zero (a : Rat) : a - 0 = a := by
  rw [Rat.sub_eq_add_neg]
  have hz : -(0 : Rat) = 0 := by decide
  rw [hz, Rat.add_zero]

private theorem rat_neg_mul (a b : Rat) : (-a) * b = -(a * b) := by
  have h1 : (a + (-a)) * b = 0 := by rw [Rat.add_neg_cancel, Rat.zero_mul]
  rw [Rat.add_mul] at h1
  have h2 : -(a * b) + (a * b + (-a) * b) = -(a * b) + 0 := by rw [h1]
  rw [← Rat.add_assoc, Rat.neg_add_cancel, Rat.zero_add, Rat.add_zero] at h2
  exact h2

private theorem rat_sub_mul (a b c : Rat) : (a - b) * c = a * c - b * c := by
  rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.add_mul, rat_neg_mul]

private theorem rat_mul_sub (a b c : Rat) : a * (b - c) = a * b - a * c := by
  rw [Rat.mul_comm a (b - c), rat_sub_mul, Rat.mul_comm b a, Rat.mul_comm c a]

private theorem rat_add_sub_cancel_left (a b : Rat) : a + b - a = b := by
  rw [Rat.sub_eq_add_neg, Rat.add_comm a b, Rat.add_assoc, Rat.add_neg_cancel, Rat.add_zero]

private theorem rat_lt_of_lt_of_le {a b c : Rat} (hab : a < b) (hbc : b ≤ c) : a < c := by
  have h1 : a ≤ c := Rat.le_trans (Rat.le_of_lt hab) hbc
  exact Rat.lt_of_le_of_ne h1 (fun heq => by
    rw [heq] at hab
    have hcb : b = c := Rat.le_antisymm hbc (Rat.le_of_lt hab)
    rw [hcb] at hab
    exact Rat.lt_irrefl hab)

private theorem rat_lt_trans {a b c : Rat} (hab : a < b) (hbc : b < c) : a < c := by
  rw [Rat.lt_iff_sub_pos] at hab hbc ⊢
  have heq : c - a = (c - b) + (b - a) := by
    rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg]
    rw [Rat.add_assoc, ← Rat.add_assoc (-b) b (-a), Rat.neg_add_cancel, Rat.zero_add]
  rw [heq]
  have h1 : 0 + (b - a) ≤ (c - b) + (b - a) := (Rat.add_le_add_right).mpr (Rat.le_of_lt hbc)
  rw [Rat.zero_add] at h1
  exact rat_lt_of_lt_of_le hab h1

private theorem rat_inv_zero : (0 : Rat)⁻¹ = 0 := by
  exact Rat.inv_def 0 ▸ rfl

private theorem rat_nonneg_of_pos {a : Rat} (h : 0 < a) : 0 ≤ a :=
  Rat.le_of_lt h

private theorem rat_sub_nonneg {a b : Rat} : 0 ≤ b - a ↔ a ≤ b :=
  (Rat.le_iff_sub_nonneg a b).symm

private theorem rat_sub_pos {a b : Rat} : 0 < b - a ↔ a < b :=
  (Rat.lt_iff_sub_pos a b).symm

private theorem rat_add_nonneg {a b : Rat} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a + b := by
  have h1 : 0 + b ≤ a + b := (Rat.add_le_add_right).mpr ha
  rw [Rat.zero_add] at h1
  exact Rat.le_trans hb h1

private theorem rat_add_pos_of_pos_of_nonneg {a b : Rat} (ha : 0 < a) (hb : 0 ≤ b) : 0 < a + b := by
  rw [Rat.lt_iff_sub_pos]
  rw [rat_sub_zero]
  have h1 : a ≤ a + b := by
    have := (Rat.add_le_add_left (c := a)).mpr hb
    rwa [Rat.add_zero] at this
  exact rat_lt_of_lt_of_le ha h1

private theorem rat_add_pos_of_nonneg_of_pos {a b : Rat} (ha : 0 ≤ a) (hb : 0 < b) : 0 < a + b := by
  rw [Rat.add_comm]
  exact rat_add_pos_of_pos_of_nonneg hb ha

private theorem rat_add_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a + b :=
  rat_add_pos_of_pos_of_nonneg ha (Rat.le_of_lt hb)

private theorem rat_ne_of_gt {a b : Rat} (h : a < b) : b ≠ a :=
  fun heq => by
    rw [heq] at h
    exact Rat.lt_irrefl h

private theorem rat_ne_zero_of_pos {a : Rat} (h : 0 < a) : a ≠ 0 :=
  rat_ne_of_gt h

private theorem rat_inv_nonneg {a : Rat} (ha : 0 ≤ a) : 0 ≤ a⁻¹ := by
  by_cases h : a = 0
  · subst h
    rw [rat_inv_zero]
    exact Rat.le_refl
  · have hpos : 0 < a := Rat.lt_of_le_of_ne ha (Ne.symm h)
    exact Rat.le_of_lt (Rat.inv_pos.mpr hpos)

private theorem rat_div_nonneg {a b : Rat} (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a / b := by
  rw [Rat.div_def]
  exact Rat.mul_nonneg ha (rat_inv_nonneg hb)

private theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (Rat.inv_pos.mpr hb)

private theorem rat_mul_le_mul_of_nonneg_right {a b c : Rat} (h : a ≤ b) (hc : 0 ≤ c) :
    a * c ≤ b * c := by
  rw [Rat.le_iff_sub_nonneg] at h ⊢
  rw [← rat_sub_mul]
  exact Rat.mul_nonneg h hc

private theorem rat_mul_lt_mul_of_pos_left {a b c : Rat} (h : a < b) (hc : 0 < c) :
    c * a < c * b := by
  rw [Rat.lt_iff_sub_pos] at h ⊢
  rw [← rat_mul_sub]
  exact Rat.mul_pos hc h

private theorem rat_mul_lt_mul_of_pos_right {a b c : Rat} (h : a < b) (hc : 0 < c) :
    a * c < b * c := by
  rw [Rat.mul_comm a c, Rat.mul_comm b c]
  exact rat_mul_lt_mul_of_pos_left h hc

private theorem rat_div_le_one {a b : Rat} (hb : 0 < b) (hab : a ≤ b) : a / b ≤ 1 := by
  rw [Rat.div_def]
  have h1 : a * b⁻¹ ≤ b * b⁻¹ := rat_mul_le_mul_of_nonneg_right hab (Rat.le_of_lt (Rat.inv_pos.mpr hb))
  rwa [Rat.mul_inv_cancel b (rat_ne_zero_of_pos hb)] at h1

private theorem rat_div_lt_iff {a b c : Rat} (hb : 0 < b) : a / b < c ↔ a < c * b := by
  constructor
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h hb
    rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b (rat_ne_zero_of_pos hb), Rat.mul_one] at h1
    exact h1
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_right h (Rat.inv_pos.mpr hb)
    rw [← Rat.div_def, Rat.mul_assoc, Rat.mul_inv_cancel b (rat_ne_zero_of_pos hb), Rat.mul_one] at h1
    exact h1

private theorem rat_div_lt_one {a b : Rat} (hb : 0 < b) (hab : a < b) : a / b < 1 := by
  rw [rat_div_lt_iff hb, Rat.one_mul]
  exact hab

private theorem rat_le_add_of_nonneg_right {a b : Rat} (hb : 0 ≤ b) : a ≤ a + b := by
  have := (Rat.add_le_add_left (c := a)).mpr hb
  rwa [Rat.add_zero] at this

private theorem rat_lt_add_of_pos_right {a b : Rat} (hb : 0 < b) : a < a + b := by
  rw [Rat.lt_iff_sub_pos]
  rw [rat_add_sub_cancel_left]
  exact hb

private theorem rat_add_lt_add_left {a b : Rat} (h : a < b) (c : Rat) : c + a < c + b := by
  rw [Rat.lt_iff_sub_pos] at h ⊢
  have heq : (c + b) - (c + a) = b - a := by
    rw [Rat.sub_eq_add_neg, Rat.neg_add, Rat.add_assoc, ← Rat.add_assoc b (-c) (-a)]
    rw [Rat.add_comm b (-c), Rat.add_assoc (-c) b (-a), ← Rat.add_assoc c (-c) (b + -a), Rat.add_neg_cancel, Rat.zero_add]
    rw [Rat.sub_eq_add_neg]
  rw [heq]
  exact h

private theorem rat_div_lt_div_of_pos_left {a b c : Rat} (ha : 0 < a) (hb : 0 < b) (hbc : b < c) :
    a / c < a / b := by
  have hc : 0 < c := rat_lt_trans hb hbc
  rw [rat_div_lt_iff hc]
  have h1 : a * b < a * c := rat_mul_lt_mul_of_pos_left hbc ha
  have h2 : (a * b) * b⁻¹ < (a * c) * b⁻¹ := rat_mul_lt_mul_of_pos_right h1 (Rat.inv_pos.mpr hb)
  rw [Rat.mul_assoc, Rat.mul_inv_cancel b (rat_ne_zero_of_pos hb), Rat.mul_one] at h2
  rw [Rat.div_def]
  calc a = a := rfl
    _ < a * c * b⁻¹ := h2
    _ = a * b⁻¹ * c := by rw [Rat.mul_assoc, Rat.mul_comm c b⁻¹, ← Rat.mul_assoc]

end RatHelpers

/-- Module 1: Task-based CES labor share.
    `I` is the automated task fraction in [0, 1].
    `κ` is the effective capital-to-labor intensity ratio (κ > 0). -/
def laborShare (I κ : Rat) : Rat :=
  (1 - I) / (1 - I + I * κ)

/-- Theorem 1a: Labor share is non-negative when I ≤ 1 and κ > 0. -/
theorem laborShare_nonneg (I κ : Rat) (hI0 : 0 ≤ I) (hI1 : I ≤ 1) (hκ : 0 < κ) :
    0 ≤ laborShare I κ := by
  unfold laborShare
  have hnum : 0 ≤ 1 - I := rat_sub_nonneg.mpr hI1
  have hprod : 0 ≤ I * κ := Rat.mul_nonneg hI0 (Rat.le_of_lt hκ)
  have hden : 0 ≤ 1 - I + I * κ := rat_add_nonneg hnum hprod
  exact rat_div_nonneg hnum hden

/-- Theorem 1b: Labor share is at most 1 when I ≥ 0 and κ > 0. -/
theorem laborShare_le_one (I κ : Rat) (hI0 : 0 ≤ I) (hI1 : I ≤ 1) (hκ : 0 < κ) :
    laborShare I κ ≤ 1 := by
  unfold laborShare
  have hnum : 0 ≤ 1 - I := rat_sub_nonneg.mpr hI1
  have hprod : 0 ≤ I * κ := Rat.mul_nonneg hI0 (Rat.le_of_lt hκ)
  have hden_pos : 0 < 1 - I + I * κ := by
    by_cases h : I = 0
    · subst h
      rw [Rat.mul_comm 0 κ, Rat.mul_zero, Rat.add_zero, rat_sub_zero]
      decide
    · have hIpos : 0 < I := Rat.lt_of_le_of_ne hI0 (Ne.symm h)
      have hp : 0 < I * κ := Rat.mul_pos hIpos hκ
      exact rat_add_pos_of_nonneg_of_pos hnum hp
  exact rat_div_le_one hden_pos (rat_le_add_of_nonneg_right hprod)

/-- Theorem 1c: Full automation (I = 1) implies zero labor share. -/
theorem laborShare_full_automation (κ : Rat) (_hκ : 0 < κ) :
    laborShare 1 κ = 0 := by
  unfold laborShare
  rw [Rat.div_def, Rat.sub_eq_add_neg, Rat.add_neg_cancel, Rat.zero_mul]

/-- Module 1 (Obsolescence): Capital obsolescence ratio Ω(r) = 1 - 1/r,
    where r = (A₁/c₁) / (A₀/c₀) ≥ 1 is the frontier-to-legacy efficiency ratio. -/
def obsolescenceRatio (r : Rat) : Rat :=
  (r - 1) / r

/-- Theorem 2a: For strictly superior frontier capital (r > 1),
    obsolescence is strictly positive. -/
theorem obsolescence_pos (r : Rat) (hr : 1 < r) :
    0 < obsolescenceRatio r := by
  unfold obsolescenceRatio
  have hnum : 0 < r - 1 := rat_sub_pos.mpr hr
  have h01 : (0 : Rat) < 1 := by decide
  have hden : 0 < r := rat_lt_trans h01 hr
  exact rat_div_pos hnum hden

/-- Theorem 2b: Obsolescence ratio is strictly below 1 for all finite r > 0. -/
theorem obsolescence_lt_one (r : Rat) (hr : 0 < r) :
    obsolescenceRatio r < 1 := by
  unfold obsolescenceRatio
  apply rat_div_lt_one hr
  rw [Rat.lt_iff_sub_pos]
  have heq : r - (r - 1) = 1 := by
    rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg]
    rw [← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add]
  rw [heq]
  decide

/-- Theorem 2c: Net owner rent under title enforcement π and obsolescence Ω(r). -/
def netLegacyRent (V₀ π r : Rat) : Rat :=
  π * (1 - obsolescenceRatio r) * V₀

theorem netLegacyRent_eq_inverse_ratio (V₀ π r : Rat) (hr : r ≠ 0) :
    netLegacyRent V₀ π r = π * (1 / r) * V₀ := by
  unfold netLegacyRent obsolescenceRatio
  have hcore : 1 - (r - 1) / r = 1 / r := by
    rw [Rat.div_def, Rat.div_def, Rat.one_mul]
    rw [rat_sub_mul, Rat.mul_inv_cancel r hr, Rat.one_mul]
    rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg]
    rw [← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add]
  rw [hcore]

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
  have hsub : 1 - φ < 1 - lam * τ * τ ↔ lam * τ * τ < φ := by
    rw [Rat.lt_iff_sub_pos, Rat.lt_iff_sub_pos]
    have heq : (1 - lam * τ * τ) - (1 - φ) = φ - lam * τ * τ := by
      rw [Rat.sub_eq_add_neg, Rat.sub_eq_add_neg, Rat.sub_eq_add_neg]
      rw [Rat.neg_add, Rat.neg_neg]
      rw [Rat.add_assoc 1 (-(lam * τ * τ)) (-1 + φ)]
      rw [Rat.add_comm (-(lam * τ * τ)) (-1 + φ)]
      rw [← Rat.add_assoc, ← Rat.add_assoc, Rat.add_neg_cancel, Rat.zero_add, ← Rat.sub_eq_add_neg]
    rw [heq, rat_sub_zero, ← Rat.lt_iff_sub_pos]
  constructor
  · intro h
    have h1 := rat_mul_lt_mul_of_pos_left h (Rat.inv_pos.mpr hY)
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel Y₀ (rat_ne_zero_of_pos hY), Rat.one_mul] at h1
    rw [← Rat.mul_assoc, Rat.inv_mul_cancel Y₀ (rat_ne_zero_of_pos hY), Rat.one_mul] at h1
    exact hsub.mp h1
  · intro h
    exact rat_mul_lt_mul_of_pos_left (hsub.mpr h) hY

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
  have h1 : (1 - β) * (S - (dH + dA)) + β * (S - (dH + dA)) = S - (dH + dA) := by
    rw [← Rat.add_mul]
    have hβ : (1 - β) + β = 1 := by
      rw [Rat.sub_eq_add_neg, Rat.add_assoc, Rat.neg_add_cancel, Rat.add_zero]
    rw [hβ, Rat.one_mul]
  calc dH + (1 - β) * (S - (dH + dA)) + (dA + β * (S - (dH + dA)))
      = (dH + dA) + ((1 - β) * (S - (dH + dA)) + β * (S - (dH + dA))) := by
        rw [Rat.add_assoc, ← Rat.add_assoc ((1 - β) * (S - (dH + dA))) dA]
        rw [Rat.add_comm ((1 - β) * (S - (dH + dA))) dA]
        rw [Rat.add_assoc dA, ← Rat.add_assoc dH]
    _ = (dH + dA) + (S - (dH + dA)) := by rw [h1]
    _ = S := by
        rw [Rat.sub_eq_add_neg, Rat.add_comm S (-(dH + dA)), ← Rat.add_assoc,
            Rat.add_neg_cancel, Rat.zero_add]

/-- Theorem 4b: When cooperative surplus Δ > 0 and β ∈ (0, 1),
    both incumbent humans and the superintelligent agent strictly gain from cooperation. -/
theorem nash_individual_rationality (S dH dA β : Rat)
    (hΔ : 0 < cooperativeSurplus S dH dA) (hβ0 : 0 < β) (hβ1 : β < 1) :
    dH < nashShareHuman S dH dA β ∧ dA < nashShareAgent S dH dA β := by
  unfold nashShareHuman nashShareAgent
  constructor
  · have h1 : 0 < (1 - β) * cooperativeSurplus S dH dA :=
      Rat.mul_pos (rat_sub_pos.mpr hβ1) hΔ
    exact rat_lt_add_of_pos_right h1
  · have h2 : 0 < β * cooperativeSurplus S dH dA :=
      Rat.mul_pos hβ0 hΔ
    exact rat_lt_add_of_pos_right h2

/-- Theorem 4c: Regime boundary with acquisition cost C_A, enforcement cost C_H,
    and incumbent baseline V_H. Cooperation holds iff C_A + C_H > V_H. -/
theorem cooperative_regime_iff (S V_H C_H C_A : Rat) :
    0 < cooperativeSurplus S (V_H - C_H) (S - C_A) ↔ V_H < C_A + C_H := by
  unfold cooperativeSurplus
  rw [Rat.lt_iff_sub_pos V_H (C_A + C_H)]
  have heq : S - (V_H - C_H + (S - C_A)) = (C_A + C_H) - V_H := by
    simp only [Rat.sub_eq_add_neg, Rat.neg_add, Rat.neg_neg]
    calc S + ((-V_H + C_H) + (-S + C_A))
        = (S + -S) + (C_A + C_H + -V_H) := by
          rw [Rat.add_comm (-V_H) C_H, Rat.add_comm (-S) C_A]
          rw [Rat.add_comm (C_H + -V_H) (C_A + -S)]
          rw [Rat.add_assoc C_A (-S) (C_H + -V_H)]
          rw [Rat.add_comm (-S) (C_H + -V_H)]
          rw [← Rat.add_assoc C_A (C_H + -V_H) (-S)]
          rw [Rat.add_comm (C_A + (C_H + -V_H)) (-S)]
          rw [← Rat.add_assoc S (-S) (C_A + (C_H + -V_H))]
          rw [← Rat.add_assoc C_A C_H (-V_H)]
      _ = C_A + C_H + -V_H := by rw [Rat.add_neg_cancel, Rat.zero_add]
  rw [heq]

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
  have hd1 : 0 < c + a₁ := rat_add_pos hc ha₁
  have hdlt : c + a₁ < c + a₂ := rat_add_lt_add_left h c
  exact rat_div_lt_div_of_pos_left hc hd1 hdlt

/-- Theorem 5b: Required physical consumption to achieve target utility ū ∈ (0, 1). -/
def requiredConsumption (uBar a : Rat) : Rat :=
  (uBar / (1 - uBar)) * a

theorem requiredConsumption_linear_scaling (uBar a₁ a₂ : Rat)
    (hu0 : 0 < uBar) (hu1 : uBar < 1) (h : a₁ < a₂) :
    requiredConsumption uBar a₁ < requiredConsumption uBar a₂ := by
  unfold requiredConsumption
  have hcoef : 0 < uBar / (1 - uBar) := rat_div_pos hu0 (rat_sub_pos.mpr hu1)
  exact rat_mul_lt_mul_of_pos_left h hcoef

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
  rw [rat_div_lt_iff hpos]
  rw [Rat.lt_iff_sub_pos, Rat.lt_iff_sub_pos]
  have heq : (ψ * (W₀ + G_UL) - C_UL) - (W₀ + G_VR - C_VR) =
      ψ * (W₀ + G_UL) - (W₀ + G_VR - C_VR + C_UL) := by
    simp only [Rat.sub_eq_add_neg, Rat.neg_add]
    rw [Rat.add_assoc (ψ * (W₀ + G_UL)) (-C_UL) (-W₀ + -G_VR + - -C_VR)]
    rw [Rat.add_comm (-C_UL) (-W₀ + -G_VR + - -C_VR)]
  rw [heq, rat_sub_zero, ← Rat.lt_iff_sub_pos]

end PostLaborEconomy
