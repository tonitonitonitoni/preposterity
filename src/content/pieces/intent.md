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

A rover loses radio contact behind a ridge. The mission plan instructs the rover to keep trying until the link returns. One reading requires the controller to issue a retry command at every scheduled opportunity while the link is down. A second also requires contact to return eventually. To guarantee success, the designer needs evidence about the radio link.

Readers can give *until* either interpretation. Each admits a precise mathematical statement. A proof assistant can establish one statement and supply a counterexample to the other under the same assumptions.

This review follows a requirement from the words an author chooses to the mathematical statement a proof assistant checks. Two traditions in functional programming help locate a decision that can otherwise pass unnoticed. A grammar can give several expressions a common structure. A calculation can turn one precise specification into an efficient program. At what point did someone decide that the rover had to succeed?

A **formal specification** defines the behaviour a system must exhibit or may permit. A convenient form for a radio requirement is a predicate on a *trace*, a sequence of observations and actions. The predicate assigns a precise condition to each possible history of the link. The same approach applies to a mathematical problem once the author identifies its domain and states the relation that its solutions must satisfy.

## The choice of a specification method

Three kinds of decisions recur in the literature. The author selects a vocabulary, assigns a mathematical meaning to each term and resolves the alternatives that affect the intended result. Different methods give the author help at different stages.

### Controlled languages and requirements templates

In 1977, [Robert Balzer, Neil Goldman and David Wile][45] described a prototype that used context to fill gaps in a specification. A plausible completion could give an instruction a meaning its author never intended. The researchers therefore called for ways to show users the inferred assumptions and let them test those assumptions. Their next example concerned several subscribers sharing a satellite communications channel.

[James Ray Comer][1] described an experimental processor in 1979 that generated algebraic data type specifications from English. A data type gives the writer a restricted set of objects and operations. For a queue, for example, the author can specify the effect of removing an item immediately after inserting it into an empty queue. Extending the rule to a nonempty queue requires a choice of service order.

[Attempto Controlled English][2] restricts the grammar of English and assigns logical interpretations to accepted sentences. In 1996, [Schwitter and Fuchs][48] described how their system translated controlled English into a logical representation and then into Prolog. An author could question the resulting knowledge base in English and run the specification to see how it behaved. [Section 2.11 of the later account][2] explains how the language resolves pronouns. In a sentence about a rover and its transmitter, the choice of referent determines which object must restart.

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

[Cosler and colleagues’ nl2spec][11] links a part of a formula to the phrase that produced it. A reviewer can correct the interpretation of “until” while preserving the definition of “online”. [LTLTalk][12] uses examples to distinguish candidate specifications. [Mendoza and colleagues’ ARTEMIS][13] selects traces that separate groups of candidates. In their candidate-generation experiment (§7.3, figure 8), Gemini 2.5 Flash failed to produce a match within 1,000 candidates for 14.22% of the tested requirements. A match meant equivalence in linear temporal logic to an accepted reference. An author could still disagree with that reference. A reviewer needs the option to reject the entire set.

An earlier system used examples in the opposite direction. [Kelly and Nonnenmann’s WATSON][47] (1987) took accounts of typical system operation, inferred rules for how the system should respond and used domain axioms to constrain the result. Those scenarios supplied material for a specification. In the interactive methods above, a reviewer can start with competing specifications and ask for a scenario that separates them.

For the rover, a single hypothetical history distinguishes the two readings. The controller continues to retry and the link remains down indefinitely. The mission designer can decide whether the controller has fulfilled its obligation without reading a temporal formula.

## From grammatical structure to program calculation

### One specification in several languages

[Richard Montague][44] gave a formal account of quantification in a fragment of English in 1973. Consider a rover mission with arbitrarily many outages. “For each outage there is a finite bound on its duration” allows a different bound each time. “There is a finite bound on the duration of every outage” requires one bound that works throughout. A sequence of outages lasting one second, two seconds, three seconds and so on satisfies only the first sentence. The order of the quantifiers determines which histories the author permits.

In [Grammatical Framework][38] (2004), Aarne Ranta describes a functional language for writing grammars. An *abstract syntax tree* records how the parts of an expression fit together. A *concrete syntax* tells us how to express that tree in a particular language. A grammar can parse a sentence into candidate trees and render each tree in another notation. Types constrain which parts can fit together.

