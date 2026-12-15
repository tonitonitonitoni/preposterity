/-! The Shibe Park Counterexample: first pitch.
    https://tonitonitonitoni.github.io/preposterity/read/shibe-park-counterexample/
    This beginner example requires only core Lean. -/

#eval "Groth" ++ "en" ++ "dieck"

def allowed (word : String) : Bool :=
  word == "Groth" || word == "dieck"
    || word == "Grothendieck"

#eval allowed "en"
#eval allowed "Grothendieck"

example : allowed "en" = false := by decide
example : allowed ("Groth" ++ "en" ++ "dieck") = true := by decide

theorem shibePark :
    ¬ (∀ left middle right : String,
      allowed (left ++ middle ++ right) = true →
      allowed middle = true) := by
  intro rule
  have h := rule "Groth" "en" "dieck" (by decide)
  have bad : allowed "en" = false := by decide
  rw [bad] at h
  cases h
