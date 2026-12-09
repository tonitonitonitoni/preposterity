module

public import Mathlib.Probability.Distributions.Geometric
public import Mathlib.Tactic

/-! A geometric first-success law placed on a dyadic clock. -/

@[expose] public section

namespace GalacticBananas

open MeasureTheory ProbabilityTheory Set
open scoped ENNReal

/-- The input is the number of failures before first success. Trial number is `n + 1`. -/
noncomputable def arrival (n : ℕ) : ℝ := 1 - (1 / 2 : ℝ) ^ (n + 1)

theorem arrival_lt_one (n : ℕ) : arrival n < 1 := by
  unfold arrival
  have : 0 < (1 / 2 : ℝ) ^ (n + 1) := by positivity
  linarith

/-- If a trial consumes one unit of work, its rate is the reciprocal of its slot length. -/
noncomputable def peakRate (n : ℕ) : ℝ := 2 ^ (n + 1)

theorem trial_slot_length (n : ℕ) :
    arrival n - (1 - (1 / 2 : ℝ) ^ n) = (1 / 2 : ℝ) ^ (n + 1) := by
  unfold arrival
  rw [pow_succ]
  ring

theorem zeno_deadline (p : unitInterval) (_positive : p ≠ 0) :
    geometricMeasure p {n | arrival n < 1} = 1 := by
  have every : {n | arrival n < 1} = univ := Set.eq_univ_of_forall arrival_lt_one
  rw [every, measure_univ]

theorem geometric_tail_series {p : unitInterval} (hp : p ≠ 0) (m : ℕ) :
    HasSum (fun n : ℕ ↦ (1 - (p : ℝ)) ^ (n + m) * p) ((1 - (p : ℝ)) ^ m) := by
  convert (hasSum_one_geometricMeasure hp).mul_right ((1 - (p : ℝ)) ^ m) using 1
  · funext n
    rw [pow_add]
    ring
  · simp

theorem zeno_failure_probability {p : unitInterval} (hp : p ≠ 0) (m : ℕ) :
    geometricMeasure p (Set.Ici m) = ENNReal.ofReal ((1 - (p : ℝ)) ^ m) := by
  have cover : Set.Ici m = ⋃ n : ℕ, ({n + m} : Set ℕ) := by
    ext k
    simp only [Set.mem_Ici, Set.mem_iUnion, Set.mem_singleton_iff]
    exact ⟨fun h ↦ ⟨k - m, by omega⟩, fun ⟨n, e⟩ ↦ by omega⟩
  rw [cover, measure_iUnion]
  · simp_rw [geometricMeasure_singleton hp]
    exact ENNReal.ofReal_tsum_of_nonneg (fun n ↦ geometricMeasure_nonneg p (n + m))
      (geometric_tail_series hp m).summable |>.symm.trans
        (congrArg ENNReal.ofReal (geometric_tail_series hp m).tsum_eq)
  · intro i j ne
    exact Set.disjoint_singleton.mpr (fun eq ↦ ne (Nat.add_right_cancel eq))
  · exact fun _ ↦ measurableSet_singleton _

theorem zeno_finite_cap_can_fail {p : unitInterval} (hp : p ≠ 0) (hone : p ≠ 1) (m : ℕ) :
    0 < geometricMeasure p (Set.Ici m) := by
  rw [zeno_failure_probability hp]
  apply ENNReal.ofReal_pos.mpr
  have h : (p : ℝ) < 1 := lt_of_le_of_ne p.2.2 (fun eq ↦ hone (Subtype.ext eq))
  exact pow_pos (sub_pos.mpr h) m