[Kristofer Johannisson][39] describes a practical use in the KeY software verification project. Its editor let authors work on a contract in the Object Constraint Language (OCL) and in natural language in parallel. It could generate English and German descriptions of OCL specifications. This gave a customer a way to inspect a condition that a programmer had written in a formal language.

For the radio instruction, imagine an editor that offers two expansions of “keep trying until contact returns”.

- At every scheduled opportunity while contact remains absent, issue a retry command.
- At every scheduled opportunity while contact remains absent, issue a retry command. Contact must eventually return.

The second sentence adds an obligation. An editor that always generates the second reading can translate it back into the same formula perfectly. That round trip tells the reviewer how consistently the editor handles the formula. The permanent outage tells the mission planner what accepting it would mean.

Mathematicians have also used controlled prose to write proofs. In 2009, [Kühlwein, Cramer, Koepke and Schröder][49] described the Naproche prototype. Authors could interleave formulas with sentences in a restricted mathematical language. The system translated the text into a structure from which it could generate proof obligations. This gave the reader a second question to ask of a translation. Do the preceding sentences justify the next step?

Ranta also tried the approach on [a passage of homotopy type theory][40] in 2014. His experimental grammar translated a closely structured English text into type-theoretic notation. He described the grammar as brittle. The example illustrates how much a translation can draw on the mathematical structure already present in the prose.

### Squiggol and the choice of a domain

An earlier tradition in functional programming begins once the author has chosen a mathematical meaning. Richard Bird, Lambert Meertens and colleagues developed the Bird–Meertens formalism, known as *Squiggol*. [Jeremy Gibbons’s history][41] traces their work on deriving programs by equational reasoning. Each equation licenses a change in how the program computes its answer.

Consider the maximum segment sum problem discussed by [Bird][42]. Given a finite list of integers, find the greatest sum of any contiguous segment. Does the word *segment* include the empty segment?

Our example uses the list $[-5,-3,-8]$.

- If the empty segment is available, its sum is zero. Every nonempty segment has a negative sum, so zero wins.
- If a segment must contain at least one element, the single entry $-3$ gives the greatest sum.

The choice appears in the calculation itself. Allow empty segments and start with a best suffix sum of zero. A suffix ends at the current position. On reading the next integer $x$, either extend the previous best suffix, whose sum was $s$, or choose the empty suffix. The new best sum is $\max(0,s+x)$. Keeping the largest value seen, including the initial zero, gives the answer in one pass.

For nonempty segments of a nonempty list, initialize both sums with the first entry. At each later entry the new best suffix sum is $\max(x,s+x)$, since a new segment must include that entry. The change from zero to $x$ records a decision about the meaning of one word in the instruction.

### A specification can leave a choice open

Suppose the author asks for the start and end positions of a maximizing segment. In $[2,-5,2]$, the first and last entries each give a maximum. The two segments have identical contents and different positions. A requirement to return the first occurrence would settle the tie. An author who needs only a maximizing segment can leave the tie unresolved.

[Mu, Ko and Jansson][43] developed a library for relational program derivation in Agda. A relation can associate an input with several acceptable outputs. A refinement can narrow those choices. For the segment problem, a reviewer would check that the implementation returns a segment for every admitted input and that every segment it returns attains the maximum. Returning the first maximum is then an implementation choice. Writing “first” into the original requirement would impose that choice on every future implementation.

## Formal specifications in proof assistants

A proof assistant such as PVS, Lean or Agda checks deductions from stated assumptions. A specification becomes a proposition once the author supplies the types of its variables and the definitions of its operations. The author can then ask whether the system model satisfies the proposition. A second, distinct theorem can establish that a translation procedure preserves a specified meaning.

**PVS.** [Dutertre and Stavridou][25] formalized avionics software requirements in the Prototype Verification System (PVS) and checked safety properties in a real-time control case study. Their §4 illustrates the first use. Their initial safety proofs failed. [The authors describe][51] how systems engineers and documents including the pilot’s manual helped them clarify the safety requirements and recover the assumptions needed to prove them. [Theorem 6.6 of Conrad and colleagues][10] illustrates the second use. They proved agreement between the semantics of a FRETish fragment and its past-time metric temporal logic translation over finite traces. The radio example below uses unbounded time.

