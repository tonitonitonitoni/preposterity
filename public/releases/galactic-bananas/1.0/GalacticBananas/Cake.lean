module

public import Mathlib.Topology.Instances.CantorSet
public import Mathlib.Tactic

/-! An exact real-valued record and finite-resolution obstructions. -/

@[expose] public section

namespace GalacticBananas
open Real

abbrev UniverseRecord := ℕ → Bool

def cakeDigit (u : UniverseRecord) (n : ℕ) : Fin 3 := cond (u n) 2 0

/-- Turn successive bits into the ternary digits 0 and 2 after the point. -/
noncomputable def cakeCoordinate (u : UniverseRecord) : ℝ := ofDigits (cakeDigit u)

theorem cake_range (u : UniverseRecord) : cakeCoordinate u ∈ Set.Icc (0 : ℝ) 1 :=
  ⟨ofDigits_nonneg _, ofDigits_le_one _⟩

theorem cake_injective : Function.Injective cakeCoordinate := by
  intro u v eq
  have digit_ne_one (w : UniverseRecord) (n : ℕ) : cakeDigit w n ≠ 1 := by
    cases h : w n <;> simp [cakeDigit, h]
  have digits := ofDigits_zero_two_sequence_unique (digit_ne_one u) (digit_ne_one v) eq
  funext n
  have hn := congrFun digits n
  cases hu : u n <;> cases hv : v n <;> simp_all [cakeDigit]

/-- A shared prefix of length `m` leaves the coordinate in one interval of width `3⁻ᵐ`. -/
theorem cake_prefix_bound {u v : UniverseRecord} {m : ℕ} (h : ∀ i < m, u i = v i) :
    |cakeCoordinate u - cakeCoordinate v| ≤ (3 : ℝ)⁻¹ ^ m := by
  simpa only [cakeCoordinate, inv_pow, Nat.cast_ofNat] using
    (abs_ofDigits_sub_ofDigits_le (x := cakeDigit u) (y := cakeDigit v)
      (fun i hi ↦ congrArg (fun bit ↦ cond bit (2 : Fin 3) 0) (h i hi)))

def singleBit (m : ℕ) : UniverseRecord := fun k ↦ decide (k = m)

theorem singleBit_injective : Function.Injective singleBit := by
  intro n m h
  have hn := congrFun h n
  simpa [singleBit] using hn.symm

theorem cake_arbitrarily_close (ε : ℝ) (hε : 0 < ε) :
    ∃ u v, u ≠ v ∧ |cakeCoordinate u - cakeCoordinate v| < ε := by
  obtain ⟨m, hm⟩ := exists_pow_lt_of_lt_one hε (by norm_num : (3 : ℝ)⁻¹ < 1)
  refine ⟨fun _ ↦ false, singleBit m, ?_, lt_of_le_of_lt (cake_prefix_bound ?_) hm⟩
  · intro eq
    have at_m := congrFun eq m
    simp [singleBit] at at_m
  · intro i hi
    simp [singleBit, hi.ne]

/-- Every sensor with a finite output type confuses some two distinct records. -/
theorem finite_sensor_collision {Readout : Type*} [Finite Readout]
    (sensor : UniverseRecord → Readout) : ∃ u v, u ≠ v ∧ sensor u = sensor v := by
  classical
  by_contra! recoverable
  have hinj : Function.Injective sensor := fun _ _ h ↦ by
    by_contra ne
    exact recoverable _ _ ne h
  let : Finite ℕ := Finite.of_injective _ (hinj.comp singleBit_injective)
  exact not_finite ℕ

/-- The sum changes when either input alone changes, yet two distinct states coincide. -/
theorem additive_observation :
    let signal : ℕ × ℕ → ℕ := fun (x, y) ↦ x + y
    signal (0, 0) ≠ signal (1, 0) ∧ signal (0, 0) ≠ signal (0, 1) ∧
      ¬ Function.Injective signal := by
  refine ⟨by decide, by decide, ?_⟩
  intro injective
  have eq := injective (a₁ := (1, 0)) (a₂ := (0, 1)) rfl
  exact (by decide : ((1, 0) : ℕ × ℕ) ≠ (0, 1)) eq

/-- With positive homogeneous valuations, envy-freeness of two shares forces equal lengths. -/
theorem homogeneous_envy_free_iff (value : Fin 2 → ℝ) (positive : ∀ i, 0 < value i)
    (share : Fin 2 → ℝ) :
    (∀ i j, value i * share j ≤ value i * share i) ↔ share 0 = share 1 := by
  constructor
  · intro envyFree
    exact le_antisymm ((mul_le_mul_iff_right₀ (positive 1)).mp (envyFree 1 0))
      ((mul_le_mul_iff_right₀ (positive 0)).mp (envyFree 0 1))
  · intro same i j
    have const : ∀ k : Fin 2, share k = share 0 := by
      intro k
      fin_cases k
      · rfl
      · exact same.symm
    rw [const i, const j]

end GalacticBananas
