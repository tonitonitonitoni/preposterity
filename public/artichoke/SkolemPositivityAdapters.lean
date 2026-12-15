/-!
Readable adapters for the published Alpöge–Anonymous–Claude proof.
RECONSTRUCTION CANDIDATES: not compiled or admitted by Artichoke/Audrey.
External verification: https://math.mit.edu/~drew/alpoge-anon-claude/project-03/index.html#SkolemPositivityProved
Requires the original project-03 environment, Lean 4.34.1 and Mathlib d13f23b7.
These statements project existing results; they do not constitute novel proofs.
-/
import Statements.SkolemPositivityProved

namespace Preposterity.Skolem.Positivity

open SkolemPositivity.Arithmetic.Roth.Positivity

theorem residue_exp_poly_representation : ClassFormExists := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.1

theorem representation_multiplicity_bound : ClassFormCount := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.1

theorem effective_sign_threshold : SignThresholdEffective := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.1

theorem stable_or_oscillating_class : PositivityStableOrOscillating := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.1

theorem tame_class : PositivityTame := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.2.1

theorem simple_dominant_class : PositivitySimpleDominant := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.2.2.1

theorem decide_order_at_most_five : PositivityOrderFive := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.2.2.2.1

theorem simple_list_has_dominant_degree_zero : simpleListDominant := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.2.2.2.2.1

theorem decide_simple_nonnegativity : positivitySimple := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.2.2.2.2.2.1

theorem decide_ultimate_simple_nonnegativity : ultimatePositivitySimple := by
  have h : SkolemPositivity.Statement := w888854.w765667
  unfold SkolemPositivity.Statement at h
  exact h.2.2.2.2.2.2.2.2.2

end Preposterity.Skolem.Positivity