**Lean.** [ProofNet][28] pairs natural-language mathematics with Lean 3 theorem statements and informal proofs. [Murphy and colleagues’ LeanEuclid][22] supplies a theory of plane geometry for the interpretation of texts and diagrams. A point that appears to lie between two others in a drawing needs a corresponding relation in the model before a proof may depend on that order. [Poiroux and colleagues][23] compare automated assessments of statement fidelity with human judgments.

**Agda.** The radio example below expresses the requirement directly as a predicate on observations indexed by natural numbers. Agda checks the proof for every sequence satisfying the component assumptions. The choice between the two readings remains visible as an additional proposition.

## A retry guarantee from two component contracts

[Zave and Jackson][19] distinguish the behaviour of a machine from the behaviour of its environment. The rover controls its retry command. The terrain and the receiving station affect the return of the signal.

[Section 2.1 of Luckcuck and colleagues][16] describes two directions of reasoning. In the [CoCoSpec][17] example, engineers start with a system requirement and check whether the component contracts suffice. In the authors’ rover work, engineers derive a system contract from the contracts of individual software components. Comparing the requested and derived statements exposes a missing premise.

### Model and assumptions

Detection of a loss starts one episode. Contact may already have returned by the first sample. A tick is a scheduled opportunity to retry. The tick index $n$ ranges over the natural numbers starting at zero. At each tick, $C(n)$ records confirmed contact, $P(n)$ records the detector’s pending flag and $A(n)$ records whether the controller issued a retry command. A command alone gives no evidence of packet delivery. Each observation has a Boolean value. The first confirmed contact ends the obligation. The model assigns no deadline for recovery. A missing observation would require an additional convention. Here the instrument supplies a Boolean reading at every tick.

Write $D(n)$ for the condition that contact has remained absent through tick $n$, including the current tick.

$$
D(n) = (\forall i \le n, \neg C(i)).
$$

The detector must raise its flag throughout the outage. The controller must act on that flag in the same tick. These contracts apply at every tick.

$$
D(n) \Rightarrow P(n), \qquad P(n) \Rightarrow A(n).
$$

### The two readings of “until”

The weak reading $W$ requires a retry command at every offline tick before the first confirmed contact. The strong reading $S$ also requires a tick with confirmed contact.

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

### A second outage as a negative control

[Etumi, Taylor and Farrell’s RECONNECT pattern][6] applies whenever a required connection is down. Our two readings cover one episode. The difference becomes visible as soon as the radio fails again.

Consider one link. Take a retry command as the action required at each offline tick. The repeated requirement is

$$
\forall n,\quad \neg C(n) \Rightarrow A(n).
$$

The table shows whether the receiver confirms the link, the detector raises its flag and the controller issues a retry command. The last row applies to every tick from 3 onwards.

| Tick | Link | Flag | Retry |
| --- | --- | --- | --- |
| 0 | No | Yes | Yes |
| 1 | Yes | No | No |
| 2 | No | No | No |
| 3+ | Yes | No | No |

At tick 1 the receiver confirms contact. From that tick onwards, $D(n)$ is false because the history contains a confirmed contact. The detector can therefore leave the flag down at tick 2 and still satisfy its contract. Both component contracts hold. The trace satisfies both $W$ and $S$, yet the controller misses the second outage.

For a positive control, keep the same contact history and raise the flag and issue a retry command at tick 2. The repeated requirement now holds. An engineer who wants to reuse the one-episode proof must also show that each new loss starts a fresh episode.

### The limit of a finite radio log

Return to the permanent outage in which the controller retries at every tick. For each last observed tick $k$, keep every observation through $k$ and let contact return at tick $k+1$. Keep the flag and retry command true. The resulting trace satisfies both contracts and the strong requirement. The original trace fails the strong requirement. Their identical finite records prevent a reviewer from distinguishing them by that record alone.

[Alpern and Schneider][46] distinguish *safety* from *liveness*. On unrestricted Boolean histories, $W$ is a safety property. A missed command before the first recovery leaves a finite record that no continuation can repair. Eventual contact is a liveness property. Every finite history can still be followed by contact. The conjunction $S$ is neither pure safety nor pure liveness. An endless sequence of retries without contact defeats it without a finite witness, while a missed command can defeat it in one tick. Once we assume both component contracts, $W$ follows and only the question of eventual contact remains.

