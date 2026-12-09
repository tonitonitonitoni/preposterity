# Claim index

Lean declarations are in the namespace **GalacticBananas**. The paper gives the conventional derivations. The [exact statement and axiom receipt](evidence/audit.log) exposes the types checked for all 52 public theorems. The [selected export target list](evidence/targets.txt) fixes the scope of the empty-environment replays.

| Exhibit | Lean source and declarations | Scope |
|---|---|---|
| Banana split and envelope | [Recursion.lean](GalacticBananas/Recursion.lean) — banana_split, envelope_fusion, split_envelope | Finite right folds and a fuel-bounded optional route generator. The paired computation returns the same two results. An execution-cost theorem would need an evaluation and cost model. |
| Barbed wire | [Recursion.lean](GalacticBananas/Recursion.lean) — barbed_wire_state | The fold implements list paramorphism by tracking the original suffix. |
| Alice and the receipt | [Bills.lean](GalacticBananas/Bills.lean) — alice_table, receipt_11, receipt_digits_alone_ambiguous | Digit validity, arithmetic decoding and a 42/43 collision when the radix is omitted. |
| Nonnegative bill allocations | [Bills.lean](GalacticBananas/Bills.lean) — transfer_total, bill_reachability, equal_bill_iff, same_bill_different_shares | Existence of a finite path of unit transfers, including valid intermediates. The relation contains the empty path. Equality of shares uses natural-number divisibility. |
| The six-seat menu | [Restaurant.lean](GalacticBananas/Restaurant.lean) — allocation_count, table_count, table_can_settle, table_success_eq | Multiplicities give a bijection between seat multisets and bill allocations. The count is 1,533,939. Every menu allocation can reach the seven-each allocation. The reciprocal is the success parameter for a uniform draw. |
| McNugget 43 | [Exhibits.lean](GalacticBananas/Exhibits.lean) — nuggets_42, nuggets_frobenius_43 | Exactly the stipulated package sizes 6, 9 and 20. The theorem proves 43 is impossible and every greater number is attainable. |
| Drinker paradox | [Exhibits.lean](GalacticBananas/Exhibits.lean) — drinker, dry_pub | Nonempty type, arbitrary predicate, classical proof. A one-person dry pub verifies the implication and falsifies universal drinking. |
| Stationary lion | [Exhibits.lean](GalacticBananas/Exhibits.lean) — lion_probability_model, lion_stationary, lion_moves_with_probability_half | Rational normalized initial mass and transition rows. The joint law preserves the one-step marginal and gives off-diagonal probability one half. |
| Probabilistic Zeno drive | [Zeno.lean](GalacticBananas/Zeno.lean) — zeno_deadline, zeno_failure_probability, zeno_expected_trials, zeno_expected_arrival, zeno_rate_cap_can_fail, zeno_infinite_expected_peak | Mathlib geometric measure on failures before the first success. The deadline has probability one for positive success parameter. Finite trial and rate caps can fail when the parameter is strictly between zero and one. Expected peak is infinite for the positive half-or-less range. |
| Table drive | [Restaurant.lean](GalacticBananas/Restaurant.lean) — table_drive | The counted menu supplies the geometric parameter. The formal conclusion joins the deadline, expected trials and infinite extended peak expectation. The usual independent-draw derivation of the geometric law is given in prose. |
| Fairy-cake observability | [Cake.lean](GalacticBananas/Cake.lean) — cake_range, cake_injective, cake_prefix_bound, cake_arbitrarily_close, finite_sensor_collision, additive_observation | Exact ternary encoding of all infinite binary streams. The finite-output obstruction applies to every finite readout type, hence also to a finite bit budget. Influence in both coordinates allows a collision. |
| Homogeneous dessert | [Cake.lean](GalacticBananas/Cake.lean) — homogeneous_envy_free_iff | Two given shares, each diner’s own positive constant valuation per unit. The proposition relates envy to equal lengths. The heterogeneous protocol is external related work. |
| Göbel 42 and the joint boundary | [Gobel.lean](GalacticBananas/Gobel.lean) — gobel_sum_recurrence, gobel_valuation_at_43, gobel_integral_iff. [Restaurant.lean](GalacticBananas/Restaurant.lean) — forty_two_boundary | Sum recurrence correspondence, complete integrality iff and a checked conjunction with the McNugget boundary. The modular calculation uses kernel reduction. The proof beyond 43 is a valuation induction over every later index. |
| Parking annex | [Parking.lean](GalacticBananas/Parking.lean) — azimuth_unit_length, torus_azimuth_nonzero, positive_width_floor | Explicit azimuthal column for the circular torus formula and a conditional footprint-area lower bound. The analytic derivative calculation is explained in prose, as is the geometric meaning of the lower-bound premise. |

## Reused theorem dependencies

The package builds against the exact [Lake manifest](lake-manifest.json). Each module declares its direct imports at the top. The proof export follows the selected theorem statements and their proof terms into the transitive dependency closure, including private proof helpers. The native and external replay commands check that closure. The following dependencies give the most useful source entry points.

| Result | Named Lean dependencies |
|---|---|
| Allocation count | Multiset.toFinsupp, Finsupp.equivFunOnFinite, Finsupp.card_toMultiset, Sym.card_sym_fin_eq_multichoose and Nat.multichoose_eq |
| Verified deadline and tails | ProbabilityTheory.geometricMeasure_singleton, ProbabilityTheory.hasSum_one_geometricMeasure, MeasureTheory.measure_iUnion |
| Expected trial count and time | ProbabilityTheory.integral_geometricMeasure, hasSum_choose_mul_geometric_of_norm_lt_one and hasSum_geometric_of_lt_one |
| Infinite expected peak | MeasureTheory.lintegral_countable', ENNReal.ofReal_mul and comparison with a positive constant extended-real series |
| Cantor encoder and resolution | Real.ofDigits, ofDigits_zero_two_sequence_unique, Real.abs_ofDigits_sub_ofDigits_le and Finite.of_injective |
| Göbel valuation propagation | Nat.ModEq.mul_left_cancel', padicValRat.add_eq_of_lt, padicValRat.mul and padicValRat.div |
| Azimuth | Real.sin_sq_add_cos_sq and Real.neg_one_le_cos |

The checked allocation state and the fairy-cake domain are mathematical representations. The application claims would require a physical representation and measurement model. The [source record](SOURCES.md) identifies optional historical candidates that remain outside the replay.
