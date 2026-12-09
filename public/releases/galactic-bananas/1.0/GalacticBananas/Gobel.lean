module

public import Mathlib.NumberTheory.Padics.PadicVal.Basic
public import Mathlib.Data.Nat.ModEq
public import Mathlib.Tactic

/-! Göbel's sequence. Shrinking moduli certify the first obstruction,
and a negative 43-adic valuation propagates it forever. -/

@[expose] public section

namespace GalacticBananas

/-- The positive-index part, with `gobelPos n = g_(n+1)`. -/
def gobelPos : ℕ → ℚ
  | 0 => 2
  | n + 1 =>
    gobelPos n * (↑(n + 1 : ℕ) + gobelPos n) / ↑(n + 2 : ℕ)

def gobel : ℕ → ℚ
  | 0 => 1
  | n + 1 => gobelPos n

/-- The two-term recursion agrees with Göbel's sum of squares definition. -/
theorem gobel_sum_recurrence (n : ℕ) :
    (↑(n + 1 : ℕ) : ℚ) * gobel (n + 1) =
      1 + ∑ j ∈ Finset.range (n + 1), gobel j ^ 2 := by
  induction n with
  | zero => norm_num [gobel, gobelPos]
  | succ n ih =>
    rw [Finset.sum_range_succ]
    have increment : (↑(n + 2 : ℕ) : ℚ) * gobel (n + 2) =
        (↑(n + 1 : ℕ) : ℚ) * gobel (n + 1) + gobel (n + 1) ^ 2 := by
      simp only [gobel]
      rw [gobelPos]
      field_simp
    change (↑(n + 2 : ℕ) : ℚ) * gobel (n + 2) =
      1 + ((∑ j ∈ Finset.range (n + 1), gobel j ^ 2) + gobel (n + 1) ^ 2)
    rw [increment, ih, add_assoc]

private theorem gobelPos_positive (n : ℕ) : 0 < gobelPos n := by
  induction n with
  | zero => norm_num [gobelPos]
  | succ n ih =>
    rw [gobelPos]
    positivity

/-- Product of the first `k` terms of 43, 42, 41, … . -/
private def descendingProduct : ℕ → ℕ
  | 0 => 1
  | k + 1 => (43 - k) * descendingProduct k

/-- At index `n+1`, retain precisely the later denominators through 43. -/
private def modulus (n : ℕ) : ℕ := descendingProduct (42 - n)

private theorem modulus_step {n : ℕ} (hn : n < 42) :
    modulus n = (n + 2) * modulus (n + 1) := by
  unfold modulus
  have h : 42 - n = (42 - (n + 1)) + 1 := by omega
  rw [h, descendingProduct, show 43 - (42 - (n + 1)) = n + 2 by omega]

private def residue : ℕ → ℕ
  | 0 => 2
  | n + 1 => (residue n * (n + 1 + residue n) / (n + 2)) % modulus (n + 1)

private def candidate (n : ℕ) : ℕ := residue n * (n + 1 + residue n)

-- Kernel reduction checks 41 exact divisions in the residue table.
private theorem initial_divisions : ∀ i : Fin 41, (i.val + 2) ∣ candidate i.val := by
  decide +kernel

private theorem residue_at_42 : residue 41 = 33 := by
  decide +kernel

private theorem gobel_obstruction_residue : candidate 41 % 43 = 24 := by
  rw [candidate, residue_at_42]

private theorem numerator_congruent {n x : ℕ} (h : x ≡ residue n [MOD modulus n]) :
    x * (n + 1 + x) ≡ candidate n [MOD modulus n] :=
  h.mul (Nat.ModEq.rfl.add h)