A deadline changes the evidence available to the reviewer. If contact is required by tick 30, a record with no contact at any tick from 0 through 30 refutes the requirement. A loss of contact at tick 30 alone tells us nothing about success at tick 29. The engineer who introduces that deadline has changed the mission requirement.

### Evidence and scope

The [Agda development](/preposterity/evidence/intent/Retry.agda) defines the two readings in `meaning`. The proofs `forward` and `backward` connect those readings to `compile`, which excludes a missed retry and, for the strong reading, requires a witness to contact. The reverse implication uses the Boolean type of the observations. The proofs `compose`, `upgrade` and `necessary` establish the theorem. The definitions `outage` and `extension` give the two histories. The proofs `agrees` and `extensionOK` cover every finite observation interval starting at tick zero. The file also checks failure of the detector and failure of the controller separately.

For the second outage, `episodePasses` proves the strong one-episode reading and `repeatedFails` refutes `EveryOutage` at tick 2. The proof `repeatedPasses` checks the positive control. These results concern our single-link model. The parser recognizes two fixed sequences of words and assumes that the input has already been split into words.

Agda 2.9.0 checked the file with `agda --safe --without-K Retry.agda` in the directory containing the source. The model assumes a synchronous handoff within a single tick. Applying it to an event-driven robot requires a separate argument about message delivery and scheduling. A controller with a one-tick delay requires a different timing contract. Its mathematical result concerns the specified behaviour of the components.

## Errors in the original instruction

An author can omit a list number or omit a recovery deadline. A copy editor can restore the number when the list order is clear and no cross-reference depends on it. A deadline changes the set of permitted traces. A reviewer who supplies a deadline from experience has made a design decision.

Even a precise instruction can be wrong. Suppose the author explicitly requires contact within 30 ticks while a terrain model permits 45 ticks of uninterrupted radio shadow. A faithful translation retains the deadline. An independent review presents the 45-tick outage alongside the requirement and identifies the conflict. The designer can then reconsider the route, the communications equipment or the deadline.

Asking the same author to approve a polished paraphrase supplies little independent evidence. A predicted outage from a separately maintained terrain model gives the author a concrete reason to reconsider the instruction.

## Two ways to find a missing requirement

The radio proof leaves us with a question. What would the rest of the system have to supply for the stronger claim to hold? An engineer can work backwards from the desired result. A reviewer can also examine the argument for the result and ask which obligations the author overlooked. The two investigations need different evidence.

### Pacti and the missing component

[Incer and colleagues][32] implement four operations on assume–guarantee contracts in [Pacti][33]. The initial implementation represents assumptions and guarantees by systems of linear inequalities.

- **Composition** gives a contract for components operating together.
- **Refinement** tests whether one contract can replace another. The replacement must admit every environment the original allowed. Every implementation of the replacement must satisfy the original contract.
- **Strong merging** combines specifications that apply simultaneously to the same component.
- **Quotient** works backwards from a system contract and a partial design to specify the missing component.

Let $C$ be the required system contract and $A$ the contract for the existing components. We seek a contract $B$ such that

$$
A \parallel B \preceq C.
$$

In words, the composition of $A$ and $B$ must refine $C$. Where the quotient exists, $C/A$ is the most permissive solution for the given interfaces. The procedure ContractQuotient in [Algorithm 1, §4 of the preprint][32] can return a stricter contract. Meeting that contract suffices. A component that misses it may still meet the system objective.

Consider our own example. A mission planner writes, *The rover must stop within two metres.* Before allocating a single millisecond, the engineer asks where the two metres begin. The planner chooses the instant a hazard enters the rover’s path.

- **Requested.** From that instant to rest, the rover may travel at most two metres.
- **Given for this example.** The rover travels at 1.5 metres per second until braking begins. The brake contract allows at most 1.4 metres of travel thereafter.
- **Derived.** The remaining 0.6 metres allow 0.4 seconds for detection, communication and actuation together. For a delay $\tau$ measured in seconds, the allocation is $\tau \leq (2-1.4)/1.5 = 0.4$.
- **Unresolved.** Can the installed equipment meet the budget under the conditions in which the brake contract holds?

