---
title: "From natural language to formal specifications"
description: "A review of methods for expressing requirements as mathematical statements. A rover’s radio illustrates the difference between a duty to act and a guarantee of success."
slug: natural-language-formal-specifications
room: reading-room
type: case-study
published: "2026-12-20"
---

<div class="turtle-edition" aria-hidden="true"></div>

*Antonia Hoffman · Preposterity*

*Research, drafting and Agda example with G.P. Timothy Bourbaki VI (Astra, ChatGPT), an AI contributor.*

A rover loses radio contact behind a ridge. The mission plan instructs the rover to keep trying until the link returns. One reading requires an attempt at every scheduled opportunity. A second requires the attempts to succeed eventually. A guarantee of successful contact requires additional evidence about the radio link.

Readers can give *until* either interpretation. Each admits a precise mathematical statement. A proof assistant can establish one statement and supply a counterexample to the other under the same assumptions.

**Oogway** is a Preposterity research project on the conditions under which a mathematical claim retains its meaning across different systems of logic. A proof assistant such as PVS, Lean or Agda lets a researcher define mathematical objects and check deductions about them. The first task in Oogway is to identify the objects and assumptions that a second system must represent to express the same claim.

A **formal specification** defines the behaviour a system must exhibit or may permit. A convenient form for a radio requirement is a predicate on a *trace*, a sequence of observations and actions. The predicate assigns a precise condition to each possible history of the link. The same approach applies to a mathematical problem once the author identifies its domain and states the relation that its solutions must satisfy.

## The choice of a specification method

Three kinds of decisions recur in the literature. The author selects a vocabulary, assigns a mathematical meaning to each term and resolves the alternatives that affect the intended result. Different methods give the author help at different stages.

### Controlled languages and requirements templates

[James Ray Comer][1] described an experimental processor in 1979 that generated algebraic data type specifications from English. A data type gives the writer a restricted set of objects and operations. For a queue, for example, the author can specify the effect of removing an item immediately after inserting it into an empty queue. Extending the rule to a nonempty queue requires a choice of service order.

[Attempto Controlled English][2] restricts the grammar of English and assigns logical interpretations to accepted sentences. Its rules for resolving references allow an author to inspect the object denoted by a pronoun. In a sentence about a rover and its transmitter, the choice of referent determines which object must restart.

[Mavin and colleagues][3] developed the Easy Approach to Requirements Syntax (EARS) to give recurring requirements a consistent sentence structure. An event clause identifies a trigger. A response clause assigns an action to a component. The sentence “When the link fails, the controller shall retry” leaves the time of the first attempt open. An engineer who accepts a one-tick delay permits a behaviour that an immediate response rule excludes.

### Property patterns and mission languages

[Dwyer, Avrunin and Corbett][4] distinguished a recurring property from its *scope*, the interval over which the property holds. A prohibition on transmission during an inspection allows the rover to transmit its findings afterwards. A mission-wide prohibition prevents delivery of the findings by radio during the mission.

[García and colleagues][31] developed [PROMISE][5] to express and combine tasks for multiple robots. A mission can require visits to two sites while leaving their order to a planner. A specification that fixes the order removes the planner’s option to visit the second site first when debris blocks the first route.

[Etumi, Taylor and Farrell][6] examined space mission requirements and published a [corpus of formalizations][7]. Their RECONNECT pattern in §4.2 permits the loss of a signal to persist while attempts continue. Their TRANSMIT example also identifies a condition that the authors recovered from mission documentation. A record of the source of that condition lets the next reviewer distinguish a documented dependency from a modelling choice.

A standard reduces the number of decisions an author must make afresh. Once a catalogue separates the response from its scope, the reviewer can change the scope of one requirement and retain the agreed meaning of the response.

### Temporal logic and observation rules

Temporal logic expresses relations between events over time. NASA’s [Formal Requirements Elicitation Tool (FRET)][8] supports a structured language called FRETish. [Giannakopoulou and colleagues][9] describe the translation of these requirements into formulas that refer to past or future events. The tool lets an author examine the behaviour of a proposed requirement through simulation.

An engineer still has to define the event that counts as a return of service. A delayed packet can arrive during a new outage. A receiver that accepts any packet will report recovery. A receiver that requires a reply to a challenge issued during the current outage will continue to retry. Both receivers can implement the same temporal rule with different definitions of *online*.

