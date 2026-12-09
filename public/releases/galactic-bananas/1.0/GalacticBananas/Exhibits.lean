module

public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Tactic

/-! The catering obstruction and two interpretations of a universal guarantee. -/

@[expose] public section

namespace GalacticBananas

/-- Attainability under the stipulated 6, 9, 20 menu. -/
def Nuggets (n : Nat) : Prop := ∃ a b c : Nat, 6 * a + 9 * b + 20 * c = n

theorem nuggets_42 : Nuggets 42 := ⟨7, 0, 0, rfl⟩

theorem nuggets_not_43 : ¬ Nuggets 43 := by
  rintro ⟨a, b, c, h⟩
  omega

private theorem nuggets_add_six {n : Nat} (h : Nuggets n) : Nuggets (n + 6) := by
  obtain ⟨a, b, c, habc⟩ := h
  exact ⟨a + 1, b, c, by omega⟩

theorem nuggets_above_43 (n : Nat) (h : 43 < n) : Nuggets n := by
  induction n using Nat.strong_induction_on with
  | ind n ih =>
    by_cases high : 50 ≤ n
    · have step := nuggets_add_six (ih (n - 6) (by omega) (by omega))
      rwa [show n - 6 + 6 = n by omega] at step
    · have cases : n = 44 ∨ n = 45 ∨ n = 46 ∨ n = 47 ∨ n = 48 ∨ n = 49 := by omega
      rcases cases with rfl | rfl | rfl | rfl | rfl | rfl
      · exact ⟨1, 2, 1, rfl⟩
      · exact ⟨0, 5, 0, rfl⟩
      · exact ⟨1, 0, 2, rfl⟩
      · exact ⟨0, 3, 1, rfl⟩
      · exact ⟨8, 0, 0, rfl⟩
      · exact ⟨0, 1, 2, rfl⟩

theorem nuggets_frobenius_43 : ¬ Nuggets 43 ∧ ∀ n > 43, Nuggets n :=
  ⟨nuggets_not_43, nuggets_above_43⟩

/-- A coordinator exists in every nonempty pub for every drinking predicate. -/
theorem drinker {Pub : Type*} (inhabited : Nonempty Pub) (drinking : Pub → Prop) :
    ∃ x, drinking x → ∀ y, drinking y := by
  classical
  by_cases all : ∀ y, drinking y
  · obtain ⟨x⟩ := inhabited
    exact ⟨x, fun _ ↦ all⟩
  · push Not at all
    obtain ⟨x, hx⟩ := all
    exact ⟨x, fun drinks ↦ (hx drinks).elim⟩

theorem dry_pub :
    (∃ _ : Unit, False → ∀ _ : Unit, False) ∧ ¬ (∀ _ : Unit, False) :=
  ⟨drinker ⟨()⟩ (fun _ ↦ False), fun all ↦ all ()⟩

abbrev Pen := Fin 2

def lionInitial (_ : Pen) : ℚ := 1 / 2
def lionTransition (_ _ : Pen) : ℚ := 1 / 2

/-- The joint mass of the initial and subsequent location. -/
def lionJoint (i j : Pen) : ℚ := lionInitial i * lionTransition i j

theorem lion_probability_model :
    (∀ i, 0 ≤ lionInitial i) ∧ (∑ i, lionInitial i) = 1 ∧
      ∀ i, (∀ j, 0 ≤ lionTransition i j) ∧ (∑ j, lionTransition i j) = 1 := by
  norm_num [lionInitial, lionTransition, Fin.sum_univ_two]

theorem lion_stationary (j : Pen) : (∑ i, lionJoint i j) = lionInitial j := by
  norm_num [lionJoint, lionInitial, lionTransition, Fin.sum_univ_two]

/-- Sum the joint law off the diagonal. -/
theorem lion_moves_with_probability_half :
    (∑ i : Pen, ∑ j : Pen, if i = j then 0 else lionJoint i j) = 1 / 2 := by
  norm_num [Fin.sum_univ_two, lionJoint, lionInitial, lionTransition]

end GalacticBananas
