---
title: "Assurance for formal proofs in higher mathematics"
description: "A worked example from the Liquid Tensor Experiment shows why the scale and the error bound in a lemma matter to the mathematician who cites it."
slug: assurance-for-formal-proofs
room: reading-room
type: case-study
published: "2026-12-20"
---

<div class="turtle-edition" aria-hidden="true"></div>

*Antonia Hoffman · Preposterity · Literature review · 20 December 2026*

*Research and drafting assistance from G.P. Timothy Bourbaki VI (Astra, ChatGPT), an AI contributor.*

A mathematician proves that an equation admits solutions to every prescribed accuracy. A colleague cites the result to obtain an exact solution. Both may have a machine-checked proof. The question for a reviewer is which lemma justifies passage to the limit.

The [Liquid Tensor Experiment](https://leanprover-community.github.io/liquid/sect0001.html) gives a particularly instructive answer. One of its lemmas uses completeness to obtain a stronger conclusion at a different scale. A reader who remembers only “weak exactness implies exactness” can lose the constants needed for the next proof.

Aerospace engineers face a related problem when separate teams verify components of a flight system. In an assume–guarantee design, each team states the conditions under which its guarantee holds. The system argument must show that the connected components supply those conditions. **A mathematical proof review can apply the same discipline to the use of a lemma.** The reviewer identifies the precise conclusion available at the point of use and checks that it supplies the next premise.

This focused narrative review follows two bodies of literature in parallel. Requirements engineering and aerospace assurance supply methods for relating local evidence to a system claim. Mathematical formalization supplies the statements, proof objects and examples against which those methods must earn their use. The architecture below is a proposal for review. Its individual methods have distinct histories.

[Companion article · From natural language to formal specifications](/preposterity/read/natural-language-formal-specifications/)

## The review architecture

A **contract** states the assumptions under which a component supplies a guarantee. An **interface** specifies the objects and facts available to another component. In mathematics a lemma supplies a contract, and its interface includes the meanings of the symbols in its statement.

![Two lines of reasoning meet at step eight. Independent review can reopen the interpretation or a missing premise.](/preposterity/evidence/proof-assurance/architecture.svg)

[Mermaid source](/preposterity/evidence/proof-assurance/architecture.mmd) · [Full-size diagram](/preposterity/evidence/proof-assurance/architecture.svg)

1. **Source claim and vocabulary.** Record the source passage, definitions and mathematical domain.
2. **Candidate formal statements.** Express each consequential interpretation with its quantifiers.
3. **Distinguishing cases.** Find an object that satisfies one reading and violates another.
4. **Agreed theorem.** Preserve the selected interpretation and the reason for the choice.
5. **Required premises.** Work backwards from the theorem to the statements its proof requires.
6. **Available lemmas.** Read the hypotheses and conclusions that the existing proofs actually establish.
7. **Derived guarantee.** Compose the lemmas while retaining changes in constants and domains.
8. **Compare obligations and evidence.** Identify a valid implication, a missing bridge or a counterexample.
9. **Assurance case and objections.** Connect the conclusion to its evidence and record challenges to the argument.
10. **Independent review.** Check the formal derivation and independently reconstruct the intended claim.

Steps 5 and 6 begin separate lines of reasoning. Their independence matters. If the available library dictates the target, the comparison at step 8 can merely confirm that the library proves its own statement.

## 1. Source claim and vocabulary

[Zave and Jackson](https://doi.org/10.1145/237432.237434) distinguish the required outcome from assumptions about the environment in which a machine operates. A mathematical analogue is the distinction between a desired theorem about all normed spaces and a theorem whose proof requires completeness. The source of that extra premise belongs in the review.

[Comer’s 1979 study](https://oaktrust.library.tamu.edu/items/5fcd5fba-5023-4e32-bf67-abdc1fabde43) used a restricted vocabulary to generate algebraic data type specifications from English. [Dwyer, Avrunin and Corbett](https://www.cs.utoronto.ca/~chechik/patterns/papers.html) later separated recurring temporal properties from their scopes. Both approaches reduce the number of choices an author makes afresh. A mathematical vocabulary can serve a similar purpose by giving *uniform*, *pointwise* and *almost everywhere* distinct entries with precise definitions.

## 2. Candidate formal statements

NASA’s [FRET](https://software.nasa.gov/software/ARC-18066-1) gives structured requirements a temporal interpretation. [Conrad and colleagues](https://arxiv.org/abs/2201.03641) used the Prototype Verification System (PVS) to establish a correspondence between the specified FRETish semantics and a past-time temporal translation over finite traces. A theorem about a translation begins after a choice of source meaning.

In mathematics, [ProofNet](https://arxiv.org/abs/2302.12433) pairs informal statements with Lean declarations. [Poiroux and colleagues](https://aclanthology.org/2025.emnlp-main.907/) study how well automated comparisons of formal statements agree with human judgments. For an individual review, put the disputed quantifiers on the page.

Let $X$ and $Y$ be normed spaces, $T:X→Y$ a bounded linear map and $b∈Y$. Consider the statements

$$
\begin{gathered}
A(b):\quad \forall \varepsilon>0\;\exists x\in X,\\
\|Tx-b\|<\varepsilon.
\end{gathered}
$$

$$
E(b):\quad \exists x\in X,\quad Tx=b.
$$

The first places $b$ in the closure of the range. The second places $b$ in the range itself. An exact solution gives the first statement by using the same witness for every tolerance.

## 3. Distinguishing cases

[Cosler and colleagues](https://arxiv.org/abs/2303.04864) connect parts of temporal formulas to the phrases that produced them. [Mendoza and colleagues, §§4–7](https://cs.stanford.edu/~trippel/pubs/mendoza_ICSE26.pdf) use distinguishing traces to help a reader choose between competing specifications. A mathematical counterexample serves the same purpose.

For example, [Etumi, Taylor and Farrell, §4.2](https://arxiv.org/pdf/2511.14438#page=9) distinguish a duty to attempt reconnection from a guarantee of eventual success. An indefinitely unavailable link separates the two readings. In analysis, an indefinitely improving approximation can play the same diagnostic role.

**Example.** Take $X=Y=\ell^2$, the space of square-summable real sequences indexed by positive integers. Set $(Tx)_n=x_n/n$ and $b_n=1/n$. The operator is bounded since $\|Tx\|\leq\|x\|$, and $b$ belongs to the space since the series of reciprocal squares converges.

For each positive integer $N$, choose $x^{(N)}$ equal to one in the first $N$ positions and zero thereafter. Then

$$
\|Tx^{(N)}-b\|^2=\sum_{n>N}n^{-2}\longrightarrow 0.
$$

Thus $A(b)$ holds. An exact solution would have every coordinate equal to one. Such a sequence has infinite squared norm, so $E(b)$ fails. **Both spaces are complete.** The missing information concerns the range of the map or the behaviour of the chosen witnesses. Indeed, successive witnesses here remain one unit apart.

## 4. Agreed theorem

The distinction gives the author a precise choice. A result about approximation may stand as written. A claim of exact solvability needs further evidence. Closedness of the range suffices for the implication from $A(b)$ to $E(b)$ for every $b$, by the definition of closure. For one particular $b$, an explicit preimage suffices.

A reviewer should retain the premise the author selected. [Gandhi, Tadipatri and Gowers, §1](https://doi.org/10.4230/LIPIcs.ITP.2025.12) illustrate a complementary process. Their Lean generalizer can recover that a proof concerning the square root of 17 uses primality. The generalization records a sufficient property for that proof. Primality cannot be necessary for irrationality of a square root, as the composite integer 6 illustrates.

## 5. Required premises

The [Assume Guarantee REasoning Environment (AGREE)](https://loonwerks.com/AGREE-Updates/) checks architectural models by relating assumptions and guarantees at successive levels. [Backes, Cofer and Amundson](https://loonwerks.com/publications/backes2021techreport.html) describe its application to an unmanned helicopter. The method asks which component commitments suffice for a specified system result. AGREE names this tool. Assume–guarantee reasoning also includes other methods, such as the categorical stability results in §8.

[Incer and colleagues’ Pacti](https://arxiv.org/abs/2303.17751) implements operations on contracts. One operation, the *quotient*, describes the missing contribution required alongside an existing component. In a contract algebra with a suitable residual, write $U\preceq V$ when $U$ refines $V$. For compatible interfaces, the defining relation takes the form

$$
A\otimes B\preceq G\iff B\preceq G/A.
$$

In this formula the letters denote contracts. Here $A$ is available, $G$ is the goal and $B$ is the missing component. The equivalence assumes that composition has this right adjoint. [Pacti, §3, Principle 1](https://arxiv.org/pdf/2303.17751#page=4) permits a tool to report a refinement $Q$ of the quotient. If $B$ refines $Q$, transitivity establishes sufficiency. A failure to refine $Q$ alone cannot exclude $B$ from the exact solution set. In arbitrary mathematics, a search for extra hypotheses can have several incomparable answers. Pacti’s linear inequality machinery does not calculate a missing lemma for an arbitrary theorem.

For $Tx=b$ in §2, one useful backwards step is to ask for approximate witnesses that form a Cauchy sequence. This gives the analyst a concrete intermediate statement to seek.

## 6. Available lemmas

[Luckcuck and colleagues, §2.1](https://arxiv.org/html/2208.05507v4) contrast a check against a predefined system property with their derivation of a system contract from node contracts. Their [verification materials](https://zenodo.org/records/18273311) distinguish the models from the evidence for their properties. A proof library permits a similar forward reading.

A particularly good specimen is the [Liquid Tensor Experiment blueprint, Definitions 1.4.7–8 and Lemma 1.4.11](https://leanprover-community.github.io/liquid/sec-some_normed_homological_algebra.html). A cochain complex consists of groups linked by maps $d$ with $d^2=0$. In a system of such complexes, restriction takes an element from a larger scale to a smaller one. Write $x|_c$ for restriction to scale $c$.

For positive degrees through $m$ and scales $c\ge c_0$, weak exactness with scale factor $k\ge1$ and bound $K\ge0$ allows an arbitrary positive error. Given $x$ at scale $kc$, for each $\varepsilon>0$ one may choose $y$ at scale $c$, one degree lower, with

$$
\|x|_c-dy\|\le K\|dx\|+\varepsilon.
$$

For a cocycle, meaning $dx=0$, the right side is simply the tolerance. The preceding sequence example explains the danger of dropping that tolerance without examining the witnesses.

## 7. Derived guarantee

For an admissible system of complexes of complete normed abelian groups, Lemma 1.4.11 removes the additive tolerance **at scale factor $k^2$ and bound $K+\delta$ for every $\delta>0$**. Here admissibility means that both the differentials and the restriction maps are norm-nonincreasing (Definition 1.4.5). The [Lean declaration and proof](https://github.com/leanprover-community/lean-liquid/blob/92f188bd17f34dbfefc92a83069577f708851aec/src/system_of_complexes/completion.lean#L44-L70) explicitly require separated, complete spaces at every degree and scale.

In degree zero the incoming differential is zero. For a cocycle, the norm of its restriction is therefore bounded by every positive tolerance. That norm is zero, and separation forces the restriction itself to be zero.

In positive degrees the cocycle argument uses weak exactness twice. The proof first takes approximate preimages at the intermediate scale $kc$ for a cocycle at scale $k^2c$. It then corrects differences of successive preimages at scale $c$. Subtracting a coboundary preserves the differential because $d^2=0$. The corrections allow the proof to arrange

$$
\|y^{j+1}-y^j\|\le 2^{-j}.
$$

The result follows from the summability of this bound, completeness and continuity of the differential. The blueprint’s Lemma 1.4.9 handles the passage beyond cocycles with the additional allowance in the bound. This account identifies the dependencies of the published argument. The simple diagonal operator in §3 is a separate illustration.

## 8. Compare obligations and evidence

A downstream proof expecting input at scale $kc$ must explain access to data at $k^2c$. For $k>1$ and positive $c$, that is a larger scale. Likewise, an allowance for every positive $\delta$ cannot silently become an attained estimate with $\delta=0$. A reviewer can locate both obligations without rederiving the whole theorem.

### The role of Lyapunov stability

A Lyapunov function assigns a scalar to the state of an evolving system. Its decrease, together with suitable bounds, establishes a specified form of stability. A proof about an iterative construction also has states. The successive approximations are the states. The useful quantity may measure distance, residual error or remaining variation.

**A sufficient interface for convergence.** Let $y^j$ lie in a complete normed space for $j\ge0$. Suppose a sequence of nonnegative real numbers $V_j$ tends to zero and satisfies

$$
\|y^{j+1}-y^j\|+V_{j+1}\le V_j.
$$

Then the sequence converges to a point $y$ with $\|y-y^j\|\le V_j$.

**Proof.** For $p>j$, the triangle inequality bounds $\|y^p-y^j\|$ by the sum of successive increments. Summing the displayed inequalities cancels intermediate values of $V$ and bounds the sum by $V_j-V_p\le V_j$. Since $V_j$ tends to zero, the sequence is Cauchy. Completeness gives the limit. Continuity of the norm gives the asserted bound as $p$ tends to infinity.

For the blueprint’s geometric estimate choose $V_j=2^{1-j}$. Its decrease is exactly $2^{-j}$. If additionally $Ty^j$ tends to $b$ for a continuous map $T$, continuity and uniqueness of limits yield $Ty=b$.

This last calculation is our elementary reformulation of the summability step. The quantity $V_j$ bounds future motion. A decreasing residual alone supplies no such control, as §3 shows. No claim about stability of an equilibrium is needed here.


### Other forms of stability require different evidence

- **Dissipation.** [Willems (1972)](https://homes.esat.kuleuven.be/~sistawww/smc/jwillems/Articles/JournalArticles/1972.1.pdf) relates change in storage to an external supply. For two estimates with internal exchange terms $+s$ and $-s$, addition cancels them only if both refer to the same quantity on the same interval. In a proof by energy estimates, the interface must identify the boundary terms and their signs.
- **Spectral control.** Suppose two nonnegative error bounds satisfy $u_{j+1}\le a v_j$ and $v_{j+1}\le b u_j$ with fixed $a,b\ge0$. Substitution gives $u_{j+2}\le ab u_j$ and $v_{j+2}\le ab v_j$. Both tend to zero if $ab<1$, even if $a>1$. The associated matrix has eigenvalues $\pm\sqrt{ab}$. This elementary calculation illustrates the wider literature on [vector contractions](https://www.math.ubbcluj.ro/~nodeacj/download.php?f=031Szilard.pdf) and [small-gain conditions](https://arxiv.org/abs/0901.1842). A bound on the eigenvalues of each of several changing matrices would require a separate argument about their products.
- **Discrete descent.** For the Collatz map $T$ on positive integers, halve even inputs and send odd inputs to $3n+1$. A proof that each $n>1$ admits a finite $j\ge1$ with $T^j(n)<n$ would prove eventual arrival at 1 by strong induction. The converse follows by choosing a time of arrival at 1. This equivalence leaves the difficult existence claim open. [Tao’s theorem](https://arxiv.org/abs/1909.03562) gives an almost-all result in logarithmic density with a growing bound. Its quantifiers do not supply this universal descent premise.

### The categorical question concerns the laws of composition

Preposterity uses **Kishke** as a working name for the study of guarantees retained when mathematical constructions are combined. **Oogway** concerns the meanings and assumptions retained when statements move between logical systems. These are research questions. Several relevant categorical constructions already exist.

A category describes objects and composable arrows with identities and associative composition. A monoidal product adds a way to place constructions side by side. [Fong and Spivak](https://arxiv.org/abs/1806.08304) describe hypergraph categories, which support shared junctions satisfying explicit algebraic laws. A picture of lemmas with several premises records dependencies. To interpret it as a hypergraph category one must also justify the junction operations and their equations.

A concrete example shows which structure to seek. Represent a perturbation estimate by a pair $(a,b)$ of nonnegative real numbers meaning that an input error $e$ gives an output error at most $ae+b$. A second estimate $(c,d)$ yields

$$
(c,d)\circ(a,b)=(ca,cb+d).
$$

Substitution proves the formula. Ordinary composition of the affine functions proves associativity, and $(1,0)$ is the identity. These estimates form a one-object category. To attach them to proof steps, specify the error measure at each interface. An assignment from a category of proof steps that preserves identities and composition gives a functor into this category. If a direct estimate for the composite is tighter than the estimate obtained by substitution, record that inequality explicitly. Correlated errors can cancel.

[Capucci and Myers](https://arxiv.org/abs/2604.03017) develop a categorical treatment of assume–guarantee reasoning that includes local input-to-state stability for parameterized differential equations. [Censi](https://arxiv.org/abs/1512.08055) treats alternative minimal resource allocations through ordered co-design problems. [Kang and Incer](https://arxiv.org/abs/2612.20266) investigate contract operations in topoi and specify extra hypotheses for separation. These works address different parts of the proposed architecture.

[Vienney’s binomial bimonoids](https://arxiv.org/abs/2308.02094) address symmetric powers under specific algebraic assumptions. Symmetry becomes relevant if permuting interchangeable inputs preserves the construction. A timing-dependent feedback loop or a resource that can be spent only once needs its own laws. For instance, a proof of an inequality can be cited twice, but a single unit of reserve cannot pay two independent charges of one unit each.

The candidate generalization is therefore a **rule for assigning quantitative evidence to a composition**, with a proof of which operations preserve it. An induction or fixed-point argument must justify feedback. A directed cycle in a diagram supplies neither argument.

## 9. Assurance case and objections

An assurance case organizes a claim, the reasoning that supports it and the evidence for that reasoning. A *defeater* is a reason to doubt the claim or an inference. [Murugesan and colleagues, §§5.1–5.4](https://doi.org/10.1017/S1471068424000425) capture the object, property and environment of assurance statements. Their goal-directed logic queries can identify missing support relative to encoded rules. In the mathematical setting, the object can be a complex, the property an exactness estimate and the environment the admissible class of complexes.

| Review item | Entry for the mathematical case |
|---|---|
| Claim | The downstream lemma may use the strong estimate at the specified scale. |
| Argument | Apply the weak-to-strong lemma and instantiate its parameters. |
| Evidence | Blueprint Lemma 1.4.11, its linked declaration and the downstream application. |
| Objection | The downstream application supplies data only at the smaller scale. |
| Resolution condition | Exhibit a valid change of scale, supply the larger-scale data or narrow the claim. |

### Missing evidence and explicit refutation

In [Yulia Kahl’s lecture on answer set programming, slides 49–51](http://pages.suddenlink.net/ykahl/SLIDES/defining_asp.pdf#page=49), a query about $q(a)$ initially has the answer *unknown*. Adding an explicit closed-world rule gives the answer *no*. The examples distinguish default negation, written `not q(a)`, from a conclusion that $q(a)$ is false. [Gelfond and Kahl, chapter 2](https://doi.org/10.1017/CBO9781139342124.003), give the underlying semantics.

That choice matters to an assurance review. A complete submission inventory may justify “the required proof file is absent”. A claim that no proof exists would require a different argument. The completeness of an inventory and the completeness of a mathematical theory are different propositions.

The objection in the table illustrates a possible misuse. It alleges no defect in the Liquid Tensor Experiment. The admissibility conditions of that experiment do not automatically follow from a general statement that approximate solutions exist.

## 10. Independent review

[Hales and colleagues’ account of Flyspeck](https://arxiv.org/abs/1501.02155) documents a proof of the Kepler conjecture using HOL Light and Isabelle. [Assaf and Burel](https://arxiv.org/abs/1507.08720) describe a translation of HOL proofs to Dedukti. These examples distinguish dividing a proof between tools from translating a proof into a second framework. Two tools can share a mistaken formal statement.

A reviewer can reconstruct the intended theorem from the source before seeing the generated declaration. A second check can then examine the exact declaration and its dependencies in the stated toolchain. Record any shared parser, translation or axiom that limits the independence of the checks. A kernel check supplies evidence for derivability relative to those foundations. The source comparison supplies evidence for the choice of theorem.

## Existing standards for a proposed mathematical review practice

Standards can reduce the number of choices reviewers must settle in each case. Their authors must first define which decisions the standard governs and which decisions require mathematical judgment.

| Published source | Scope of the source | Proposed use in proof review |
|---|---|---|
| [ISO/IEC/IEEE 29148:2018](https://www.iso.org/standard/72089.html) | Requirements engineering and associated information | Trace the public claim to its exact formal statement and record changes. |
| [ISO/IEC 13568:2002](https://www.iso.org/standard/21573.html) | Syntax, typing and semantics of the Z specification notation | Give a shared notation a defined meaning and explicit typing rules. |
| [NASA-STD-8739.8B](https://standards.nasa.gov/standard/NASA/NASA-STD-87398) | NASA software assurance, safety and independent verification and validation | Specify the independence and scope of each review. |
| [FAA AC 20-115D](https://www.faa.gov/documentLibrary/media/Advisory_Circular/AC_20-115D.pdf) | Airborne software assurance guidance recognizing the DO-333 formal methods supplement | Identify the assurance objective served by each formal result. |
| [ISO/IEC/IEEE 15026-2:2022](https://www.iso.org/standard/80625.html) | Structure and terminology of assurance cases | Link the mathematical claim to its argument and evidence. |
| [ISO/IEC 17007:2026](https://www.iso.org/standard/17007) | Drafting normative documents suitable for conformity assessment | Write requirements whose satisfaction a reviewer can assess from specified evidence. |

The right-hand column contains proposed adaptations. The cited documents do not certify mathematical papers. This comparison uses the published scopes of the ISO documents and public guidance. A clause-by-clause conformance assessment would require the applicable full texts.

### A review requirement must admit a reasoned refusal

Consider a draft provision for a submission that claims to prove a published theorem.

> The submitter shall identify the source theorem and the checked declaration. For each change to the domain, quantifier order or numerical bound, the submitter shall supply a derivation of the advertised claim from the checked result or state the revised claim.

**Assessment method.** Compare the two statements after expanding the definitions that affect the disputed terms. Record the direction of every required implication. Cite the connecting lemma and its instantiated hypotheses. For an unchanged public claim, an unresolved implication leaves the claim unsupported by the submitted evidence.

**Application.** A submission promising the original scale $k$ but supplying only the $k^2$ conclusion owes an additional argument. A submission that states the $k^2$ result accurately can satisfy this reporting provision. Neither decision alone settles the truth of a stronger theorem.

The [ISO drafting checklist](https://committee.iso.org/files/live/sites/isoorg/files/developing_standards/House%20style%20guide/Checklist%20for%20drafting.pdf) gives practical guidance on the language of requirements. [ISO’s account of standards development](https://www.iso.org/developing-standards.html) describes expert drafting, circulation for comment and voting. A mathematical community could begin with a public proposal, invite reviewers from several proof systems and publish the disposition of objections. An international standard requires the relevant standards process.

A proof assistant can settle a derivation. A community must decide which claim a certificate is entitled to carry, what evidence that claim requires and how another mathematician can challenge the decision.

---

*Review scope.* This is a selective literature review with linked sources at the point of use. It follows references from the aerospace and robotic contracts literature into formal mathematics, stability theory and categorical design. Some arXiv links point to versions of subsequently published work. The diagonal example and the scalar estimates are expository arguments. The comparison with the Liquid Tensor Experiment uses the blueprint and Lean source. We did not rebuild that project.
