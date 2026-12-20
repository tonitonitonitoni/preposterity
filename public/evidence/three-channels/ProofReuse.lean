import Mathlib.Tactic
namespace ProofReuse
theorem three_channel (a b c : ℝ) :
    (a^2 + b^2 + c^2)^2 ≤ 3 * (a^4 + b^4 + c^4) := by
  have h : 0 ≤ (a^2-b^2)^2 + (a^2-c^2)^2 + (b^2-c^2)^2 := by positivity
  linarith only [h]
theorem budget {ι : Type*} (s : Finset ι) (a b c : ι → ℝ)
    (A B C : ℝ) (ha : ∑ i ∈ s, (a i)^4 ≤ A)
    (hb : ∑ i ∈ s, (b i)^4 ≤ B) (hc : ∑ i ∈ s, (c i)^4 ≤ C) :
    ∑ i ∈ s, ((a i)^2 + (b i)^2 + (c i)^2)^2 ≤ 3 * (A + B + C) := by
  calc
    _ ≤ ∑ i ∈ s, 3 * ((a i)^4 + (b i)^4 + (c i)^4) :=
      Finset.sum_le_sum fun i _ => three_channel _ _ _
    _ ≤ _ := by
      rw [← Finset.mul_sum, Finset.sum_add_distrib, Finset.sum_add_distrib]
      exact mul_le_mul_of_nonneg_left (add_le_add (add_le_add ha hb) hc) (by norm_num)
theorem sharp (K : ℝ) (h : ∀ a b c : ℝ,
    (a^2+b^2+c^2)^2 ≤ K * (a^4+b^4+c^4)) : 3 ≤ K := by
  have w := h 1 1 1
  norm_num at w
  linarith
#print axioms three_channel
#print axioms budget
#print axioms sharp
end ProofReuse