Suppose the controller starts its clock when it receives the alert. Detection and delivery take 0.1 seconds. The controller then takes its full 0.4 seconds to initiate braking. At the permitted braking distance, the rover travels $1.5(0.1+0.4)+1.4=2.15$ metres. The controller passes its local timing test. The system can still fail.

This hand calculation illustrates the contract question. We have assumed the braking bound for the example. Establishing it on a rover would require separate evidence.

### CLARISSA and the missing premise

[Murugesan and colleagues][34] extend Assurance 2.0 in the CLARISSA research programme. They keep the author’s sentence alongside three fields that a reviewer can inspect. Section 5.1 describes manual entry and an experimental use of open-source language models to suggest entries in the Assurance and Safety Case Environment (ASCE). The authors report limitations in the extraction.

Consider a proposed entry for JANUS, our rover scenario.

- **Object.** The communications controller.
- **Property.** It commands a retry at every scheduled opportunity.
- **Environment.** Contact remains absent and the energy reserve exceeds a specified threshold.

The energy condition introduces a decision. The experts consulted by [Etumi and colleagues][6] discussed entering a power-saving mode and trying again later. Compare the two requirements for one episode before imposing the component contracts. Suppose contact never returns. The rover retries while its reserve exceeds the threshold, then stops when the reserve falls below it and stays there. The guarded rule permits this history. The original $W$ rejects it. The original component contracts would still force the controller to retry. A decision to permit a pause therefore requires a review of those contracts too.

The authors translate the structured case into answer set programming (ASP) and use the goal-directed solver s(CASP). In [Table 1][34], the top claim becomes a query, subclaims become predicates, arguments become rules and evidence becomes facts. A defeater becomes a negated goal. A binding supplies a substitution for a variable.

Section 5.4 examines consistency, adequacy, completeness and compatibility between theories. In the ArduCopter example, the authors specify what a complete assessment must include and ask the solver for a way that condition can fail. Figure 12 identifies a missing process-completeness property for the security assessment. The result locates a gap in the case. Its reach depends on what the reviewer put in the completeness rule.

**Oogway** is a Preposterity research project on the conditions under which a mathematical claim retains its meaning across different systems of logic. A distinction between forms of negation illustrates the problem. For a ground atom $p$ (a statement with no variables), default negation holds when $p$ is absent from the stable model under consideration. Explicit negation lets an author assert the contrary directly. A solver timeout establishes neither conclusion. In [s(CASP)][35], constructive negation can return conditions on variables under which a negated goal succeeds. A [Dunn–Belnap][36] review using [Belnap’s four evidence states][50] could separately record support for a claim, support against it, both or neither. Connecting those records to the solver would require a precise account of which conclusions count as evidence in each direction.

## A proposed review process

![A review follows the instruction to a system contract, compares missing obligations with derived guarantees, then checks the argument. The numbered steps below describe both branches.](/preposterity/evidence/intent/review.svg)

[Full-size diagram](/preposterity/evidence/intent/review.svg) · [Mermaid source](/preposterity/evidence/intent/review.mmd)

1. **Record the instruction.** Preserve the original words. Use EARS, Attempto or FRETish to constrain the wording, and PROMISE or the space mission patterns to identify domain terms. An object, property and environment give the author a first reading to inspect.
2. **Separate the readings.** Render each candidate specification in words, as in the KeY editor. Look for an execution on which the candidates disagree. The interactive methods reviewed above give the author a way to choose. Record the choice in the system contract.
3. **Work in both directions.** Use a quotient to seek missing obligations. Independently compose the available contracts to derive their joint guarantee. Compare that guarantee with the requested one, checking the assumptions at each interface as in [AGREE][37], [CoCoSpec][17] and the [rover study][16].
4. **Review the argument.** Bring the requirement, open obligations and derived guarantees into the assurance case. Use domain rules to test for omissions and record objections alongside the evidence they challenge.
5. **Check the mathematics independently.** State the obligations in a proof assistant such as PVS, Lean or Agda. When moving between logics, specify which assumptions and conclusions survive the translation. This last question is the subject of Oogway.

