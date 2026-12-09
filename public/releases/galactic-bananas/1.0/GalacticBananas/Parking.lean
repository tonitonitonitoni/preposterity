module

public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
public import Mathlib.Tactic

/-! Two elementary geometry exhibits from the proposed parking appendix. -/

@[expose] public section

namespace GalacticBananas

/-- Unit azimuthal direction of a circular torus, written in ambient coordinates. -/
noncomputable def azimuth (u : ℝ) : ℝ × ℝ × ℝ := (-Real.sin u, Real.cos u, 0)

theorem azimuth_unit_length (u : ℝ) :
    (azimuth u).1 ^ 2 + (azimuth u).2.1 ^ 2 + (azimuth u).2.2 ^ 2 = 1 := by
  simp [azimuth]

/-- In the parametrization with horizontal radius `R + r cos v`,
the azimuthal tangent column is nowhere zero when `0 < r < R`. -/
theorem torus_azimuth_nonzero (R r u v : ℝ) (hr : 0 < r) (hR : r < R) :
    ((R + r * Real.cos v) * (azimuth u).1,
      (R + r * Real.cos v) * (azimuth u).2.1, (0 : ℝ)) ≠ (0, 0, 0) := by
  have hpos : 0 < R + r * Real.cos v := by
    have lower := mul_le_mul_of_nonneg_left (Real.neg_one_le_cos v) hr.le
    linarith
  intro eq
  have h1 := congrArg Prod.fst eq
  have h2 := congrArg (fun x : ℝ × ℝ × ℝ ↦ x.2.1) eq
  have hsin := (mul_eq_zero.mp h1).resolve_left hpos.ne'
  have hcos := (mul_eq_zero.mp h2).resolve_left hpos.ne'
  have unit := azimuth_unit_length u
  rw [hsin, hcos] at unit
  norm_num [azimuth] at unit

theorem positive_width_floor (length width : ℝ) (hL : 0 < length) (hw : 0 < width) :
    ∃ floor > 0, ∀ area, length * width ≤ area → floor ≤ area :=
  ⟨length * width, mul_pos hL hw, fun _ h ↦ h⟩

end GalacticBananas
