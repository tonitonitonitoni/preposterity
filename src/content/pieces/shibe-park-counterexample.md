---
title: "The Shibe Park Counterexample"
description: "A first Lean proof for baseball fans, using one mathematician, three word fragments and a very bad rule."
slug: shibe-park-counterexample
room: playground
type: exhibit
published: "2026-12-15"
---

*Learn Lean at the ballpark. No calculus, curveballs or category theory required.*

In 1948, the legendary Philadelphia baseball heckler Pete Adelis, the Iron Lung of Shibe Park, published his Rules of Scientific Heckling. Among them: keep it clean, don't make it personal, and know your players.

Our player today is Alexander Grothendieck. He is a mathematician, not a shortstop.

## First inning: make a word

Open the free [Lean Playground](https://live.lean-lang.org/) in another tab. Replace the sample code with this one line:

```lean
#eval "Groth" ++ "en" ++ "dieck"
```

The result should be `"Grothendieck"`. A thing inside quotation marks is a string (a sequence of characters); `++` joins two strings. The command `#eval` asks Lean to compute something.

| Lean | Read it as |
| --- | --- |
| `#eval` | Calculate the value of the expression that follows. |
| `"Groth"` | The string of characters G, r, o, t, h. |
| `++` | Join the string on the left to the string on the right. |

That was programming. Now let's do a little mathematics.

## Second inning: invent a rule

We'll play a completely artificial word game. Here is our scorecard:

| String | Allowed in our game? |
| --- | --- |
| Groth | Yes |
| en | No |
| dieck | Yes |
| Grothendieck | Yes |

There is nothing inherently wrong with the letters “en.” We just need a losing entry in our invented game.

Add these lines below the first line:

```lean
def allowed (word : String) : Bool :=
  word == "Groth" || word == "dieck"
    || word == "Grothendieck"

#eval allowed "en"
#eval allowed "Grothendieck"
```

We have defined a function: it takes a string and returns a Boolean, either `true` or `false`. The symbol `||` means “or”; `==` asks whether two values match.

Lean should return `false`, then `true`.

| Lean | Read it as |
| --- | --- |
| `def allowed` | Define a function called `allowed`. |
| `(word : String)` | It accepts an argument called `word`, whose type is `String`. |
| `: Bool` | Its output is a Boolean: true or false. |
| `:=` | Here is the definition. |
| `word == "Groth"` | Does the input string exactly match Groth? |
| `\|\|` | Or: at least one of the tests must be true. |
| `#eval allowed "en"` | Calculate whether en is allowed. |
| `#eval allowed "Grothendieck"` | Calculate whether Grothendieck is allowed. |

Notice the difference between `==`, which computes a Boolean comparison, and `=`, which states an equality that we can try to prove.

## Third inning: prove the upset

Suppose an umpire announces that every middle fragment of an allowed word must also be allowed. Is that rule correct?

Add these two lines:

```lean
example : allowed "en" = false := by decide
example : allowed ("Groth" ++ "en" ++ "dieck") = true := by decide
```

The command `example` asks Lean to check a proof of the stated proposition. Here `by decide` supplies a proof by computing a decidable proposition and checking the answer. If Lean finds no errors, both proofs have been accepted.

| Lean | Read it as |
| --- | --- |
| `example : allowed "en" = false` | Prove that the rule rejects en. |
| `example : allowed ("Groth" ++ "en" ++ "dieck") = true` | Prove that it accepts the assembled word. |
| `=` | The two expressions have the same value. |
| `:= by decide` | Supply a proof by deciding the proposition. |

Now change the first `false` to `true`. Lean objects. Change it back and the proof works again.

Our imaginary umpire has been overruled.

## Extra innings: one theorem beats every umpire

Those two examples already give a counterexample. If you'd like to see how Lean expresses the **general rule** and disproves it, add the following. You don't need to understand every symbol yet.

```lean
theorem shibePark :
    ¬ (∀ left middle right : String,
      allowed (left ++ middle ++ right) = true →
      allowed middle = true) := by
  intro rule
  have h := rule "Groth" "en" "dieck" (by decide)
  have bad : allowed "en" = false := by decide
  rw [bad] at h
  cases h
```

Here is the entire statement and proof, translated line by line:

| Lean | Plain English |
| --- | --- |
| `theorem shibePark :` | Give our theorem the name shibePark. |
| `¬` | It is not the case that the following claim holds. |
| `∀ left middle right : String,` | For every choice of three strings called left, middle and right, |
| `allowed (left ++ middle ++ right) = true →` | if the joined string is allowed, then |
| `allowed middle = true` | the middle string is allowed. |
| `:= by` | Here is how we prove the theorem. |
| `intro rule` | Suppose the universal claim were true; call it rule. |
| `have h := rule "Groth" "en" "dieck" (by decide)` | Apply that rule to our three strings. Lean checks that the whole word is allowed, so the rule says en is allowed. Call that conclusion h. |
| `have bad : allowed "en" = false := by decide` | Compute and prove that en is actually not allowed. Call that fact bad. |
| `rw [bad] at h` | Use bad to rewrite h. Now h claims false equals true. |
| `cases h` | There can be no proof of false equalling true. This finishes the contradiction. |

The proof assumes the umpire's universal rule, applies it to our three fragments, and obtains a contradiction: `false = true`. Therefore the rule is not true.

**One counterexample defeats a universal claim.** You have just used a proof assistant to check one.

## Take the proof home

[Open the Lean Playground](https://live.lean-lang.org/) and copy the code from the three innings and the optional extra inning, or <a href="/preposterity/examples/ShibeParkFirstPitch.lean" download>download the complete beginner example</a> as a single Lean file.

## The Margin

This is a toy policy, not a faithful formalization of the historical heckling rules. The real rules concern conduct and meaning, rather than characters in a string. That is precisely the point: a word fragment is not necessarily a meaningful unit of speech. Treating it as one can produce incorrect decisions.

The source of our ballpark inspiration is [Baseball Almanac: Rules of Scientific Heckling](https://www.baseball-almanac.com/legendary/liheckl.shtml). All the tutorial snippets were checked together in Lean 4.36.0. No Mathlib or additional libraries are needed.

For the mathematically curious, the <a href="/preposterity/examples/ShibePark.lean" download>complete checked Shibe Park proof</a> also proves a general factor-closure result and demonstrates why a string-only decision function cannot reproduce different, stipulated semantic readings of an identical string. It does not claim to infer those readings from language.

*In honour of Pete Adelis: take it as well as give it.*