[Liu and colleagues’ Lang2LTL][27] connects navigation instructions to locations in a particular environment. [English and colleagues’ VLTL-Bench][14] evaluates the association between logical propositions and the states that make them true. This association, called *grounding*, belongs in the specification whenever the result depends on an instrument or a map.

### Learned translation and clarification

[Chen and colleagues][26] fine-tuned T5 language models on pairs of sentences and temporal formulas. They first replaced specific propositions with symbols. This step allows commands about two different instruments to share a temporal structure. For a specific application, the authors describe two options. One uses a model to recognize the atomic propositions. The other fine-tunes the translator on domain-specific examples.

[Cosler and colleagues’ nl2spec][11] links a part of a formula to the phrase that produced it. A reviewer can correct the interpretation of “until” while preserving the definition of “online”. [LTLTalk][12] uses examples to distinguish candidate specifications. [Mendoza and colleagues’ ARTEMIS][13] selects traces that separate groups of candidates. In their candidate-generation experiment (§7.3, figure 8), Gemini produced no plausible reading within 1,000 candidates for 14.22% of requirements. A reviewer needs the option to reject the entire set.

For the rover, a single hypothetical history distinguishes the two readings. The controller continues to retry and the link remains down indefinitely. The mission designer can decide whether the controller has fulfilled its obligation without reading a temporal formula.

## Formal specifications in proof assistants

A specification becomes a proposition in a proof assistant once the author supplies the types of its variables and the definitions of its operations. The author can then ask whether the system model satisfies the proposition. A second, distinct theorem can establish that a translation procedure preserves a specified meaning.

**PVS.** [Dutertre and Stavridou][25] formalized avionics software requirements in the Prototype Verification System (PVS) and checked safety properties in a real-time control case study. Their §4 illustrates the first use. [Conrad and colleagues][10] illustrate the second. They proved agreement between the semantics of a FRETish fragment and its past-time metric temporal logic translation over finite traces. The radio example below uses unbounded time.

**Lean.** [ProofNet][28] pairs natural-language mathematics with Lean 3 theorem statements and informal proofs. [Murphy and colleagues’ LeanEuclid][22] supplies a theory of plane geometry for the interpretation of texts and diagrams. A point that appears to lie between two others in a drawing needs a corresponding relation in the model before a proof may depend on that order. [Poiroux and colleagues][23] compare automated assessments of statement fidelity with human judgments.

**Agda.** The radio example below expresses the requirement directly as a predicate on observations indexed by natural numbers. Agda checks the proof for every sequence satisfying the component assumptions. The choice between the two readings remains visible as an additional proposition.

## A retry guarantee from two component contracts

[Zave and Jackson][19] distinguish the behaviour of a machine from the behaviour of its environment. The rover controls its retry command. The terrain and the receiving station affect the return of the signal.

[Section 2.1 of Luckcuck and colleagues][16] describes two directions of reasoning. In the [CoCoSpec][17] example, engineers start with a system requirement and check whether the component contracts suffice. In the authors’ rover work, engineers derive a system contract from the contracts of individual software components. Comparing the requested and derived statements exposes a missing premise.

### Model and assumptions

One episode begins at detected loss. A tick is a scheduled opportunity to retry. The tick index $n$ ranges over the natural numbers starting at zero. At each tick, $C(n)$ records confirmed contact, $P(n)$ records the detector’s pending flag and $A(n)$ records a retry attempt. Each observation has a Boolean value. The first confirmed contact ends the obligation. The model assigns no deadline for recovery. A missing observation would require an additional convention. Here the instrument supplies a Boolean reading at every tick.

Write $D(n)$ for the condition that contact has remained absent through tick $n$, including the current tick.

$$
D(n) = (\forall i \le n, \neg C(i)).
$$

The detector must raise its flag throughout the outage. The controller must act on that flag in the same tick. These contracts apply at every tick.

$$
D(n) \Rightarrow P(n), \qquad P(n) \Rightarrow A(n).
$$

### The two readings of “until”

The weak reading $W$ requires continued attempts. The strong reading $S$ also requires a tick with confirmed contact.

$$
W = \forall n, (D(n) \Rightarrow A(n)).
$$

$$
S = W \land (\exists n, C(n)).
$$

