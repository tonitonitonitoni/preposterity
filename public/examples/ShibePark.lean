/-!
# The Shibe Park counterexample

A finite, authored interpretation of the Grothendieck joke inspired by
Pete Adelis's Rules of Scientific Heckling (1948).
https://www.baseball-almanac.com/legendary/liheckl.shtml

Standalone Lean regression for a prospective semantic-policy interface.
The labels are test inputs, not inferred meanings or historical claims.
No dependency on Mathlib, FRET, eFLINT, or a language classifier.
-/

namespace ShibePark

/-- Every factor of an admitted string is itself admitted. -/
def FactorClosed (H : String → Prop) : Prop :=
  ∀ x m y, H (x ++ m ++ y) → H m

/-- A finite interpretation of the four stipulated joke verdicts. -/
def admits (s : String) : Prop :=
  s = "Groth" ∨ s = "dieck" ∨ s = "Grothendieck"

theorem spelling : ("Groth" ++ "en" ++ "dieck" : String) = "Grothendieck" := by
  decide

theorem groth_admitted : admits "Groth" := Or.inl rfl

theorem dieck_admitted : admits "dieck" := Or.inr (Or.inl rfl)

theorem en_not_admitted : ¬ admits "en" := by
  unfold admits
  decide

theorem name_admitted : admits "Grothendieck" := Or.inr (Or.inr rfl)

/-- Any predicate satisfying the two stipulated verdicts fails factor closure. -/
theorem no_factor_closure (H : String → Prop)
    (hEn : ¬ H "en") (hName : H "Grothendieck") : ¬ FactorClosed H := by
  intro h
  apply hEn
  exact h "Groth" "en" "dieck" (spelling.symm ▸ hName)

/-- A concrete witness, with no assumptions on an external policy. -/
theorem shibe_park_counterexample : ¬ FactorClosed admits :=
  no_factor_closure admits en_not_admitted name_admitted

/-- In particular, Boolean conjunction cannot implement all concatenation decisions. -/
theorem not_conjunctive :
    ¬ (∀ x y : String, admits (x ++ y) ↔ admits x ∧ admits y) := by
  intro h
  apply en_not_admitted
  have hn : admits (("Groth" ++ "en") ++ "dieck") := spelling.symm ▸ name_admitted
  exact ((h "Groth" "en").mp ((h ("Groth" ++ "en") "dieck").mp hn).1).2

inductive Reading where
  | playerReference
  | neutralFragment
  | prohibitedJoke
  | unresolved
  deriving DecidableEq, Repr

inductive Verdict where
  | admit
  | reject
  | undetermined
  deriving DecidableEq, Repr

structure Utterance where
  surface : String
  reading : Reading
  deriving DecidableEq, Repr

/-- Evaluate stipulated semantic evidence, without pretending to classify language. -/
def evaluate (u : Utterance) : Verdict :=
  match u.reading with
  | .playerReference => .admit
  | .neutralFragment => .admit
  | .prohibitedJoke => .reject
  | .unresolved => .undetermined

-- Regression cases: a proper name, wordplay, neutral mention and missing evidence.
example : evaluate ⟨"Groth", .playerReference⟩ = .admit := rfl
example : evaluate ⟨"dieck", .playerReference⟩ = .admit := rfl
example : evaluate ⟨"en", .prohibitedJoke⟩ = .reject := rfl
example : evaluate ⟨"en", .neutralFragment⟩ = .admit := rfl
example : evaluate ⟨"Grothendieck", .playerReference⟩ = .admit := rfl
example : evaluate ⟨"Grothendieck", .prohibitedJoke⟩ = .reject := rfl
example : evaluate ⟨"Grothendieck", .unresolved⟩ = .undetermined := rfl

/-- No surface-only decision function can agree with all these labelled readings. -/
theorem no_surface_only_evaluator :
    ¬ ∃ f : String → Verdict, ∀ u : Utterance, f u.surface = evaluate u := by
  rintro ⟨f, hf⟩
  have ha : f "en" = .admit := hf ⟨"en", .neutralFragment⟩
  have hr : f "en" = .reject := hf ⟨"en", .prohibitedJoke⟩
  have contradiction : Verdict.admit = Verdict.reject := ha.symm.trans hr
  cases contradiction

end ShibePark

#print axioms ShibePark.shibe_park_counterexample
#print axioms ShibePark.not_conjunctive
#print axioms ShibePark.no_surface_only_evaluator