theorem zeno_expected_arrival {p : unitInterval} (hp : p ≠ 0) :
    ∫ n, arrival n ∂geometricMeasure p = 1 / (1 + (p : ℝ)) := by
  have hp0 : 0 < (p : ℝ) :=
    lt_of_le_of_ne p.2.1 (fun eq ↦ hp (Subtype.ext eq.symm))
  have hq0 : 0 ≤ (1 - (p : ℝ)) / 2 := by linarith [p.2.2]
  have hq1 : (1 - (p : ℝ)) / 2 < 1 := by linarith
  have hdiscount := (hasSum_geometric_of_lt_one hq0 hq1).mul_right ((p : ℝ) / 2)
  have diff := (hasSum_one_geometricMeasure hp).sub hdiscount
  rw [integral_geometricMeasure hp]
  have h1 : (1 + (p : ℝ)) ≠ 0 := by positivity
  convert diff.tsum_eq using 1
  · apply tsum_congr
    intro n
    simp only [smul_eq_mul, arrival, pow_succ, div_pow]
    field_simp
    simp
  · rw [show 1 - (1 - (p : ℝ)) / 2 = (1 + (p : ℝ)) / 2 by ring, inv_div]
    field_simp
    ring

theorem zeno_expected_trials {p : unitInterval} (hp : p ≠ 0) :
    ∫ n, (↑(n + 1 : ℕ) : ℝ) ∂geometricMeasure p = 1 / (p : ℝ) := by
  have hp0 : 0 < (p : ℝ) :=
    lt_of_le_of_ne p.2.1 (fun eq ↦ hp (Subtype.ext eq.symm))
  have hq : ‖1 - (p : ℝ)‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.mpr p.2.2)]
    linarith
  have series := (hasSum_choose_mul_geometric_of_norm_lt_one 1 hq).mul_right (p : ℝ)
  rw [integral_geometricMeasure hp]
  convert series.tsum_eq using 1
  · apply tsum_congr
    intro n
    simp only [smul_eq_mul, Nat.choose_one_right]
    ring
  · simp only [sub_sub_cancel]
    norm_num
    field_simp

/-- Any fixed rate cap misses at least one run with positive probability. -/
theorem zeno_rate_cap_can_fail {p : unitInterval} (hp : p ≠ 0) (hone : p ≠ 1) (cap : ℝ) :
    ∃ n, cap < peakRate n ∧ 0 < geometricMeasure p {n} := by
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt cap (by norm_num : (1 : ℝ) < 2)
  refine ⟨n, hn.trans_le ?_, ?_⟩
  · simp only [peakRate, pow_succ]
    linarith [show 0 ≤ (2 : ℝ) ^ n by positivity]
  · rw [geometricMeasure_singleton hp]
    exact ENNReal.ofReal_pos.mpr (geometricMeasure_pos hp hone n)

/-- With `p ≤ 1/2`, the work-rate expectation is infinite in the extended nonnegative reals. -/
theorem zeno_infinite_expected_peak {p : unitInterval} (hp : p ≠ 0) (hsmall : (p : ℝ) ≤ 1 / 2) :
    ∫⁻ n, ENNReal.ofReal (peakRate n) ∂geometricMeasure p = ∞ := by
  rw [lintegral_countable']
  have peak_nonneg (n : ℕ) : 0 ≤ peakRate n := by unfold peakRate; positivity
  simp_rw [geometricMeasure_singleton hp, ← ENNReal.ofReal_mul (peak_nonneg _)]
  have hp0 : 0 < (p : ℝ) :=
    lt_of_le_of_ne p.2.1 (fun eq ↦ hp (Subtype.ext eq.symm))
  have lower (n : ℕ) : ENNReal.ofReal (2 * (p : ℝ)) ≤
      ENNReal.ofReal (peakRate n * ((1 - (p : ℝ)) ^ n * p)) := by
    apply ENNReal.ofReal_le_ofReal
    have ratio : 1 ≤ 2 * (1 - (p : ℝ)) := by linarith
    calc
      _ ≤ (2 * (1 - (p : ℝ))) ^ n * (2 * (p : ℝ)) :=
        le_mul_of_one_le_left (by positivity) (one_le_pow₀ ratio)
      _ = _ := by simp only [peakRate, pow_succ, mul_pow]; ring
  have divg : (∑' _ : ℕ, ENNReal.ofReal (2 * (p : ℝ))) = ∞ :=
    ENNReal.tsum_const_eq_top_of_ne_zero (by positivity)
  exact top_unique (divg ▸ tsum_le_tsum lower)

end GalacticBananas