**Theorem.** Every trace satisfying both component contracts satisfies $W$. On those traces, $S$ holds exactly when contact occurs at some tick.

**Proof.** Choose any tick $n$ and suppose $D(n)$ holds. The detector contract gives $P(n)$. The controller accepts that same flag at that same tick, so its contract gives $A(n)$. The choice of tick was arbitrary. This proves $W$.

If $S$ holds, its second conjunct supplies a tick with confirmed contact. Conversely, any such tick supplies the second conjunct. The first part of the proof supplies the first conjunct. Together they establish $S$.

For a counterexample to the stronger guarantee, set contact to false and both the flag and the retry command to true at every tick. Both components satisfy their contracts. No tick witnesses contact, so $S$ fails.

### The limit of a finite radio log

For each last observed tick $k$ of that outage, keep every observation through $k$ and let contact return at tick $k+1$. Keep the flag and retry command true. The resulting trace satisfies both contracts and the strong requirement. The original trace fails the strong requirement. Their identical finite records prevent a reviewer from distinguishing them by that record alone.

A deadline changes the evidence available to the reviewer. If contact is required by tick 30, a record with no contact at any tick from 0 through 30 refutes the requirement. A loss of contact at tick 30 alone tells us nothing about success at tick 29. The engineer who introduces that deadline has changed the mission requirement.

### Evidence and scope

The [Agda development](/preposterity/evidence/intent/Retry.agda) defines the two readings in `meaning`. The proofs `forward` and `backward` connect those readings to `compile`, which excludes a missed retry and, for the strong reading, requires a witness to contact. The reverse implication uses the Boolean type of the observations. The proofs `compose`, `upgrade` and `necessary` establish the theorem. The definitions `outage` and `extension` give the two histories. The proofs `agrees` and `extensionOK` cover every finite observation interval starting at tick zero. The file also checks failure of the detector and failure of the controller separately.

Agda 2.9.0 checked the file with `agda --safe --without-K Retry.agda` in the directory containing the source. The model assumes a synchronous handoff within a single tick. Applying it to an event-driven robot requires a separate argument about message delivery and scheduling. A controller with a one-tick delay requires a different timing contract. The example defines two exact word sequences by convention. Its mathematical result concerns the specified behaviour of the components.

## Errors in the original instruction

An author can omit a list number or omit a recovery deadline. A copy editor can restore the number when the list order is clear and no cross-reference depends on it. A deadline changes the set of permitted traces. A reviewer who supplies a deadline from experience has made a design decision.

Even a precise instruction can be wrong. Suppose the author explicitly requires contact within 30 ticks while a terrain model permits 45 ticks of uninterrupted radio shadow. A faithful translation retains the deadline. An independent review presents the 45-tick outage alongside the requirement and identifies the conflict. The designer can then reconsider the route, the communications equipment or the deadline.

Asking the same author to approve a polished paraphrase supplies little independent evidence. A predicted outage from a separately maintained terrain model gives the author a concrete reason to reconsider the instruction.

## Training a model to identify missing decisions

One possible training example pairs the radio instruction with two candidate formulas and a history on which they disagree. A second example explicitly requires eventual contact. In the first case the model should request a decision about permanent outage. In the second it should retain the success requirement and identify the missing environmental premise.

[Low-rank adaptation (LoRA)][29] trains additional weight matrices while keeping the underlying model weights fixed. [He, Popa and Danilevsky][30] report a trained adapter for clarification in document retrieval. An experiment in requirements engineering could compare an adapted model with the same base model given the same written instructions. Holding out entire mission families would test whether the model learned the distinction beyond familiar wording.

The evaluation should count missed ambiguities, unnecessary questions and unauthorized changes to explicit requirements separately. A model earns credit for preserving an explicit guarantee even when the available components cannot deliver it. The gap between the requested guarantee and the available evidence is a useful result for the engineer.

[Companion article · Assurance for formal proofs in higher mathematics](/preposterity/read/assurance-for-formal-proofs/)

## Sources and scope of the review

This narrative review covers selected work from 1979 to 2026 on requirements engineering and mathematical formalization. The sources include published studies, software documentation and preprints. The Agda example is an original adaptation of the communication pattern in Etumi and colleagues. The proposed training comparison remains an experiment to conduct.

