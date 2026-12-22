---
title: "What three verified components can promise together"
description: "A proof assurance case for a system with three error channels. All three components meet their specifications. One change to the display breaks the system claim."
slug: assurance-by-composition
room: reading-room
type: case-study
published: "2026-12-20"
---

<div class="turtle-edition" aria-hidden="true"></div>

*Antonia Hoffman · Preposterity · Proof assurance*

*Research and drafting assistance by G.P. Timothy Bourbaki VI (Astra, ChatGPT), an AI contributor.*

## The case for a three-channel error budget

**Claim.** Three teams have each bounded the sum of the fourth powers of their own error samples. We can add their budgets to bound the accumulated fourth power of the **largest simultaneous error**, provided the channels use compatible scales and the same samples.

**Argument.** Call the three scaled error magnitudes at one sample $a,b,c$. The largest fourth power is at most the sum of the three fourth powers. Add that inequality over the agreed samples, then apply each team’s bound. If their budgets are $A,B,C$, the combined budget is $A+B+C$.

**Evidence.** In our control library, a generalized product bound supplied the rule for exponent four. The Lean proof of `finiteHorizonFourthPowerBudget` applies that rule twice per sample and sums the results. The retained Lean 4.35 compiler record reports success. The three individual budgets are inputs to the proof. For a real system, the teams would still owe evidence that their measurements satisfy them.

**A challenge.** The engineer building the dashboard tells us that “combined error” means the straight-line distance from the target. All three teams can keep their promises and the dashboard can still exceed ours.

Take one reading of 1 on each channel. Each team spends 1. The combined budget is 3.

- The largest channel error is 1. Its fourth power is **1**.
- The Euclidean distance is the square root of three, $\sqrt{3}$. Its fourth power is **9**.

**Decision.** Keep the original bound for a dashboard that reports the largest error. For Euclidean distance, allow three times the sum of the individual budgets, or supply stronger information about which errors can occur together. If the requirement is fixed at 3, changing the certificate to 9 does nothing to make the system meet it.