private theorem gobel_integer_representative {n : ℕ} (hn : n ≤ 41) :
    ∃ x : ℕ, gobelPos n = x ∧ x ≡ residue n [MOD modulus n] := by
  induction n with
  | zero => exact ⟨2, by norm_num [gobelPos], Nat.ModEq.rfl⟩
  | succ n ih =>
    have bound : n < 41 := by omega
    obtain ⟨x, hx, hmod⟩ := ih (by omega)
    let num := x * (n + 1 + x)
    let y := num / (n + 2)
    let q := candidate n / (n + 2)
    have hn' : n < 42 := by omega
    have hdiv : n + 2 ∣ candidate n := initial_divisions ⟨n, bound⟩
    have hnum : num ≡ candidate n [MOD (n + 2) * modulus (n + 1)] := by
      rw [← modulus_step hn']
      exact numerator_congruent hmod
    have hdiv' : n + 2 ∣ num :=
      Nat.modEq_zero_iff_dvd.mp
        ((hnum.of_dvd (dvd_mul_right _ _)).trans (Nat.modEq_zero_iff_dvd.mpr hdiv))
    have hnum' : num = (n + 2) * y := (Nat.mul_div_cancel' hdiv').symm
    have hq : candidate n = (n + 2) * q := (Nat.mul_div_cancel' hdiv).symm
    refine ⟨y, ?_, ?_⟩
    · rw [gobelPos, hx, div_eq_iff (by positivity)]
      calc
        _ = (↑(n + 2 : ℕ) : ℚ) * y := by exact_mod_cast hnum'
        _ = _ := mul_comm _ _
    · rw [hnum', hq] at hnum
      have hcancel : y ≡ q [MOD modulus (n + 1)] :=
        Nat.ModEq.mul_left_cancel' (by omega : n + 2 ≠ 0) hnum
      exact hcancel.trans (Nat.mod_modEq _ _).symm

private theorem prime_43 : Nat.Prime 43 := by norm_num

theorem gobel_valuation_at_43 : padicValRat 43 (gobel 43) = -1 := by
  let : Fact (Nat.Prime 43) := ⟨prime_43⟩
  obtain ⟨x, hx, hmod⟩ := gobel_integer_representative (n := 41) (by decide)
  let num := x * (42 + x)
  have hmodulus : modulus 41 = 43 := by decide +kernel
  have hcong : num ≡ candidate 41 [MOD 43] := by
    rw [← hmodulus]
    exact numerator_congruent hmod
  have hnot : ¬ 43 ∣ num := by
    intro dvd
    have hz : num % 43 = 0 := Nat.dvd_iff_mod_eq_zero.mp dvd
    change num % 43 = candidate 41 % 43 at hcong
    rw [gobel_obstruction_residue, hz] at hcong
    omega
  have hq : gobel 43 = (↑num : ℚ) / (43 : ℚ) := by
    change gobelPos 42 = _
    rw [gobelPos, hx]
    simp [num]
  have hne : num ≠ 0 := fun e ↦ hnot (e ▸ dvd_zero _)
  rw [hq, padicValRat.div (by exact_mod_cast hne) (by norm_num), padicValRat.of_nat,
    multiplicity_eq_zero_of_not_dvd hnot]
  have hself : padicValRat 43 (43 : ℚ) = 1 := padicValRat.self (by decide : 1 < 43)
  rw [hself]
  decide

private theorem gobel_valuation_negative {n : ℕ} (hn : 42 ≤ n) :
    padicValRat 43 (gobelPos n) < 0 := by
  let : Fact (Nat.Prime 43) := ⟨prime_43⟩
  induction n, hn using Nat.le_induction with
  | base =>
    change padicValRat 43 (gobel 43) < 0
    rw [gobel_valuation_at_43]
    decide
  | succ n _ ih =>
    have gpos := gobelPos_positive n
    have nat_nonneg := zero_le_padicValRat_of_nat (p := 43) (n + 1)
    have val_sum : padicValRat 43 (↑(n + 1 : ℕ) + gobelPos n) =
        padicValRat 43 (gobelPos n) := by
      rw [add_comm]
      exact padicValRat.add_eq_of_lt (by positivity) gpos.ne' (by positivity)
        (ih.trans_le nat_nonneg)
    rw [gobelPos, padicValRat.div (by positivity) (by positivity),
      padicValRat.mul gpos.ne' (by positivity), val_sum]
    have den_nonneg := zero_le_padicValRat_of_nat (p := 43) (n + 2)
    omega

/-- Exactly the 43 indices from 0 through 42 are integral. -/
theorem gobel_integral_iff (n : ℕ) : (∃ z : ℤ, gobel n = z) ↔ n ≤ 42 := by
  cases n with
  | zero => exact ⟨fun _ ↦ by decide, fun _ ↦ ⟨1, by norm_num [gobel]⟩⟩
  | succ n =>
    constructor
    · rintro ⟨z, hz⟩
      by_contra! high
      have hneg := gobel_valuation_negative (n := n) (by omega)
      change gobelPos n = ↑z at hz
      rw [hz, padicValRat.of_int_multiplicity] at hneg
      omega
    · intro h
      obtain ⟨x, hx, _⟩ := gobel_integer_representative (n := n) (by omega)
      exact ⟨x, by simpa [gobel] using hx⟩

end GalacticBananas
