module

public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import Mathlib.Algebra.BigOperators.Group.Finset.Piecewise
public import Mathlib.Logic.Relation
public import Mathlib.Tactic

/-! Restaurant arithmetic in indivisible nonnegative credits. -/

@[expose] public section

namespace GalacticBananas

/-- Decode two digits using the recorded radix. Bounds on the digits are separate. -/
def decode (base high low : Nat) : Nat := high * base + low

theorem alice_table (n : Nat) (hn : 3 ≤ n) :
    n - 3 < 3 * n + 3 ∧ decode (3 * n + 3) 1 (n - 3) = 4 * n := by
  unfold decode
  omega

theorem receipt_11 (amount : Nat) (h : 3 ≤ amount) :
    1 < amount - 1 ∧ decode (amount - 1) 1 1 = amount := by
  unfold decode
  omega

theorem receipt_digits_alone_ambiguous :
    decode 41 1 1 = 42 ∧ decode 42 1 1 = 43 ∧ decode 41 1 1 ≠ decode 42 1 1 := by
  decide

abbrev Allocation (n : Nat) := Fin n → Nat

def total (x : Allocation n) : Nat := ∑ i, x i

/-- Add one credit at a nominated seat. -/
def credit (z : Allocation n) (seat : Fin n) : Allocation n :=
  fun i ↦ z i + if i = seat then 1 else 0

/-- A single transfer removes one existing credit and gives it to a different seat. -/
def Transfer (x y : Allocation n) : Prop :=
  ∃ (z : Allocation n) (i j : Fin n), i ≠ j ∧ x = credit z i ∧ y = credit z j

abbrev Reachable (x y : Allocation n) : Prop := Relation.ReflTransGen Transfer x y

theorem total_credit (z : Allocation n) (i : Fin n) :
    total (credit z i) = total z + 1 := by
  simp [total, credit, Finset.sum_add_distrib]

theorem transfer_total {x y : Allocation n} (h : Transfer x y) : total x = total y := by
  obtain ⟨z, i, j, _, rfl, rfl⟩ := h
  simp [total_credit]

private theorem transfer_symm {x y : Allocation n} (h : Transfer x y) : Transfer y x := by
  obtain ⟨z, i, j, hij, rfl, rfl⟩ := h
  exact ⟨z, j, i, hij.symm, rfl, rfl⟩

private theorem reachable_symm {x y : Allocation n} (path : Reachable x y) :
    Reachable y x := by
  induction path with
  | refl => exact Relation.ReflTransGen.refl
  | tail _ step ih => exact Relation.ReflTransGen.head (transfer_symm step) ih

private def collected (i : Fin n) (b : Nat) : Allocation n :=
  fun j ↦ if j = i then b else 0

private theorem reach_collected (hub : Fin n) (x : Allocation n) :
    Reachable x (collected hub (total x)) := by
  classical
  by_cases held : ∀ j, j ≠ hub → x j = 0
  · have hx : x = collected hub (x hub) := by
      funext j
      by_cases h : j = hub
      · subst j
        simp [collected]
      · simp [collected, h, held j h]
    have htotal : total x = x hub := by
      conv_lhs => rw [hx]
      simp [total, collected]
    rw [htotal, ← hx]
  · push Not at held
    obtain ⟨donor, hdonor, hpos⟩ := held
    let z : Allocation n := fun i ↦ x i - if i = donor then 1 else 0
    let y := credit z hub
    have hx : x = credit z donor := by
      funext j
      by_cases h : j = donor
      · subst j
        simp [z, credit]
        omega
      · simp [z, credit, h]
    have hxy : Transfer x y := ⟨z, donor, hub, hdonor, hx, rfl⟩
    have htotal := transfer_total hxy
    have hhub : y hub = x hub + 1 := by simp [y, z, credit, hdonor.symm]
    have hbound : y hub ≤ total y := by
      exact Finset.single_le_sum (f := y) (fun _ _ ↦ Nat.zero_le _) (Finset.mem_univ hub)
    have hlt : total y - y hub < total x - x hub := by omega
    have rest := reach_collected hub y
    rw [← htotal] at rest
    exact Relation.ReflTransGen.head hxy rest
termination_by total x - x hub

/-- Any two nonnegative allocations are connected by unit transfers exactly when their
totals agree. The zero-diner case has a single allocation. -/
theorem bill_reachability {x y : Allocation n} : Reachable x y ↔ total x = total y := by
  constructor
  · intro path
    induction path with
    | refl => rfl
    | tail _ step ih => exact ih.trans (transfer_total step)
  · intro eq
    cases n with
    | zero =>
      have : x = y := funext fun i ↦ Fin.elim0 i
      subst y
      exact Relation.ReflTransGen.refl
    | succ n =>
      have left := reach_collected (0 : Fin (n + 1)) x
      have right := reach_collected (0 : Fin (n + 1)) y
      rw [← eq] at right
      exact left.trans (reachable_symm right)

/-- Exact equality of shares in the indivisible-credit model is a divisibility condition. -/
theorem equal_bill_iff (n amount : Nat) :
    (∃ x : Allocation n, total x = amount ∧ ∃ k, ∀ i, x i = k) ↔ n ∣ amount := by
  constructor
  · rintro ⟨x, hx, k, hk⟩
    refine ⟨k, ?_⟩
    have : x = fun _ ↦ k := funext hk
    simpa [this, total] using hx.symm
  · rintro ⟨k, rfl⟩
    exact ⟨fun _ ↦ k, by simp [total], k, fun _ ↦ rfl⟩

theorem six_diners_seven_each :
    total (fun _ : Fin 6 ↦ 7) = 42 ∧ decode 41 1 1 = 42 := by
  simp [total, decode]

/-- Conservation leaves the allocation underdetermined, even at the advertised bill. -/
theorem same_bill_different_shares :
    ∃ x y : Allocation 6, total x = 42 ∧ Reachable x y ∧ x ≠ y := by
  refine ⟨collected 0 42, fun _ ↦ 7, ?_, ?_, ?_⟩
  · simp [total, collected]
  · apply bill_reachability.mpr
    simp [total, collected]
  · intro h
    have h0 := congrFun h 0
    simp [collected] at h0

end GalacticBananas