The diagram combines methods from the literature into a proposal. The Agda example above checks the radio argument alone.

### How much structure does a guarantee need?

The segment example turns on whether the author needs a sum, a segment or a particular segment. A similar question arises when a reviewer decides what to record about the rover. The same radio log can answer one question and leave another undecided.

- **Did the rover keep trying?** Compare the scheduled opportunities during the outage with the retry commands.
- **Did contact return within 30 seconds?** Identify the start of the outage and the first confirmed contact. Relating ticks to seconds requires a clock model.
- **Did the rover recover without depleting its reserve?** Track energy use through recovery and define the minimum acceptable reserve.
- **Did the rover finish the mission despite the outage?** Identify which tasks depend on contact and which alternative plans count as success. A rover could finish autonomously without ever reconnecting.

For a precise test, fix the admissible histories and the claim. The retained observations suffice to decide the claim exactly when every pair of admissible histories with identical observations agrees on its truth. To challenge a proposed simplification, remove one observation and look for two histories that now look alike but give different answers. A single such pair explains why that distinction matters. Different sets of observations may each suffice. This test establishes that the answer is well defined on the observed values. Finding an executable decision procedure or a least-cost set of observations takes further work.

## Training a model to identify missing decisions

One possible training example pairs the radio instruction with two candidate formulas and a history on which they disagree. A second example explicitly requires eventual contact. In the first case the model should request a decision about permanent outage. In the second it should retain the success requirement and identify the missing environmental premise.

[Low-rank adaptation (LoRA)][29] trains additional weight matrices while keeping the underlying model weights fixed. [He, Popa and Danilevsky][30] report a trained adapter for clarification in document retrieval. An experiment in requirements engineering could compare an adapted model with the same base model given the same written instructions. Holding out entire mission families would test whether the model learned the distinction beyond familiar wording.

The evaluation should count missed ambiguities, unnecessary questions and unauthorized changes to explicit requirements separately. A model earns credit for preserving an explicit guarantee even when the available components cannot deliver it. The gap between the requested guarantee and the available evidence is a useful result for the engineer.

[Companion article · Assurance for formal proofs in higher mathematics](/preposterity/read/assurance-for-formal-proofs/)

## Sources and scope of the review

This narrative review covers selected work from 1973 to 2026 on requirements engineering and mathematical formalization. The sources include published studies, software documentation and preprints. The Agda example is an original adaptation of the communication pattern in Etumi and colleagues. The proposed training comparison remains an experiment to conduct.