- Comer 1979 · [An experimental natural-language processor for generating data type specifications][1]
- Fuchs et al. Attempto · [Attempto Controlled English for Knowledge Representation][2]
- Mavin et al. EARS · [Easy Approach to Requirements Syntax][3]
- Dwyer et al. 1998–99 · [Property specification patterns, 1998 and 1999][4]
- García et al. (2019) · [High-Level Mission Specification for Multiple Robots][31]
- García et al. PROMISE · [PROMISE, high-level mission specification for multiple robots][5]
- Etumi et al. §4.2 · [Towards A Catalogue of Requirement Patterns for Space Robotic Missions, §4.2][6]
- Spacepatterns · [Space mission patterns and requirements][7]
- NASA FRET · [Formal Requirements Elicitation Tool][8]
- Giannakopoulou et al. 2021 · [Automated formalization of structured natural language requirements][9]
- Liu et al. Lang2LTL · [Grounding Complex Natural Language Commands for Temporal Tasks in Unseen Environments][27]
- English et al. VLTL-Bench · [Verifiable Natural Language to Linear Temporal Logic Translation][14]
- Chen et al. NL2TL · [Transforming Natural Languages to Temporal Logics using Large Language Models][26]
- Cosler et al. nl2spec · [Interactively Translating Unstructured Natural Language to Temporal Logics with Large Language Models][11]
- Gavran, Darulova and Majumdar · LTLTalk · [Interactive Synthesis of Temporal Specifications from Examples and Natural Language][12]
- Mendoza et al. ARTEMIS §7 Fig. 8 · [Automating Requirements Formalization, §7.3, figure 8][13]
- Dutertre and Stavridou, §4 · [Requirements Analysis of Real-Time Control Systems using PVS][25]
- Conrad et al. 2022 · [A Compositional Proof Framework for FRETish Requirements][10]
- Azerbayev et al. ProofNet · [Autoformalizing and Formally Proving Undergraduate-Level Mathematics][28]
- Murphy et al. LeanEuclid · [Autoformalizing Euclidean Geometry][22]
- Poiroux et al. BEq+ · [Reliable Evaluation and Benchmarks for Statement Autoformalization][23]
- Zave and Jackson · [Four Dark Corners of Requirements Engineering][19]
- Luckcuck et al. §2.1 · [A Compositional Approach to Verifying Modular Robotic Systems][16]
- Champion et al. CoCoSpec · [A Mode-aware Contract Language for Reactive Systems][17]
- Hu et al. LoRA · [Low-Rank Adaptation of Large Language Models][29]
- He et al. clarification · [A Small Model Asks Better][30]

[1]: https://oaktrust.library.tamu.edu/items/5fcd5fba-5023-4e32-bf67-abdc1fabde43
[2]: https://attempto.ifi.uzh.ch/site/pubs/papers/reasoningweb2008_fuchs.pdf
[3]: https://ieeexplore.ieee.org/document/5328509
[4]: https://www.cs.utoronto.ca/~chechik/patterns/papers.html
[5]: https://doi.org/10.1145/3377812.3382143
[6]: https://arxiv.org/abs/2511.14438
[7]: https://github.com/mariefarrell/spacepatterns
[8]: https://software.nasa.gov/software/ARC-18066-1
[9]: https://doi.org/10.1016/j.infsof.2021.106590
[27]: https://arxiv.org/abs/2302.11649
[14]: https://arxiv.org/abs/2507.00877
[26]: https://aclanthology.org/2023.emnlp-main.985/
[11]: https://arxiv.org/abs/2303.04864
[12]: https://doi.org/10.1145/3428269
[13]: https://cs.stanford.edu/~trippel/pubs/mendoza_ICSE26.pdf
[25]: https://ntrs.nasa.gov/api/citations/19970029195/downloads/19970029195.pdf#page=73
[10]: https://arxiv.org/pdf/2201.03641
[28]: https://arxiv.org/abs/2302.12433
[22]: https://arxiv.org/abs/2405.17216
[23]: https://aclanthology.org/2025.emnlp-main.907/
[19]: https://doi.org/10.1145/237432.237434
[16]: https://arxiv.org/html/2208.05507v4
[17]: https://doi.org/10.1007/978-3-319-41591-8_24
[29]: https://arxiv.org/abs/2106.09685
[30]: https://arxiv.org/abs/2610.28686

[31]: https://doi.org/10.1145/3357766.3359535
