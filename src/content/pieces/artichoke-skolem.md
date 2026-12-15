---
title: "Artichoke Laboratory: Skolem and positivity"
description: "A source-pinned reconstruction of two externally checked Lean targets: 17 claim components, 67 declaration candidates and the remaining reuse obligations."
slug: artichoke-skolem
room: bistromaths
type: case-study
published: "2026-12-14"
---

*Laboratory notebook · First pass*

The question: can a machine-checked proof archive become navigable mathematical knowledge rather than a pile of opaque identifiers? We applied the existing Artichoke declaration projection to the two official published Lean statement files. The extraction ran on exact downloaded bytes. The external proof evidence is from Andrew Sutherland’s [independent verification report](https://math.mit.edu/~drew/alpoge-anon-claude/project-03/index.html); we did not independently replay the proof closures.

## Results at a glance

| Evidence | Result |
| --- | --- |
| Source documents | 2 pinned Lean statement files |
| Artichoke declaration candidates | 67 (28 + 39) |
| Top-level claim components | 17 (7 + 10) |
| Separate externally verified targets | 2 |
| Textually identical definition bodies across namespaces | 7 |
| New native Lean or PVS replays here | 0 |
| New modules admitted to the library | 0 |

The statement files end in `sorry`. The separate solution modules, not those stubs, were accepted by the external checkers. All 17 components occur in the checked conjunctions; they have not been extracted into 17 independently replayed proof modules. The checked dependency closures use Lean 4.34.1 with Mathlib `d13f23b7`. The reported axioms are `propext`, `Classical.choice` and `Quot.sound`.

## Claim-by-claim reconstruction

Each row identifies a declaration in an official statement file, the intended scope and the associated source lines. **External** means the corresponding conjunction is covered by Sutherland’s successful comparison and checker results; it does not mean we rechecked it locally.

### [SkolemProblem.lean](https://math.mit.edu/~drew/alpoge-anon-claude/project-03/logs/SkolemProblem.lean)

[External evidence](https://math.mit.edu/~drew/alpoge-anon-claude/project-03/index.html#SkolemProblemProved) · target `w106464.w765667` · 3,109 project modules in the reported closure.

| Claim | Reconstructed scope | Lines | Evidence |
| --- | --- | --- | --- |
| `SkolemDecidable` | Decidability of existence of a zero in an integer linear recurrence represented by coefficient and initial-value lists. The list representation uses zero padding for initial values. | 33–34 | External |
| `SkolemZeroSet` | A computable description of all zero indices as a finite list and a list of periodic tails. The precise modular relation is defined in the source. | 35–46 | External |
| `skolemBound_explicit` | For bounded integer coefficient and initial-value arrays, if a recurrence has a zero, at least one zero index is no larger than the explicit bound. | 102–107 | External |
| `computable_skolemExplicit` | The explicit zero-index bound is a computable function of order and magnitude bound. Computable does not mean feasible. | 108–113 | External |
| `positivityDecision` | A computable nonnegativity decision procedure for simple recurrences only: equal list lengths, separable characteristic polynomial, and nonzero constant coefficient. | 156–165 | External |
| `skolemZerosPeriodic_explicit` | For bounded integer recurrence inputs the eventual zero-membership predicate is periodic, beyond the specified explicit cutoff and with the stated positive period. | 114–123 | External |
| `positivity_explicit` | For simple recurrences with bounded coefficients and initials, an explicit threshold bounds eventual nonnegativity if it holds, and nonnegativity through that threshold suffices for all-time nonnegativity. | 168–171 | External |

### [SkolemPositivity.lean](https://math.mit.edu/~drew/alpoge-anon-claude/project-03/logs/SkolemPositivity.lean)

[External evidence](https://math.mit.edu/~drew/alpoge-anon-claude/project-03/index.html#SkolemPositivityProved) · target `w888854.w765667` · 2,869 project modules in the reported closure.

| Claim | Reconstructed scope | Lines | Evidence |
| --- | --- | --- | --- |
| `ClassFormExists` | Each residue subsequence of a bounded-coefficient recurrence with nonzero characteristic constant coefficient has an exponential-polynomial representation with distinct nonzero roots and nonzero polynomial factors. | 116–119 | External |
| `ClassFormCount` | For every such representation, the total polynomial multiplicity count is bounded by the recurrence order. | 120–124 | External |
| `SignThresholdEffective` | A computable threshold gives agreement of the signs of the values and dominant-modulus part in nonempty residue representations (strictly positive product beyond the threshold). | 131–132 | External |
| `PositivityStableOrOscillating` | Effective sign dichotomy plus all-time and ultimate nonnegativity decisions when each nonempty residue representation meets the source-defined stable-or-oscillating condition. | 155–159 | External |
| `PositivityTame` | Analogous dichotomy and decisions for the source-defined tame class; it includes bounded dominant multiplicity cases and excludes a specified critical class at multiplicity six. | 164–168 | External |
| `PositivitySimpleDominant` | All-time and ultimate nonnegativity decisions for recurrence lists whose nonempty residue representations have dominant polynomial degree zero. | 160–163 | External |
| `PositivityOrderFive` | Computable all-time and ultimate nonnegativity decisions for recurrence order at most five, with equal list lengths and nonzero characteristic constant coefficient. | 169–184 | External |
| `simpleListDominant` | Simple-list hypotheses imply valid recurrence-list hypotheses and dominant polynomial degree zero across the relevant residue representations. | 185–188 | External |
| `positivitySimple` | Computable decision of all-time nonnegativity for simple recurrence lists, with the source-specific separability and nonzero characteristic constant assumptions. | 189–192 | External |
| `ultimatePositivitySimple` | Computable decision of eventual permanent nonnegativity for the same simple recurrence-list class. | 193–200 | External |

## Reuse and reconstruction

Seven definitions have identical textual bodies after accounting for the separate outer namespaces: `IsLinearRecurrence`, `IsSimpleList`, `listRecurrence`, `recurrenceCharPoly`, `recurrenceStep`, `skolemPeriod` and `torsionBound`. This nominates candidates for deduplication; it is not a proof of equivalence or a claim that these constructions are new to mathematics.

A rational autonomous linear system has scalar outputs that obey linear recurrences by Cayley–Hamilton. An exact positive denominator rescaling preserves zero and sign predicates. Applying the published Skolem or positivity propositions to a specific system requires its own formal representation bridge. Computable bounds need not be practical bounds, and the positivity results have class restrictions.

Two original Lean adapter candidates give each component a readable consumer name. They require the external project-03 environment. Their projection paths were checked textually against the conjunctions, **not checked by Lean**.

- [SkolemZeroAdapters.lean](../../artichoke/SkolemZeroAdapters.lean) — seven projections.
- [SkolemPositivityAdapters.lean](../../artichoke/SkolemPositivityAdapters.lean) — ten projections.

## The Margin

- [Machine-readable claim inventory and evidence](../../artichoke/skolem.json).
- [Independent verification and exact source archives](https://math.mit.edu/~drew/alpoge-anon-claude/index.html).
- [External axiom log](https://math.mit.edu/~drew/alpoge-anon-claude/project-03/logs/axioms.log).
- Artichoke’s existing lexical `project()` function ran unchanged against the source text; full intake/admission, transitive dependency minimization and native checking were not performed.
- Existing intake rejected the MIT source identity. Our lookup found no Skolem result and reported an index freshness issue. Neither outcome establishes novelty.
- No physical-system guarantee follows from these results without a system-specific contract and correspondence evidence.

[Companion exhibit: The Donut](../artichoke-donut/).
