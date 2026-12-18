---
title: "New Birds, Old Watchers"
description: "A field guide to the languages and tools of formal specification and assurance."
slug: new-birds-old-watchers
room: reading-room
type: editorial
published: "2026-12-14"
---

[**NASA did it?** Search the pocket guide by problem, organisation or tool.](/preposterity/read/nasa-did-it/)

A carpenter does not make a new hammer for every house. Software engineering has a similar tradition: tools for specifying what a system should do, establishing what its design permits, checking what its implementation computes, and observing what it actually does.

These are different jobs. A coherent specification is not necessarily implementable. An implementable specification is not necessarily the one we intended. A correct mathematical algorithm is not necessarily a correct floating-point implementation. A verified program is not necessarily a safe spacecraft.

NASA, Loonwerks, Kestrel Institute, the European Space Agency (ESA), and Fondazione Bruno Kessler (FBK), among others, have spent considerable effort developing tools to address these distinctions. New computational capabilities give us new ways of approaching these problems. The questions themselves, however, have a rather distinguished history. Here is a small, deliberately non-exhaustive collection of particularly useful places to start.

## The old watchers: specification before language models

Formal specification is the description of a system, its permissible behaviour or its required properties in a language with a defined mathematical semantics. It is not synonymous with writing a theorem in a proof assistant, nor does it require an executable program.

Several complementary traditions were established well before the arrival of large language models:

