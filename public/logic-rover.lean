-- Lean 4.36.0. No extra libraries required.
namespace RoverLogic

-- P is the condition. Q is the consequence.
theorem forward (P Q : Prop) (rule : P → Q) (p : P) : Q :=
  rule p

theorem backwards (P Q : Prop) (rule : P → Q) (nq : ¬ Q) : ¬ P :=
  fun p => nq (rule p)

-- One counterexample defeats the proposed rule for all propositions.
theorem cannotReverse : ¬ (∀ P Q : Prop, (P → Q) → Q → P) :=
  fun reverse => reverse False True (fun _ => trivial) trivial

-- A toy rover. Each input is true or false.
def stuck (dead brakeOn : Bool) : Bool := dead || brakeOn

-- Same observation, two different causes.
example : stuck true false = true := rfl
example : stuck false true = true := rfl

-- Check every pair of switch settings.
theorem deMorgan (a b : Bool) : (!(a && b)) = ((!a) || (!b)) := by
  cases a <;> cases b <;> rfl

theorem otherDeMorgan (a b : Bool) : (!(a || b)) = ((!a) && (!b)) := by
  cases a <;> cases b <;> rfl

#print axioms cannotReverse
#print axioms deMorgan
end RoverLogic