- Montague (1973) · [The Proper Treatment of Quantification in Ordinary English][44]
- Balzer, Goldman and Wile (1977) · [Informality in Program Specifications][45], p. 393
- Comer 1979 · [An experimental natural-language processor for generating data type specifications][1]
- Schwitter and Fuchs (1996) · [Attempto, From Specifications in Controlled Natural Language towards Executable Specifications][48]
- Fuchs et al. Attempto · [Attempto Controlled English for Knowledge Representation][2]
- Mavin et al. EARS · [Easy Approach to Requirements Syntax][3]
- Dwyer et al. 1998–99 · [Property specification patterns, 1998 and 1999][4]
- García et al. (2019) · [High-Level Mission Specification for Multiple Robots][31]
- García et al. PROMISE · [PROMISE, high-level mission specification for multiple robots][5]
- Etumi et al. §4.2 · [Towards A Catalogue of Requirement Patterns for Space Robotic Missions, §4.2][6]
- Spacepatterns · [Space mission patterns and requirements][7]
- NASA FRET · [Formal Requirements Elicitation Tool][8]
- Giannakopoulou et al. 2021 · [Automated formalization of structured natural language requirements][9]
- Alpern and Schneider (1985) · [Defining Liveness][46]
- Kelly and Nonnenmann (1987) · [Inferring Formal Software Specifications from Episodic Descriptions][47]
- Liu et al. Lang2LTL · [Grounding Complex Natural Language Commands for Temporal Tasks in Unseen Environments][27]
- English et al. VLTL-Bench · [Verifiable Natural Language to Linear Temporal Logic Translation][14]
- Chen et al. NL2TL · [Transforming Natural Languages to Temporal Logics using Large Language Models][26]
- Cosler et al. nl2spec · [Interactively Translating Unstructured Natural Language to Temporal Logics with Large Language Models][11]
- Gavran, Darulova and Majumdar · LTLTalk · [Interactive Synthesis of Temporal Specifications from Examples and Natural Language][12]
- Mendoza et al. ARTEMIS §7 Fig. 8 · [Automating Requirements Formalization, §7.3, figure 8][13]
- Ranta (2004) · [Grammatical Framework][38]
- Johannisson · [Natural Language Specifications, chapter 7 of Verification of Object-Oriented Software][39]
- Kühlwein, Cramer, Koepke and Schröder (2009) · [The Naproche System][49]
- Ranta (2014) · [Translating Homotopy Type Theory in Grammatical Framework][40]
- Gibbons · [The School of Squiggol, a history of the Bird–Meertens formalism][41]
- Bird (1989) · [Algebraic Identities for Program Calculation][42]
- Mu, Ko and Jansson (2009) · [Algebra of programming in Agda, dependent types for relational program derivation][43]
- Dutertre and Stavridou, §4 · [Requirements Analysis of Real-Time Control Systems using PVS][25]
- Conrad et al. 2022 · [A Compositional Proof Framework for FRETish Requirements][10]
- Azerbayev et al. ProofNet · [Autoformalizing and Formally Proving Undergraduate-Level Mathematics][28]
- Murphy et al. LeanEuclid · [Autoformalizing Euclidean Geometry][22]
- Poiroux et al. BEq+ · [Reliable Evaluation and Benchmarks for Statement Autoformalization][23]
- Zave and Jackson · [Four Dark Corners of Requirements Engineering][19]
- Luckcuck et al. §2.1 · [A Compositional Approach to Verifying Modular Robotic Systems][16]
- Champion et al. CoCoSpec · [A Mode-aware Contract Language for Reactive Systems][17]
- Incer et al. 2023 · [Pacti, Scaling Assume-Guarantee Reasoning for System Analysis and Design][32]
- Incer et al. 2025 · [Pacti, Assume-Guarantee Contracts for Efficient Compositional Analysis and Design][33]
- Murugesan et al. 2025 · [Automating Semantic Analysis of System Assurance Cases Using Goal-Directed ASP][34], §§5.1–5.4, Table 1 and Figure 12
- Arias et al. · [Justifications for Goal-Directed Constraint Answer Set Programming][35], §2
- Belnap (1977) · [A Useful Four-Valued Logic][50]
- Stanford Encyclopedia of Philosophy · [Relevance Logic][36]
- Loonwerks · [Assume Guarantee Reasoning Environment (AGREE)][37]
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
[32]: https://arxiv.org/abs/2303.17751
[33]: https://doi.org/10.1145/3704736
[34]: https://doi.org/10.1017/S1471068424000425
[35]: https://arxiv.org/pdf/2009.10238#page=3
[36]: https://plato.stanford.edu/entries/logic-relevance/
[37]: https://loonwerks.com/AGREE-Updates/
[38]: https://doi.org/10.1017/S0956796803004738
[39]: https://doi.org/10.1007/978-3-540-69061-0_7
[40]: https://www.grammaticalframework.org/~aarne/gf-hott/
[41]: https://www.cs.ox.ac.uk/people/jeremy.gibbons/publications/squiggol-history.pdf
[42]: https://doi.org/10.1093/comjnl/32.2.122
[43]: https://doi.org/10.1017/S0956796809007345
[44]: https://static1.squarespace.com/static/592b5bbfd482e9898c67fd98/t/5f25ad9726a28453d03d64ab/1596304792754/montague73.pdf
[45]: https://ijcai.org/proceedings/1977/0091.pdf#page=5
[46]: https://www.cs.cornell.edu/fbs/publications/DefLiveness.pdf
[47]: https://cdn.aaai.org/AAAI/1987/AAAI87-023.pdf
[48]: https://arxiv.org/abs/cmp-lg/9603004
[49]: https://naproche-net.github.io/downloads/2009-emergingsystems.pdf
[50]: https://doi.org/10.1007/978-94-010-1161-7_2
[51]: https://ntrs.nasa.gov/api/citations/19970029195/downloads/19970029195.pdf#page=78
