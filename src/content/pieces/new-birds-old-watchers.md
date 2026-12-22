---
title: "New Birds, Old Watchers"
description: "A field guide to NASA and fellow toolmakers, from flight requirements and component contracts to numerical error and onboard monitoring."
slug: new-birds-old-watchers
room: reading-room
type: editorial
published: "2026-12-14"
---

<div class="turtle-edition" aria-hidden="true"></div>

A flight controller issues a command on time. Did the aircraft respond in time? The software log can settle the first question. The second also calls for a model of the actuator, a clock and an observation of the aircraft in motion.

NASA’s [1995 guidebook on formal methods](https://ntrs.nasa.gov/search.jsp?R=19980228002) is a useful starting point for deciding where mathematical analysis belongs in an engineering project. This guide groups work from NASA, its collaborators and independent research groups by the evidence an engineer needs.

[Search the pocket guide, NASA did it?](/preposterity/read/nasa-did-it/) · [Read the research on interpreting requirements](/preposterity/read/natural-language-formal-specifications/)

<span id="which-language-should-we-use"></span>

## Find a method by the question

- [Which behaviour did the author intend?](#requirements-and-scenarios)
- [Which states and sequences can occur?](#state-time-and-physical-motion)
- [Do the component contracts fit?](#architecture-and-component-contracts)
- [Which assumptions support the proof?](#proofs-and-their-dependencies)
- [What changes in executable code?](#implementation-and-numerical-error)
- [Can we detect trouble in flight?](#missions-faults-and-monitoring)
- [How does the evidence support a decision?](#assurance-cases-and-standards)

<span id="a-theorem-prover-is-not-a-legal-ontology"></span>

For statutes, benefits and institutional authority, see [Formal specification in law and policy](/preposterity/read/law-and-policy/).

<span id="what-do-we-want-the-system-to-do"></span>

## Requirements and scenarios

### Wording and scope

- [**EARS**](https://ieeexplore.ieee.org/document/5328509) gives the author sentence patterns for triggers and responses. [**Attempto Controlled English**](https://arxiv.org/abs/cmp-lg/9603004) supplies a restricted grammar with a logical interpretation. Choose a template to regularize a document or a controlled language when the text must support queries.
- [**PROMISE**](https://doi.org/10.1145/3377812.3382143) describes coordinated tasks for multiple robots. The [**space mission patterns**](https://github.com/mariefarrell/spacepatterns) provide examples of how mission requirements become formal statements. Check which ordering constraints come from the mission.
- [**CatSY**](https://indico.esa.int/event/146/contributions/833/attachments/923/1108/07_-_Catalogue_for_System_and_Software_Properties_-_CatSY.pdf), from an ESA study, helps authors select a property pattern and investigate how the resulting properties relate to one another.

### Behaviour over time

- [**FRET and FRETish**](https://github.com/NASA-SW-VnV/fret) · NASA Ames. Write a structured requirement, inspect its temporal interpretation and simulate a boundary case. For a deadline, try an event at the last allowed instant and one step later. To investigate the translation itself, see [Conrad and colleagues’ PVS proof](https://arxiv.org/abs/2201.03641).
- [**SpeAR**](https://loonwerks.com/tools/spear.html) — Loonwerks. Formalize requirements and investigate consistency, realizability and permitted behaviour. It helps detect a collection of individually sensible requirements that cannot be satisfied together.

### Competing interpretations

[**nl2spec**](https://arxiv.org/abs/2303.04864) is useful when a reviewer wants to correct the part of a formula attached to one phrase. [**LTLTalk**](https://doi.org/10.1145/3428269) and [**ARTEMIS**](https://cs.stanford.edu/~trippel/pubs/mendoza_ICSE26.pdf) use examples to help distinguish readings. For navigation, [**Lang2LTL**](https://arxiv.org/abs/2302.11649) also has to connect words to landmarks. Keep the map and the proposed interpretation together.

<span id="the-old-watchers-specification-before-language-models"></span>

## State, time and physical motion

### State and concurrency

- **VDM, Z and B** describe state and permitted operations. [**Event-B**](https://wiki.event-b.org/index.php/Main_Page) lets a designer refine an abstract machine and prove that the new events preserve its invariants. [**Alloy**](https://alloytools.org/about) can expose an unexpected configuration within a chosen search scope.
- **Petri nets** expose competition for resources. [**TLA+**](https://lamport.azurewebsites.net/tla/book.html) lets an engineer describe possible interleavings of actions and state the conditions under which progress follows. See also [Pnueli’s 1977 paper on temporal logic](https://doi.org/10.1109/SFCS.1977.32).

### Clocks, dynamics and risk

- [**Lustre**](https://ieeexplore.ieee.org/document/97300) describes synchronous streams. Use [**UPPAAL**](https://uppaal.org/) and timed automata when elapsed time between events determines whether the design meets a deadline.
- [**KeYmaera X**](https://keymaerax.org/) and [**Plaidypvs**](https://shemesh.larc.nasa.gov/fm/pvs/) support differential dynamic logic. A hybrid model can describe both the instant the flight controller changes its command and the motion that follows between updates. Plaidypvs embeds the logic in PVS.
- [**PRISM**](https://www.prismmodelchecker.org/) checks quantitative properties of probabilistic models. Record where the transition probabilities came from before relying on a calculated risk.

<span id="does-the-design-satisfy-the-specification"></span>

## Architecture and component contracts

[Hoare’s work on program correctness](https://doi.org/10.1145/363235.363259) gives a starting point for reasoning from preconditions to postconditions. At a component boundary, ask which other component or environmental assumption supplies each required input condition.

- [**AADL**](https://www.sei.cmu.edu/library/the-architecture-analysis-design-language-aadl-an-introduction/) describes a system architecture. [**AGREE**](https://loonwerks.com/tools/agree.html) checks assume–guarantee reasoning across its components.
- [**CoCoSpec**](https://doi.org/10.1007/978-3-319-41591-8_24) expresses mode-dependent contracts for synchronous systems. The [**ROS Contract Language**](https://arxiv.org/html/2208.05507v4) connects a node’s contract to its implementation in the Robot Operating System. Check what a receiving node knows when a message arrives.
- [**OCRA**](https://ocra.fbk.eu/) — FBK. Verify contract refinement in component architectures, including specifications expressed in discrete or hybrid temporal logics.

### Calculating a missing contract

[**Pacti**](https://doi.org/10.1145/3704736) implements four operations on assume–guarantee contracts. Its [initial implementation](https://arxiv.org/abs/2303.17751) uses systems of linear inequalities.

- **Composition** gives a contract for components operating together.
- **Refinement** tests whether one contract can replace another. The replacement must admit every environment the original allowed. Every implementation of the replacement must satisfy the original contract.
- **Strong merging** combines specifications that apply simultaneously to the same component.
- **Quotient** works backwards from a system contract and a partial design to specify the missing component.

The [rover braking example](/preposterity/read/natural-language-formal-specifications/#pacti-and-the-missing-component) shows why the start of a timing interval matters.

### Integrated spacecraft development

- [**COMPASS**](https://essr.esa.int/project/compass) — originating in ESA studies, developed by RWTH Aachen and FBK. Integrate architectural modelling with correctness, safety, dependability and performance analyses.
- [**TASTE**](https://www.essr.esa.int/project/taste) — an ESA-initiated embedded real-time development environment. Integrate heterogeneous software components and support code generation, scheduling analysis and early testing.
- [**COMPASTA**](https://fm.fbk.eu/projects/compasta/) — an ESA-funded FBK project connecting COMPASS analysis capabilities to TASTE's development environment.

<span id="a-small-detour-into-the-library"></span>

## Proofs and their dependencies

### Model checking

- [**JKind**](https://loonwerks.com/tools/jkind.html) — Loonwerks. Verify safety properties of synchronous transition systems written in Lustre. Inspect a counterexample when a property fails.
- [**nuXmv**](https://fm.fbk.eu/tools/nuxmv/) — FBK. Symbolically check finite- and infinite-state synchronous system models.

[Ghassabani, Whalen and Gacek](https://loonwerks.com/publications/ghassabani2017fmcad.html) study minimal inductive validity cores. Each core is a sufficient subset of model elements for the proof. When a component changes, check whether a complete core survives. Two alternative proofs may rely on different premises.

### Theorem proving and retrieval

- [**PVS**](https://pvs.csl.sri.com/) — SRI International, with extensive NASA research and library contributions. A higher-order specification language and theorem prover with expressive types, useful for mathematical reasoning about engineering systems.

The [NASA PVS Library](https://github.com/nasa/pvslib) contains mathematical theories, engineering developments and proof strategies. Its associated [Hypatheon](https://shemesh.larc.nasa.gov/fm/pvs/Hypatheon/) project indexes PVS theories and declarations for theorem retrieval and use during proofs.

[**Lean**](https://lean-lang.org/learn/) supports reusable mathematical developments. [**LeanLTL**](https://arxiv.org/abs/2507.01780) adds a way to state temporal properties over traces. For a small proof that readers can replay in **Agda**, see [the radio example](/preposterity/read/natural-language-formal-specifications/#a-second-outage-as-a-negative-control). For proof maintenance, the [**Mizar utilities relprem and relinfer**](https://mizar.uwb.edu.pl/project/mizman.pdf#page=43) help identify unnecessary references and steps.

<span id="can-we-construct-the-implementation-rather-than-merely-inspect-it"></span>

## Implementation and numerical error

### Refinement and code generation

Kestrel Institute’s [**KIDS**](https://www.kestrel.edu/research/kids/) project explored how to derive algorithms from specifications. The following tools address different steps in that process.

- [**Specware**](https://www.kestrel.edu/research/specware/) — Kestrel Institute. Specify systems abstractly, compose specifications and refine them towards executable programs. Its mathematical foundations draw on category theory and higher-order logic.
- [**APT**](https://www.kestrel.edu/research/apt/) — Kestrel Institute. Transform programs and specifications in ACL2, generating proofs of the relevant relationships between successive representations.
- [**ATC**](https://www.kestrel.edu/research/atc/) — Kestrel Institute. Generate C from a supported fragment of ACL2 and produce a correctness proof with respect to its formal C model.

### Numerical analysis at NASA Langley

- [**PRECiSA and ReFlow**](https://shemesh.larc.nasa.gov/fm/PRECiSA/) — NASA Langley. Analyse round-off error and generate floating-point C implementations from real-valued PVS specifications, accompanied by contracts and mathematical evidence.
- [**Kodiak**](https://shemesh.larc.nasa.gov/fm/Kodiak/) — NASA Langley. Rigorous numerical analysis using interval methods and branch-and-bound, including constrained optimization and analysis of dynamical systems.
- [**MINERVA**](https://shemesh.larc.nasa.gov/fm/MINERVA/) — NASA Langley. A development methodology that compares numerical evaluations of formally verified algorithms with their software implementations. Agreement on tested inputs is evidence, not a proof of equivalence on every input.

<span id="what-happens-when-the-system-actually-runs"></span>

## Missions, faults and monitoring

### Mission execution and autonomy

- [**PLEXIL-V**](https://shemesh.larc.nasa.gov/fm/PLEXIL-V/) — NASA Langley. A formal verification environment for a plan-execution language developed for autonomous spacecraft operations.
- [**ICAROUS**](https://shemesh.larc.nasa.gov/fm/ICAROUS/) — NASA Langley. An architecture for integrating autonomous aircraft mission software with assured core functionality.

### Fault analysis and tests

- [**xSAP**](https://xsap.fbk.eu/) — FBK. Analyse fault propagation, fault trees and other safety properties of synchronous system models.
- [**FuzzM**](https://loonwerks.com/tools/fuzzm.html) — Loonwerks. Use model-checking constraints to guide test generation towards potentially difficult-to-reach behaviours.

### Onboard monitors

NASA’s [**Ogma**](https://github.com/nasa/ogma) generates monitoring applications using [**Copilot**](https://copilot-language.github.io/), a stream language for real-time systems. The [FRET export documentation](https://github.com/NASA-SW-VnV/fret/blob/master/fret-electron/docs/_media/ExportingForAnalysis/copilot.md) describes how to connect requirements to a monitor. [**R2U2**](https://loonwerks.com/tools/r2u2.html) supports monitoring under tight resource limits. [Aurandt and colleagues](https://loonwerks.com/publications/aurandt2026nfm.html) describe an integration with FRET.

Return to the flight controller. A monitor subscribed to the outgoing command stream can record when a command was issued. Measuring the aircraft’s response also requires a suitable sensor and a way to relate its timestamps to the command clock.

<span id="how-do-we-connect-the-pieces"></span>

## Assurance cases and standards

### Arguments and evidence

- [**Resolute**](https://loonwerks.com/tools/resolute.html) — Loonwerks. Generate architectural assurance arguments from design models and logical rules.
- [**AdvoCATE**](https://www.nasa.gov/wp-content/uploads/2022/07/tool_support_for_assurance_case_development.pdf) — NASA Ames research on constructing, querying and maintaining structured assurance arguments.
- [**CLARISSA and s(CASP)**](https://doi.org/10.1017/S1471068424000425) · Murugesan and colleagues describe how to query a structured assurance case for missing support. Record the rule that makes each item of evidence necessary.
- [**Formal Assurance Case Semantics**](https://arxiv.org/abs/2612.30883) · Alessandro Pinto (2026 preprint). Can the evidence rule out a claim, or does it leave the question open? Sections 3–4 show how a binary support check loses this distinction. Try the [three-channel dashboard](/preposterity/read/assurance-by-composition/#what-can-the-reviewer-conclude) with two readings that share the same maximum.

<span id="standards-are-not-software"></span>

### European space standards

The European Cooperation for Space Standardization (ECSS) publishes separate standards for software engineering and software product assurance.

- [**ECSS-E-ST-40C Rev.1 — Software**](https://ecss.nl/standard/ecss-e-st-40c-rev-1-software-30-april-2025/?template=discovery) (2025).
- [**ECSS-Q-ST-80C Rev.2 — Software product assurance**](https://ecss.nl/standard/ecss-q-st-80c-rev-2-software-product-assurance-30-april-2025/) (2025).

An engineer can link a proof, test or analysis to the particular obligation it supports. The rest of the applicable obligations still need their own evidence.

## Choosing the right tools

1. What does it accept as input, and what does that input mean?
2. What property does it establish, and under which assumptions?
3. What artifact or counterexample does it produce?
4. Which parts of the computation, implementation and environment remain trusted?
5. Can the evidence be independently checked and reused?

*New birds may learn to fly in unfamiliar ways. The old watchers still have much to teach them.*

## The Margin

### The original workbenches

- [NASA Langley Formal Methods Research Programme](https://shemesh.larc.nasa.gov/fm/fm-main-research.html)
- [Loonwerks tools](https://loonwerks.com/tools/)
- [Kestrel Institute research](https://www.kestrel.edu/research/)
- [ESA Software Repository](https://essr.esa.int/)
- [FBK Formal Methods for Systems and Software Design](https://fm.fbk.eu/)

*This field guide identifies research and software to investigate. A listing implies no agency endorsement. Check the project documentation for access, maintenance and compatibility before choosing a tool.*
