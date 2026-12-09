module

public import Mathlib.Data.List.Basic

/-! Finite-list instances of banana split and envelope fusion. -/

@[expose] public section

namespace GalacticBananas

/-- Meijer–Fokkinga–Paterson banana split, specialized to finite right folds. -/
theorem banana_split (f : α → β → β) (g : α → γ → γ)
    (a : β) (b : γ) (xs : List α) :
    (xs.foldr f a, xs.foldr g b) =
      xs.foldr (fun x (u, v) ↦ (f x u, g x v)) (a, b) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simpa only [List.foldr_cons] using congrArg (fun (u, v) ↦ (f x u, g x v)) ih

/-- Generate at most `fuel` route entries. `none` permits early termination. -/
def unfoldRoute (next : σ → Option (α × σ)) : Nat → σ → List α
  | 0, _ => []
  | fuel + 1, state =>
    match next state with
    | none => []
    | some (entry, state') => entry :: unfoldRoute next fuel state'

/-- Fold while generating entries. There is no route-list constructor in this definition. -/
def envelope (next : σ → Option (α × σ)) (fold : α → β → β)
    (zero : β) : Nat → σ → β
  | 0, _ => zero
  | fuel + 1, state =>
    match next state with
    | none => zero
    | some (entry, state') => fold entry (envelope next fold zero fuel state')

/-- The fused computation has the same result as materialization followed by a right fold. -/
theorem envelope_fusion (next : σ → Option (α × σ)) (fold : α → β → β)
    (zero : β) (fuel : Nat) (state : σ) :
    envelope next fold zero fuel state = (unfoldRoute next fuel state).foldr fold zero := by
  induction fuel generalizing state with
  | zero => rfl
  | succ fuel ih =>
    cases h : next state <;> simp [envelope, unfoldRoute, h, ih]

/-- Navigation and billing can consume the same generated route through one envelope. -/
theorem split_envelope (next : σ → Option (α × σ)) (f : α → β → β)
    (g : α → γ → γ) (a : β) (b : γ) (fuel : Nat) (state : σ) :
    (envelope next f a fuel state, envelope next g b fuel state) =
      envelope next (fun x (u, v) ↦ (f x u, g x v)) (a, b) fuel state := by
  simp only [envelope_fusion]
  exact banana_split f g a b (unfoldRoute next fuel state)

/-- A list paramorphism gives the step both the original tail and its recursively computed value. -/
def barbedWire (step : α → List α → β → β) (nil : β) : List α → β
  | [] => nil
  | x :: tail => step x tail (barbedWire step nil tail)

/-- A fold can implement the paramorphism by carrying the reconstructed suffix. -/
theorem barbed_wire_state (step : α → List α → β → β) (nil : β) (xs : List α) :
    xs.foldr (fun x (tail, z) ↦ (x :: tail, step x tail z)) ([], nil) =
      (xs, barbedWire step nil xs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.foldr_cons, ih, barbedWire]

end GalacticBananas
