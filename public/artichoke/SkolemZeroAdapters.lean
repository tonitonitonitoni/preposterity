/-!
Readable adapters for the published Alpöge–Anonymous–Claude proof.
RECONSTRUCTION CANDIDATES: not compiled or admitted by Artichoke/Audrey.
External verification: https://math.mit.edu/~drew/alpoge-anon-claude/project-03/index.html#SkolemProblemProved
Requires the original project-03 environment, Lean 4.34.1 and Mathlib d13f23b7.
These statements project existing results; they do not constitute novel proofs.
-/
import Statements.SkolemProblemProved

namespace Preposterity.Skolem.Zero

open SkolemProblem.Arithmetic.Roth.Subspace

theorem decide_zero : SkolemDecidable := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.1

theorem compute_zero_set : SkolemZeroSet := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.2.1

theorem first_zero_bound : skolemBound_explicit := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.2.2.1

theorem bound_is_computable : computable_skolemExplicit := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.2.2.2.1

theorem decide_simple_nonnegativity : positivityDecision := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.2.2.2.2.1

theorem eventual_zero_periodicity : skolemZerosPeriodic_explicit := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.2.2.2.2.2.1

theorem explicit_simple_nonnegativity_threshold : positivity_explicit := by
  have h : SkolemProblem.Statement := w106464.w765667
  unfold SkolemProblem.Statement at h
  exact h.2.2.2.2.2.2

end Preposterity.Skolem.Zero