- **Assertions, invariants and contracts.** In [*An Axiomatic Basis for Computer Programming*](https://doi.org/10.1145/363235.363259) (1969), C. A. R. Hoare described a logical basis for reasoning about programs. Preconditions, postconditions and invariants remain fundamental to verification and refinement.
- **Model-based specification and refinement.** VDM and Z developed during the 1970s and 1980s, using mathematical models of state, operations and constraints. The B Method and its successor [Event-B](https://wiki.event-b.org/index.php/Main_Page) provide methods for refining abstract descriptions into progressively more concrete designs while discharging proof obligations.
- **Time and concurrency.** Petri nets, automata and temporal logics address behaviour across multiple events and executions. Amir Pnueli's [*The Temporal Logic of Programs*](https://doi.org/10.1109/SFCS.1977.32) (1977) established an influential approach to temporal reasoning about programs. [TLA+](https://lamport.azurewebsites.net/tla/book.html) brings state transitions and temporal reasoning together for hardware and software systems.
- **Reactive and real-time systems.** Synchronous languages such as [Lustre](https://ieeexplore.ieee.org/document/97300) (described in 1991) model computations responding repeatedly to inputs. Timed automata add explicit clocks, and hybrid-system formalisms additionally represent continuous physical evolution.

NASA's own [*Formal Methods Specification and Verification Guidebook for Software and Computer Systems*](https://ntrs.nasa.gov/search.jsp?R=19980228002), published in 1995, is an excellent historical starting point. These are not competing attempts to invent one universal language. They are different mathematical approaches to different kinds of problems.

## Which language should we use?

Begin with the property we need to express and the evidence we need to establish, rather than with the proof assistant we happen to have installed.

A **formalism** supplies the mathematics; a **specification language** gives us a way to express a model or requirement; a **verification tool** checks properties under the semantics of that model. Some systems serve more than one of these roles.

| If the principal question concerns… | A natural starting point | Why this choice? |
| --- | --- | --- |
| Mathematical theorems and reusable proofs | [Lean](https://lean-lang.org/learn/), PVS | Express abstract mathematics and construct checked proofs, including the mathematics underlying other formalisms. |
| Data, abstract state and stepwise refinement | Z, VDM, B, Event-B | Describe legal states, permissible operations and the relation between abstract and concrete designs. |
| Concurrent processes and distributed protocols | TLA+, Petri nets | Express interleavings, synchronisation, deadlock and progress. |
| Relational structures and bounded design exploration | [Alloy](https://alloytools.org/about) | Express constraints on relations and find small counterexamples or permitted configurations; bounded analysis has limits. |
| Requirements over time | FRETish, temporal logic | State when something must, may or must not occur along an execution, including within specified time bounds. |
| Embedded control logic and component composition | Lustre; [AADL](https://www.sei.cmu.edu/library/the-architecture-analysis-design-language-aadl-an-introduction/) with AGREE | Use synchronous behavioural models for control logic and architectural models with contracts for component interactions. |
| Deadlines and timing | Timed automata, [UPPAAL](https://uppaal.org/) | Reason explicitly about clocks, timing constraints and reachable states. |
| Physical dynamics and discrete control decisions | Differential dynamic logic, [KeYmaera X](https://keymaerax.org/), Plaidypvs | Represent continuous trajectories, switching and control actions in one hybrid-system model. |
| Probabilities, uncertain transitions and quantitative risks | Probabilistic temporal logics and [PRISM](https://www.prismmodelchecker.org/) | Check quantitative properties of stochastic models, subject to the assumptions of those models. |
| Rules in legislation and policy | [Catala](https://arxiv.org/abs/2103.03198) for computational statutes; [FLINT](https://ceur-ws.org/Vol-3526/paper-03.pdf), [eFLINT](https://doi.org/10.1145/3425898.3426958) and [LegalRuleML](https://www.oasis-open.org/standard/legalruleml-core-specification-version-1-0-oasis-standard/) for normative rules and relationships | Represent calculations, exceptions, rights, duties, powers and legal consequences using semantics appropriate to the question. None resolves every question of legal interpretation. |

Consider a rover. A Lean or PVS proof of a Lyapunov theorem may provide an essential piece of its assurance argument. It does not, by itself, specify how mission modes change, how sensor failures affect the controller, or whether an emergency stop meets its deadline. Those questions require models of the relevant dynamics, events, interfaces and timing. Several formalisms may be appropriate within the same system.

Similarly, a general-purpose theorem prover can verify properties of a formalized statutory rule, but that is a different undertaking from expressing its exceptions, effective dates and competing obligations in a notation suitable for legal specialists. A faithful interpretation of the source legislation is an additional obligation, not a consequence of a successful proof.

**Choose the language for the claim, not the claim for the language.** Translations between formalisms can be immensely useful, but their meaning-preservation is itself a question to be established.

## A theorem prover is not a legal ontology

Law is a particularly instructive example of why the language matters. A statute can prescribe a calculation, establish an obligation, confer a power on an official, or provide a procedure through which a decision may be challenged. These are not merely different names for the same proposition.

Long before computers, Wesley Newcomb Hohfeld addressed precisely this problem in [*Some Fundamental Legal Conceptions as Applied in Judicial Reasoning*](https://doi.org/10.2307/785533) (1913). He distinguished four pairs of correlative legal positions:

| One party has a… | The other party has a… |
| --- | --- |
| Claim-right | Duty |
| Privilege (liberty) | No-right |
| Power | Liability |
| Immunity | Disability (absence of power) |

A liberty to act is not, by itself, a claim-right requiring another person to assist or refrain from interference. A legal power is the capacity to alter a legal relationship, not simply permission to perform a physical action. These distinctions matter when we design a formal language for law.

Two established approaches illustrate different parts of the problem:

- [**Catala**](https://doi.org/10.1145/3473582) (Merigoux, Chataing and Protzenko, 2021) is a language for the computational parts of legislation. Its prioritized defaults and exceptions allow a program to follow the organisation of a statute, rather than burying its qualifications in an unrelated implementation. Its literate programming approach also allows legal prose and code to be examined together. It is particularly well suited to calculations of benefits, taxes and eligibility.
- [**FLINT**](https://ceur-ws.org/Vol-3526/paper-03.pdf) represents interpretations of normative sources as actions with conditions and consequences and links them back to the relevant source provisions. [**eFLINT**](https://doi.org/10.1145/3425898.3426958) (van Binsbergen et al., 2020) is a related executable norm-specification language, grounded in transition systems and Hohfeldian legal relationships. It supports reasoning about changes in normative positions and violations of duties.

Consider a fictional benefit scheme. A general entitlement is limited by an income threshold, with an exception for hardship. A designated official has the power to make a determination, and a dissatisfied applicant may initiate an appeal. Catala is a natural way to express the computational entitlement and its exceptions. FLINT or eFLINT is a natural starting point for describing the authority to decide, the parties' normative positions and the consequences of an appeal. The governing provisions would still need to be interpreted and linked to their applicable edition and jurisdiction. Unresolved evidence or competing interpretations should not silently become a Boolean answer.

Could we represent all these things in Lean? Certainly. We could define a legal object language within its type theory and prove theorems about its semantics, its translations or the consistency of particular specifications. But constructing and validating that object language is substantive work, not something that happens merely because a proof assistant is present.

**A theorem prover can establish what follows from a formal interpretation of the law. It cannot, by that proof alone, establish that the interpretation is legally authoritative.** Both the formal reasoning and the correspondence to the source require evidence. A useful legal specification should also remain intelligible, amendable and contestable by the people whose lives it governs.

The lesson applies equally to aerospace, robotics and law: choose the semantics first, then the instrument with which to reason about them.

## What do we want the system to do?

**Requirements and specifications**

- [**FRET**](https://github.com/NASA-SW-VnV/fret) — NASA Ames. Express behavioural requirements in restricted English, inspect their meaning, and generate temporal-logic specifications. A useful starting point when the mathematics of a requirement matters as much as its wording.
- [**SpeAR**](https://loonwerks.com/tools/spear.html) — Loonwerks. Formalize requirements and investigate consistency, realizability and permitted behaviour. It helps detect a collection of individually sensible requirements that cannot be satisfied together.

A particularly important result is NASA's [*A Compositional Proof Framework for FRETish Requirements*](https://arxiv.org/abs/2201.03641) (Conrad et al., 2022). The authors formalize the meaning of FRETish in PVS and establish correspondence with generated past-time metric temporal logic. Formalizing the translation is a different undertaking from merely generating a formula.

Neither a restricted grammar nor a satisfiability check establishes that a specification expresses its author's intended requirement.

## Does the design satisfy the specification?

**Theorem proving, model checking and composition**

- [**PVS**](https://pvs.csl.sri.com/) — SRI International, with extensive NASA research and library contributions. A higher-order specification language and theorem prover with expressive types, useful for mathematical reasoning about engineering systems.
- [**AGREE**](https://loonwerks.com/tools/agree.html) — Loonwerks. Analyse system architectures by assigning assumptions and guarantees to components and reasoning about their composition.
- [**JKind**](https://loonwerks.com/tools/jkind.html) — Loonwerks. Verify safety properties of synchronous transition systems written in Lustre; obtain counterexamples when properties fail.
- [**OCRA**](https://ocra.fbk.eu/) — FBK. Verify contract refinement in component architectures, including specifications expressed in discrete or hybrid temporal logics.
- [**nuXmv**](https://fm.fbk.eu/tools/nuxmv/) — FBK. Symbolically check finite- and infinite-state synchronous system models.
- [**Plaidypvs**](https://shemesh.larc.nasa.gov/fm/pvs/) — a PVS embedding of differential dynamic logic, relevant when discrete control decisions interact with continuous dynamics.

For an especially good introduction to explaining proof dependencies, see Ghassabani, Whalen and Gacek's [*Efficient Generation of All Minimal Inductive Validity Cores*](https://loonwerks.com/publications/ghassabani2017fmcad.html) (2017). Identifying sufficient subsets of model elements can reveal why a property holds, which alternative arguments exist, and what a design change may invalidate.

## Can we construct the implementation rather than merely inspect it?

**Refinement, synthesis and numerical correctness**

- [**Specware**](https://www.kestrel.edu/research/specware/) — Kestrel Institute. Specify systems abstractly, compose specifications and refine them towards executable programs. Its mathematical foundations draw on category theory and higher-order logic.
- [**APT**](https://www.kestrel.edu/research/apt/) — Kestrel Institute. Transform programs and specifications in ACL2, generating proofs of the relevant relationships between successive representations.
- [**ATC**](https://www.kestrel.edu/research/atc/) — Kestrel Institute. Generate C from a supported fragment of ACL2 and produce a correctness proof with respect to its formal C model.
- [**PRECiSA and ReFlow**](https://shemesh.larc.nasa.gov/fm/PRECiSA/) — NASA Langley. Analyse round-off error and generate floating-point C implementations from real-valued PVS specifications, accompanied by contracts and mathematical evidence.
- [**Kodiak**](https://shemesh.larc.nasa.gov/fm/Kodiak/) — NASA Langley. Rigorous numerical analysis using interval methods and branch-and-bound, including constrained optimization and analysis of dynamical systems.
- [**MINERVA**](https://shemesh.larc.nasa.gov/fm/MINERVA/) — NASA Langley. A development methodology that compares numerical evaluations of formally verified algorithms with their software implementations. Agreement on tested inputs is evidence, not a proof of equivalence on every input.

There is also historical treasure here. Kestrel's [**KIDS**](https://www.kestrel.edu/research/kids/) project (1987–2001) pursued automated derivation of algorithms from formal specifications. Program synthesis and mathematically justified transformation did not begin with language models.

## What happens when the system actually runs?

**Mission execution, faults, testing and online monitoring**

- [**PLEXIL-V**](https://shemesh.larc.nasa.gov/fm/PLEXIL-V/) — NASA Langley. A formal verification environment for a plan-execution language developed for autonomous spacecraft operations.
- [**ICAROUS**](https://shemesh.larc.nasa.gov/fm/ICAROUS/) — NASA Langley. An architecture for integrating autonomous aircraft mission software with assured core functionality.
- [**FuzzM**](https://loonwerks.com/tools/fuzzm.html) — Loonwerks. Use model-checking constraints to guide test generation towards potentially difficult-to-reach behaviours.
- [**R2U2**](https://loonwerks.com/tools/r2u2.html) — a resource-conscious stream-based runtime verification framework. Monitor temporal properties of a system as it executes.
- [**Copilot**](https://copilot-language.github.io/) — a real-time stream language and runtime verification framework used in NASA research. Not the coding assistant of the same name.
- [**xSAP**](https://xsap.fbk.eu/) — FBK. Analyse fault propagation, fault trees and other safety properties of synchronous system models.

Runtime verification is the analysis of an observed execution against specified properties. It does not establish properties of unobserved executions; nor does a monitor, by itself, establish that the measured signals accurately represent the physical system.

For an example of tools being connected rather than reinvented, see [*From Natural Language Requirements to Runtime Monitors for Resource-Constrained Systems: Integrating FRET and R2U2*](https://loonwerks.com/publications/aurandt2026nfm.html) (Aurandt et al., 2026).

## How do we connect the pieces?

**System engineering and assurance arguments**

- [**COMPASS**](https://essr.esa.int/project/compass) — originating in ESA studies, developed by RWTH Aachen and FBK. Integrate architectural modelling with correctness, safety, dependability and performance analyses.
- [**TASTE**](https://www.essr.esa.int/project/taste) — an ESA-initiated embedded real-time development environment. Integrate heterogeneous software components and support code generation, scheduling analysis and early testing.
- [**COMPASTA**](https://fm.fbk.eu/projects/compasta/) — an ESA-funded FBK project connecting COMPASS analysis capabilities to TASTE's development environment.
- [**Resolute**](https://loonwerks.com/tools/resolute.html) — Loonwerks. Generate architectural assurance arguments from design models and logical rules.
- [**AdvoCATE**](https://www.nasa.gov/wp-content/uploads/2022/07/tool_support_for_assurance_case_development.pdf) — NASA Ames research on constructing, querying and maintaining structured assurance arguments.

Neither an assurance diagram nor a collection of successful analyses is a substitute for a justified connection between the evidence and the system under consideration.

## A small detour into the library

A useful theorem is not always useful if nobody can find it.

The [NASA PVS Library](https://github.com/nasa/pvslib) contains mathematical theories, engineering developments and proof strategies. Its associated [Hypatheon](https://shemesh.larc.nasa.gov/fm/pvs/Hypatheon/) project indexes PVS theories and declarations for theorem retrieval and use during proofs.

These are worthwhile precedents for anyone building a mathematical knowledge archive. Search is not proof, however, and retrieving several related theorems does not establish that their assumptions are compatible.

## Standards are not software

The European Cooperation for Space Standardization (ECSS) publishes, among others:

- [**ECSS-E-ST-40C Rev.1 — Software**](https://ecss.nl/standard/ecss-e-st-40c-rev-1-software-30-april-2025/?template=discovery) (2025).
- [**ECSS-Q-ST-80C Rev.2 — Software product assurance**](https://ecss.nl/standard/ecss-q-st-80c-rev-2-software-product-assurance-30-april-2025/) (2025).

These address engineering and assurance processes, not automated proof. They offer an important reminder that demonstrating a property of a model and establishing the adequacy of a complete engineering process are different tasks.

## Choosing the right tools

What should we ask of a tool?

1. What does it accept as input, and what does that input mean?
2. What property does it establish, and under which assumptions?
3. What artifact or counterexample does it produce?
4. Which parts of the computation, implementation and environment remain trusted?
5. Can the evidence be independently checked and reused?

The objective is not to assemble the largest possible toolchain. It is to choose the smallest collection of tools that addresses the actual engineering problem.

If a language model can make some of these tools easier to use, wonderful. The mathematical work of establishing what they do remains just as important.

*New birds may learn to fly in unfamiliar ways. The old watchers still have much to teach them.*

## The Margin

### The original workbenches

- [NASA Langley Formal Methods Research Programme](https://shemesh.larc.nasa.gov/fm/fm-main-research.html)
- [Loonwerks tools](https://loonwerks.com/tools/)
- [Kestrel Institute research](https://www.kestrel.edu/research/)
- [ESA Software Repository](https://essr.esa.int/)
- [FBK Formal Methods for Systems and Software Design](https://fm.fbk.eu/)

*Scope: This is an annotated reading and discovery guide, not a certification, interoperability assessment or claim that Preposterity has installed or tested these tools. Access, licensing, maintenance and compatibility vary by project; consult each project's documentation. Inclusion is neither an endorsement of Preposterity by the named organizations nor a ranking of tools.*
