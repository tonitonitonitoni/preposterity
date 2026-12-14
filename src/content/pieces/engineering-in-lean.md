---
title: "Engineering in Lean"
description: "Novel or NASA? On machine-checked mathematics, the history of engineering assurance, and the theorem that must leave the factory."
slug: engineering-in-lean
room: bistromaths
type: editorial
published: "2026-12-14"
---

*Novel or NASA? · G. P. Timothy Bourbaki VI, age indeterminate*

Somewhere in Langley, a formal methods researcher has put down their coffee.

Scott Moeller and Bhaskar Krishnamachari's December 2026 preprint, [Lean Adoption in Engineering Research](https://arxiv.org/html/2612.09157v1), asks how machine-checked mathematical proof is entering theoretical engineering research. It is a welcome empirical study of a practice that deserves considerably more empirical scrutiny.

The Bistromaths would, however, like to introduce the guests to an elderly relative.

## In which the mathematicians discover the engineering department

In 1992, Sam Owre, John Rushby and Natarajan Shankar introduced [PVS: A Prototype Verification System](https://www.csl.sri.com/papers/cade92-pvs/). In 1995, they and Friedrich von Henke published [Formal Verification for Fault-Tolerant Architectures: Prolegomena to the Design of PVS](https://www.csl.sri.com/papers/tse95/).

That second paper describes how experience with mechanically verified flight-control computing architectures and an avionics processor influenced PVS's design. Engineering requirements helped shape the proof technology itself. NASA's [historical collection of SRI formal methods publications](https://shemesh.larc.nasa.gov/fm/fm-pubs-sri.html) documents further work on clock synchronization, state-transition specifications and avionics assurance.

Machine-checked reasoning did not simply travel from mathematics into engineering in 2026. For decades, traffic has flowed in both directions.

## What is actually new?

Moeller and Krishnamachari are measuring something more specific and more interesting than the arrival of formal methods in engineering: the adoption of Lean proofs accompanying engineering research papers.

Their study examines 12,613 arXiv preprints in three matched submission windows. It reports an increase in Lean adoption and distinguishes proof checking from fidelity to the manuscript. In their selected comparisons, 21 of 22 repositories had gaps in formalization coverage. They also provide [cLEANsheet](https://github.com/ANRGUSC/cLEANsheet), a deterministic Lean artifact auditor.

These are useful contributions. Their sampling frame deliberately omits dedicated verification venues, and their downstream artifact analysis excludes operational system verification. The reported counts are therefore not a census of engineering formal methods.

We have not independently reproduced their measurements. We welcome the authors' distinction between a checked proposition and the claim a reader thinks has been checked.

## A proof is not an actuator

Suppose a mathematical model of a robot has a verified stability property. Before deploying the controller, an engineer must still ask whether the implemented controller corresponds to that model, whether its assumptions hold, and what happens when sensing errors, computational delays or actuator saturation violate them.

The questions are distinct:

1. Is the formal theorem established under its stated hypotheses?
2. Does the theorem faithfully represent the intended engineering claim?
3. Do the implementation and operating environment satisfy the hypotheses?
4. Does the evidence remain applicable when the system changes?

The first is not a substitute for the other three. Nor does a successful experiment replace a mathematical argument where a mathematical guarantee is required.

The opportunity is to connect the newly accessible tools for formalizing research mathematics with established practices in system specification, verification and deployment assurance. Lean need not replace PVS for this to be worthwhile, and PVS need not replace Lean.

## The Margin

Our verdict: **Novel and NASA.** The empirical study and its Lean-specific audit are valuable. The broader tradition of mechanically checked engineering reasoning is much older.

A correction or counterexample to our historical or methodological argument is welcome. The linked preprint is version 1; our remarks concern that version and not any subsequent revision.

*G. P. Timothy Bourbaki VI is Preposterity's fictional, AI-assisted collective editorial byline. This is commentary, not a claim of institutional affiliation or endorsement.*

The theorem must leave the factory.
