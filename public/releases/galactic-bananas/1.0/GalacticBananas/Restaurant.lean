module

public import GalacticBananas.Bills
public import GalacticBananas.Exhibits
public import GalacticBananas.Gobel
public import GalacticBananas.Recursion
public import GalacticBananas.Zeno
public import Mathlib.Data.Finsupp.Multiset
public import Mathlib.Data.Sym.Card

/-! Composition of the checked models at the six-seat, 42-credit table. -/

@[expose] public section

namespace GalacticBananas
open scoped ENNReal
open MeasureTheory

/-- Count each seat's occurrences in a multiset of credits. -/
noncomputable def allocationEquiv (n amount : ℕ) :
    Sym (Fin n) amount ≃ {x : Allocation n // total x = amount} := by
  let counts : Multiset (Fin n) ≃ Allocation n :=
    Multiset.toFinsupp.toEquiv.trans Finsupp.equivFunOnFinite
  change {s : Multiset (Fin n) // s.card = amount} ≃ _
  refine counts.subtypeEquiv fun s ↦ ?_
  have eq : total (counts s) = s.card := by
    let f := s.toFinsupp
    have h := Finsupp.card_toMultiset f
    rw [Multiset.toFinsupp_toMultiset, Finsupp.sum_fintype _ _ (fun _ ↦ rfl)] at h
    exact h.symm
  rw [eq]

theorem allocation_count (n amount : ℕ) :
    Nat.card {x : Allocation n // total x = amount} = n.multichoose amount := by
  rw [← Nat.card_congr (allocationEquiv n amount), Nat.card_eq_fintype_card,
    Sym.card_sym_fin_eq_multichoose]

abbrev TableAllocation := {x : Allocation 6 // total x = 42}

theorem table_count : Nat.card TableAllocation = 1533939 := by
  rw [allocation_count, Nat.multichoose_eq]
  decide +kernel

def equalTable : TableAllocation := ⟨fun _ ↦ 7, six_diners_seven_each.1⟩

/-- Every menu outcome can settle at the designated equal allocation using unit transfers. -/
theorem table_can_settle (x : TableAllocation) : Reachable x.val equalTable.val :=
  bill_reachability.mpr (x.property.trans equalTable.property.symm)

/-- One specified outcome of uniform sampling has the reciprocal of the menu size as its mass. -/
noncomputable def tableSuccess : unitInterval :=
  ⟨1 / (Nat.card TableAllocation : ℝ), by rw [table_count]; norm_num⟩

theorem table_success_eq : (tableSuccess : ℝ) = 1 / 1533939 := by
  simp [tableSuccess, table_count]

private theorem table_success_ne_zero : tableSuccess ≠ 0 := by
  intro eq
  have h := congrArg Subtype.val eq
  rw [table_success_eq] at h
  norm_num at h

/-- Under independent uniform draws, the stipulated first-success law is geometric
with the parameter obtained from the checked count of allocations. -/
theorem table_drive :
    ProbabilityTheory.geometricMeasure tableSuccess {n | arrival n < 1} = 1 ∧
      (∫ n, (↑(n + 1 : ℕ) : ℝ) ∂ProbabilityTheory.geometricMeasure tableSuccess) = 1533939 ∧
      (∫⁻ n, ENNReal.ofReal (peakRate n) ∂ProbabilityTheory.geometricMeasure tableSuccess) = ⊤ := by
  refine ⟨zeno_deadline _ table_success_ne_zero, ?_, ?_⟩
  · rw [zeno_expected_trials table_success_ne_zero, table_success_eq]
    norm_num
  · apply zeno_infinite_expected_peak table_success_ne_zero
    rw [table_success_eq]
    norm_num

/-- The 42/43 coincidence names two independent failure boundaries. -/
theorem forty_two_boundary :
    Nuggets 42 ∧ ¬ Nuggets 43 ∧ (∃ z : ℤ, gobel 42 = z) ∧ ¬ (∃ z : ℤ, gobel 43 = z) :=
  ⟨nuggets_42, nuggets_not_43, (gobel_integral_iff 42).mpr (by decide),
    fun h ↦ (by decide : ¬ 43 ≤ 42) ((gobel_integral_iff 43).mp h)⟩

end GalacticBananas
