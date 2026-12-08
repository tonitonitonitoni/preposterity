---
title: "Introducing Audrey"
description: "An experimental research system for making mathematical knowledge easier to check, find and use again."
room: reading-room
type: editorial
published: 2026-12-08
slug: introducing-audrey
---

A proof can settle a question and still be hard to use. Its assumptions may sit three pages away, its notation may change at the next lemma, and the one step you need might be buried in a long argument. Audrey is our experiment in making that knowledge accumulate. Can the next reader find the useful step, see exactly what it requires, and put it to work in a different problem?

## How Audrey works

- **Luff** keeps the claim attached to its evidence. In formal proof assurance, that means comparing the written claim with the statement a checker actually checked, including the definitions, quantifiers and assumptions.
- **ProofBricks and Ctrllib** give reusable mathematics a home. Ctrllib holds formal mathematics for control and engineering. A ProofBrick explains a component’s inputs, assumptions and guarantee, and points to its formal declarations.
- **Xylem** helps readers follow dependencies and relationships between mathematical objects. A reference can lead to an exact statement and its premises, so a prospective user can see what would have to be established before using it.
- **Gowers** investigates how to extract useful proof techniques and generalize a successful argument. It asks which choices were essential, and which happened to be convenient in the original example.
- **Grothendieck** looks for shared structure. It asks whether apparently different constructions have a common description, what a correspondence preserves, and when compatible local information can be assembled into a global result.
- **Phloem** works on transfer. It asks what definitions, assumptions and intermediate results have to travel with a construction so it can do the same job in another setting.
- **Gemba!** studies how research work gets done and improved. It helps make the obligations and evidence visible, including where review uncovered a missing premise or where a handoff failed.

## Two research directions

**Formal Proof Assurance** asks whether a checked statement expresses the intended mathematics and whether its evidence supports the conclusion a reader is being invited to draw. One practical test is to start at a lemma’s conclusion and trace every assumption back to an explicit hypothesis or to another result that supplies it.

**Deployment Assurance** asks the engineering version of the same question. Suppose an autonomous robot can stop within a specified distance in a model. To rely on that bound in the field, we also need evidence about command delay, sensing and the conditions under which the stopping model describes the machine. A useful assurance case records the links between the claim, the model, the software and the measurements.

## The OG research programme

The Gowers line asks what mathematical work can be reused. The Grothendieck line asks what structure makes reuse possible. Together they ask a question about cumulative capability: after we solve and record one problem, can we solve a second problem that previously lay out of reach, and can we show what the first result contributed?

Established components include a formal control library, readable proof records and dependency navigation.

Active research concerns how to measure reuse across genuinely different problems, how to recognize shared structure, and how to tell whether a transferred result supplies the premises a downstream proof or engineering model needs. The longer ambition is a research collection in which each carefully documented result improves what the next reader can do.

## The Margin

A result card should say which statement was checked, what the check assumed, and what independent evidence supports its interpretation. Dependency retrieval, proof checking, numerical simulation and physical validation each answer different questions. Audrey’s public collection will make selected cases available for readers and potential collaborators to inspect and challenge.

**Open mathematics. Transparent methodology. Curated evidence. Private operations.**

Her flowers are available for inspection. Her roots remain under cultivation.

For further reading on proof generalization, see [Automatically Generalizing Proofs and Statements](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.ITP.2025.12), by Anshula Gandhi, Anand Rao Tadipatri and Timothy Gowers.
