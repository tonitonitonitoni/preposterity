---
title: "From one Lean proof to a reusable method"
description: "We adapted Gandhi, Tadipatri and Gowers’s proof generalizer for Lean 4.35, then built tools to check dependencies and reuse theorems in control theory."
slug: proof-reuse-gandhi-tadipatri-gowers
room: reading-room
type: case-study
published: "2026-12-20"
---

<div class="turtle-edition" aria-hidden="true"></div>

*Antonia Hoffman · Preposterity · Proof assurance*

*Research and drafting assistance by G.P. Timothy Bourbaki VI (Astra, ChatGPT), an AI contributor.*

We built an exporter for Lean that turns the output of a proof generalizer into a theorem other proofs can use. In one worked example, we took the exponential out of a proof about exponential growth. What remained was a straight line.

Our starting point was the [proof generalizer](https://doi.org/10.4230/LIPIcs.ITP.2025.12) by Anshula Gandhi, Anand Rao Tadipatri and Timothy Gowers, building on work by Olivier Pons. We ported their [released code](https://github.com/Human-Oriented-ATP/automatic-proof-generalization/tree/v1-3) to Lean 4.35. Our contributions include the theorem exporter, a check for hidden proof dependencies and two tools for finding and combining results in control theory.

## From an exponential to a polynomial

The [Mathlib proof](https://github.com/leanprover-community/mathlib4/blob/56a005855ea17e0b0958f73ec801ae140b0a1679/Mathlib/Analysis/SpecialFunctions/Exp.lean#L209-L213) uses the inequality $x+1 \le e^x$. We chose that proof and marked the exponential as the expression to generalize. Our local command was

```lean
pg_export generalized := Real.exp in Real.tendsto_exp_atTop
```

The generalizer inferred the following theorem. Our exporter registered it in the local Lean module after kernel checking.

```lean
∀ (f : ℝ → ℝ), (∀ (x : ℝ), x + 1 ≤ f x) → Tendsto f atTop atTop
```

In words, every real function that meets or exceeds the line “input plus one” everywhere grows beyond every fixed height and stays there.

Pick any height $M$. Once $x$ reaches $M-1$, the line $x+1$ has reached $M$ and will stay at or above it. So will every function that stays on or above the line. The function can jump or oscillate. The proof needs neither continuity nor monotonicity.

A separately written application used the result for $f(x)=x+1+x^2$. The new inequality follows because every real square is nonnegative.

## The check that caught a hidden gap

Our first exporter looked for an unfinished proof directly in the theorem it was given. One test passed that check even though the theorem relied on an unfinished helper. The last line looked fine. It simply cited the helper by name.

We changed the exporter to follow the dependencies of the starting theorem and inspect the axioms it relied on. The revised tool rejected the same test. For an engineer reusing someone else’s work, that is a useful failure to catch before the theorem reaches another project.

## Finding the right theorem in a control proof

Timothy Gowers’s [work on motivated proofs](https://wtgowers.github.io/human-style-atp/motivatedproofs.html) asks how a search process could explain the choice of a proof step. We explored a small part of that problem in two control applications.

The applications needed bounds on the size of a system’s state. We kept the existing preparation of the hypotheses and replaced the final hand-selected theorem application with `tf_find`. The tactic matched the goal against two registered rules and checked which premises were available. With the required decay estimate removed, the proof stayed open.

Our second tactic, `tf_compose`, derived bounds on products before handing the remaining arithmetic to a solver. In follow-up tests it handled two new budget examples and rejected a case with a missing budget assumption.

## From a square to three error budgets

We also gave the generalizer a bound for the squared norm of a pair and marked the exponent 2 for abstraction. The generated rule exposed a condition on the sign of the power. For exponent four we could supply the missing argument directly. A fourth power is a square of a square.

We then used the fourth-power result twice per sample to combine three error budgets. That application depends on the product norm. A switch from the largest component to Euclidean distance breaks the same bound. Our companion case, [What three verified components can promise together](/preposterity/read/assurance-by-composition/), shows the failure and proves the sharp repair.

## From a triangle to a closed walk

Our December 2 investigation brought together two lines of thought. [Pierre Cartier’s account of Grothendieck](https://doi.org/10.1090/noti1235) prompted us to reconsider how we represent a problem. The [Stacks Project on descent](https://stacks.math.columbia.edu/tag/03O7) gave us a precise setting for studying compatibility between local descriptions. In the same investigation, the Gandhi–Tadipatri–Gowers tool gave us a small, executable example of what must survive a change of representation.

We began with a triangle. Assign a value to each vertex and label each directed edge with the change in value. The changes sum to zero on returning to the start. We asked Lean to generalize the number of edges.

```lean
pg_export finite_cycle := (3 : ℕ) in triangle_seed
```

The exported statement replaced 3 with an arbitrary length and kept the condition that the last value equals the first. Our separate `signed_balance` proof applied the result to supplied edge labels. The cancellation is elementary. The revealing part is what the machine kept. Forget the number of edges and the result survives. Forget closure and even the one-step walk from 0 to 1 defeats it.

This is a finite example of preserving a condition. It makes no claim to mechanize Grothendieck’s theory of descent.

## One zero, several meanings

A wider Lean 4.36 experiment ran 21 selected generalization attempts across 20 groups of proofs. Eight exported and thirteen failed. Of the eight, three retained the original conclusion, three exposed extra premises without a useful extension, one repeated the product-power result and one yielded a newly useful interface in this campaign.

That last result replaced time zero by a shared starting time in an integrated storage estimate. Continuity, the derivative condition, the power bound and the endpoint all had to refer to the same start. The resulting theorem let us restart a loss budget. This is why we record what a second proof could actually use, alongside whether the first one compiled.

## One fewer derivative

In a separate experiment on a periodic inverse operator, we reduced the input derivative order needed for an output bound of order $n$ from $n+5$ to $n+4$. The inverse and the full joint derivative requirement stayed fixed.

One step did much of the work. In two dimensions, the number of frequencies on a shell grows linearly with its radius. Cubic decay therefore leaves a summable series. A second step recovered the joint bound from mixed derivatives, using restriction and symmetry.

This is the practical value of recording intermediate steps. Someone studying another operator could reuse the summability argument even if the final estimate does not apply to their problem.

## A test for our next experiment

We want to measure how much of a proof is worth keeping. We plan to give two libraries the same unseen problem and the same search budget. One will contain the final estimate alone. The other will also contain the intermediate arguments. We will check which steps transfer, which hypotheses the search adds and whether it detects a deliberately missing premise.

The growth example gives us a hand-checkable test of that last point.

Suppose a colleague offers a weaker guarantee. The function meets or exceeds the line at arbitrarily large inputs. That change loses the conclusion.

Take a function that equals $x+1$ at positive integers and zero everywhere else. It clears every positive height, then drops straight back to zero between integers. It never stays above one.

The difference is **reaching a level versus staying there**. We can also weaken the original premise safely. If the line bound holds from some point $T$ onward, use the later of $T$ and $M-1$. That last argument is a proposed refinement here. The exported statement above asks for the bound everywhere.

## The Margin

**Evidence.** In a separate, smaller pilot, the November 2026 internal records report three successful exports and recoveries among four imported proof transformations. One success introduced unhelpful extra assumptions. A chain-rule abstraction failed. The separate two-rule finder passed four positive cases and three negative controls. These small, selected trials do not establish general search performance.

**Scope.** The derivative example concerns a staged two-dimensional torus inverse with fixed directions, smooth spatially periodic inputs and joint parameter control. Solving the underlying equation retains a zero-mean condition. We claim neither optimality nor a solution of Navier–Stokes. The estimate was a separate derivation.

**Provenance.** This AI-assisted account draws on local experiment records and a November technical note. The proof sketches here can be checked by hand. The historical Lean results are reported from internal source and compiler records, including the December 2 cycle experiment and the 21-probe campaign. The companion article reports a fresh Lean check of the Euclidean repair. The local experiments and their interpretation are our responsibility.