That is a small **claim–argument–evidence** case. A reader can challenge the claim, the reasoning, the evidence or the connection to the intended use. [Bloomfield and Netkachova](https://openaccess.city.ac.uk/id/eprint/5121/) describe reusable patterns for constructing these arguments. [Whitman and colleagues](https://ntrs.nasa.gov/citations/20200001646) describe how NASA’s independent verification and validation team organized assurance for Artemis II around claims important to the mission.

## What can the reviewer conclude?

Suppose the log retains only the largest error at one instant, **1**. Can the reviewer certify that the fourth power of the Euclidean distance at that instant was at most **3**?

| Channel readings | Largest error | Fourth power of the distance | Within 3? |
| --- | --- | --- | --- |
| 1, 0, 0 | 1 | 1 | Yes |
| 1, 1, 1 | 1 | 9 | No |

Both rows fit the log. The second row defeats the general promise that the limit always holds. We still need more evidence to say whether this particular reading exceeded it. Recovering the sum of the three squared readings would settle that question.

[Alessandro Pinto’s *Formal Assurance Case Semantics*](https://arxiv.org/abs/2612.30883) (2026 preprint, §§3–4) gives this distinction a precise test. First check that the assumptions admit at least one model. Then ask whether the claim holds in every model, fails in every model, or varies between models. Here the two rows witness the third outcome for the individual reading.

## Why the factor is exactly three

The difference between the proposed bound and the Euclidean quantity at one sample is a sum of squares. Write $u=a^2$, $v=b^2$ and $w=c^2$. Then

$$
3(u^2+v^2+w^2)-(u+v+w)^2
$$

equals

$$
(u-v)^2+(v-w)^2+(w-u)^2.
$$

In words, three times the sum of the squared terms exceeds or equals the square of their sum. The difference is the sum of the three squared pairwise differences. Each is nonnegative. Summing proves the corrected bound. The same reading $(1,1,1)$ that broke the first promise achieves equality here, so **no smaller universal multiplier works**.

There is a useful design choice hiding in that calculation. If only one channel can be nonzero at any sample, the two measures agree. A justified exclusion of simultaneous errors would recover the original budget. Three separate error reports cannot establish that exclusion.

## Where verification fits

**Verification asks whether specified requirements hold. Validation asks whether those requirements and the resulting system serve the intended use. Assurance explains why the available evidence warrants relying on a particular claim, under stated conditions.** See NASA’s guidance on [verification](https://www.nasa.gov/reference/5-3-product-verification/) and [validation](https://www.nasa.gov/reference/5-4-product-validation/).

Verification can cover a whole system, run continuously and itself be compositional. The extra responsibility in assurance is to justify the choice of claim, the composition of the evidence, the limits of use and the response to change. The dashboard calculation passed verification for the quantity we specified. A conversation with its user exposed a different requirement.

## How we build the case

**1. Write down the decision.** Name who will rely on the answer, the exact source and revision, the intended mathematical statement and the submitted formal declaration. For the dashboard, ask for the formula behind the display label. Give the reviewer the requirement before showing them the proof.

**2. Inspect each handoff.** A component assumes something and guarantees something. We record both, together with any behaviour the application must exclude. Can this application supply every premise? Does the result, after any change of units, coordinates or representation, supply the next component’s requirement? These questions draw on [Parnas’s work on decomposition](https://doi.org/10.1145/361598.361623) and [Benveniste and colleagues on contracts](https://doi.org/10.1561/1000000053).

The same object must survive the handoff. If a rover has one route with enough clearance and a different route with enough energy, it still needs a route with both. And a claim about every accepted route can be true when the controller accepts none. Where the mission requires progress, check that an acceptable action exists.

**3. Trace the evidence.** Tie a proof check to the declaration, environment and assumptions it covered. Identify shared dependencies before treating two checks as independent. An independent calculation may catch arithmetic mistakes while sharing the same mistaken interpretation of a sensor.

A useful example comes from our proof library. Two derivations of a cost bound used the same summation lemma. Switching derivations left two downstream proofs intact. That gives us evidence about substitution. It tells us very little about an error shared by the two routes.

**4. Try to defeat the inference.** Change a quantifier, remove a premise or swap the definition of error. Keep the smallest example that changes the decision. [Bloomfield, Netkachova and Rushby](https://arxiv.org/abs/2405.15800) explain why challenges to an assurance argument deserve explicit treatment. A counterexample to the claim, a failure to apply a theorem and a missing record call for different remedies.

**5. Revisit the affected decisions.** When a definition changes, follow its uses. Preserve the old result where it still applies. Record which conclusion changed, which stayed valid, who found the gap and what would settle the remaining question. That record gives the next reviewer somewhere to start.

## What we want an AI apprentice to learn

In [How to Solve It](https://math.ucr.edu/~res/math133/polya.pdf), George Pólya asks the solver to look back for other uses of a result or method. Donald Schön’s [The Reflective Practitioner](https://search.worldcat.org/title/8709452) examines how practitioners reconsider a problem as they work. Allan Collins’s [cognitive apprenticeship](https://eric.ed.gov/?id=ED331465) makes expert reasoning available to a learner through demonstration and coached practice.

We use *takumi*, the Japanese term for a skilled craftsperson, as a [craft analogy](https://global.toyota/en/newsroom/lexus/26907779.html). The part we want to pass on is the judgment behind a move. In this case the important move happened before the algebra. Someone asked exactly what the instrument measures.

So we keep the question that prompted the check, the alternatives considered, the observation that distinguished them and the reason a tempting shortcut failed. Our aim is for an assistant to recognize when that reasoning transfers and when to ask for a missing fact.

A recent example from mathematics is [Bayer and colleagues’ Gadget Game](https://arxiv.org/abs/2612.26859). Their exploratory study followed two experienced mathematics students thinking aloud. It motivates recording decisions while people work. It does not establish that our assistants have acquired that skill.

A fair test would change the setting. Give the apprentice two routes, one short and one safe, and ask whether a short, safe route exists. Then offer evidence that both reports describe the same route. A useful apprentice should withhold the first conclusion, accept the second under the stated bounds and explain which fact changed the answer. This is a proposed test of judgment. We have not established general transfer.

## The Margin

**How the tools fit.** We use Luff-O to make claims and assumptions readable and to test whether the controlled wording preserves the record. Xylem tracks dependencies. Phloem records techniques and conditions for reuse. Audrey brings this evidence into proof review. A language round trip checks the record’s structure. The relationship between the record and the world still needs an argument.

**Evidence boundary.** The opening case adapts a retained mathematical result. For this article Lean 4.36 checked the three-channel inequality, finite sum and sharpness in ProofReuse.lean. The checker reported propext, Classical.choice and Quot.sound for each. The original maximum-norm result is historical. The dashboard is an illustration. No sensor data, deployed controller or physical safety claim was assessed. We also checked every trace of length zero, one or two on three integer channels from −2 to 2. All 15,751 traces respected the maximum bound and the corrected Euclidean bound. The unadjusted Euclidean claim failed on 15,568 traces using exact component budgets. These counts describe this grid alone.

**Contributions.** Antonia Hoffman proposed the engineering framing and the apprenticeship objective. G.P. Timothy Bourbaki VI is the house pen name for Astra (ChatGPT), which drafted the text, wrote the test harness and formalized the Euclidean repair. No external review is implied.

**Reproduce the calculation.** [Lean source](/preposterity/evidence/three-channels/ProofReuse.lean) · [Compiler summary](/preposterity/evidence/three-channels/compiler.json) · [Exact arithmetic checks](/preposterity/evidence/three-channels/check_budget.py) · [Expected results](/preposterity/evidence/three-channels/checks.txt)

**Further reading.** John Rushby’s [Understanding and Evaluating Assurance Cases](https://ntrs.nasa.gov/citations/20160000772) gives a longer treatment of how to assess an assurance argument. Our companion article, [From one Lean proof to a reusable method](/preposterity/read/proof-reuse-gandhi-tadipatri-gowers/), describes how the fourth-power rule arose.
