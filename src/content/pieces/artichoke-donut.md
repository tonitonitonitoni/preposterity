---
title: "Artichoke Laboratory: The Donut"
description: "A source-pinned nonlinear-control reconstruction with four exact symbolic identity checks and clearly delimited native proof obligations."
slug: artichoke-donut
room: bistromaths
type: case-study
published: "2026-12-14"
---

*Laboratory notebook · First pass*

Miroslav Krstić, *Donut-Drift Stabilization: A Benchmark in Nonlinear Control of High-Sideslip Driving*, [arXiv:2612.02389v1](https://arxiv.org/abs/2612.02389v1). Public [PDF](https://arxiv.org/pdf/2612.02389); downloaded bytes SHA-256 `d4205abba1d340a0fafc2678937b61e5b109588fcdc74cbfcb80ba6e5c0ae844`; internal version marking v1, 16 pages.

**Evidence:** exact existing Artichoke textual candidate parser executed on a pinned PDF in a scratch environment, followed by human-readable reconstruction and four independent symbolic checks. No native Lean/PVS replay, no canonical admission, and no assertion of global theorem correctness or library uniqueness. The existing live intake declined the registration request. The experiments below do not represent an accepted HyperAudrey import.

## Extraction accounting

The retained Artichoke parser source SHA-256 is `87f7cd40974143c007ba710b20d02522723412aefef2ce89ec6baf55c3b817b2`. Its unmodified `project(text, 'pdf')` was invoked using the configured PDF preprocessing mode (pdftotext 25.03.0, -layout). That mode finds four labeled candidates: Assumptions 1 and 2, Theorem 1, Proposition 3. The layout produces column bleed and can truncate formulas; two candidates are explicitly truncated, and it misses Propositions 1, 2, 4. The same parser invoked on default reading-order PDF text found all seven labeled items below, but Theorem 1 remains marked truncated and some formula blocks are interrupted by blank lines. These are structural leads, NOT seven established mathematical claims. The paper was independently consulted to recover the omitted statements, formulas and scope. No extraction text is redistributed here.

## Claim-by-claim results

| Claim / source locator | Scope and assessment | Evidence |
|---|---|---|
| Assumption 1, §III | Yaw inertia equals the mass multiplied by the front and rear axle lever arms. Provides a structural cancellation in the sway equation at the chosen rear-axle reference point. Applicability depends on the actual inertia; it is not a general vehicle property. | explicit source assumption |
| Assumption 2, §III | Stiff, gripping front tires; front lateral-force feasibility remains an input constraint. The rear tires may slide. | explicit source assumption |
| Proposition 1, §IV, (11)–(18) | Equilibria at R>0 and 0<β<π/2, using the stated drift model; separate rear-drift and front-grip conditions (16) and (17). Direct symbolic substitution of the defined trim into (11a–e) produces five zero derivatives. The converse, tire feasibility, robustness and physical validity were not independently checked. | bounded symbolic check passed |
| Theorem 1, §VI-B, (42)–(43), Appendix B | Local exponential stabilization of the ideal five-state error model when the stated equilibrium conditions hold, including strict (16). The energy of the first four transformed errors has an exact derivative cancellation (57a–d), (58)–(59); the fifth-state argument is separately developed via (60)–(75). | four-state cancellation passed; full theorem native replay and the fifth-state/region/input-law obligations remain open |
| Proposition 2, §VII-A, (54)–(55), Appendix C | LQR gives local exponential stability, under strict (16) and the controllability condition (78). The Riccati equation/feedback scaling and Hurwitz Jacobian are the remainder of the proof. | source argument identified; no independently checked full statement |
| Proposition 3, Appendix C, (50),(76) | The open-loop characteristic polynomial factors into the yaw, position and speed blocks. The source relates speed-error stability to sin β relative to L/R. | symbolic characteristic polynomial factorization passed; no dynamical stability theorem independently replayed |
| Proposition 4, Appendix C, (50),(78) | A nonzero explicit expression (78) implies controllability, because a 5×5 minor of [B,AB,A²B] equals that expression times a nonzero factor. The paper also supplies sufficient geometric conditions. | symbolic determinant reconstruction passed; sufficient-condition inequality and rank-to-controllability bridge not independently native checked |
| Simulation comparison, §VII-B, Figures 6–8 | Different controls exhibit different finite-trajectory behavior on selected initial conditions. For Figure 8: backstepping 8.3 s (166 evaluations), NMPC 9.6 s (192 evaluations); 0.03 ms versus 39 ms mean evaluation time on the same computer. The 1300 ratio is per-step, whereas the roughly 2200 laps expresses a total computation-time equivalence under the specified R, friction, sample period and solver. Some gains are tuned to the chosen start. The source itself disclaims a general guarantee outside feasible input ranges. | paper-reported; arithmetic consistency checked, no rerun of simulations/hardware benchmark |

The local restriction in Appendix B is substantive: the weighted fifth-state inequality requires rho≥R/2; a sufficiently small normalized state ball is chosen so this holds. The bound is a local invariant neighborhood, not a global envelope. Equation (71) depends on feasible friction-circle inversion, and §VIII explicitly distinguishes input saturation behavior from the theorem. An actual robot needs measured inertia, tire behavior, actuator and sensor effects, uncertainty and validated bounds—not just the analytical result.

## Reusable contracts

These are candidates for future checked reuse; uniqueness against the current library has not been established.

- **Inner four-state energy cancellation.** Given the transformed target dynamics and geometric relation (25b), the skew rotation and the two energy cross terms cancel exactly. The negative sum of four quadratic terms follows for positive gains and radius. Scope: no claim that any feedback law produces those dynamics. Generalize to weighted strict-feedback interconnections.
- **Equilibrium substitution.** Under the exact (11)–(15) model, the parametric trim is an equilibrium. Scope: rear/front tire feasibility and sign/uniqueness are independent obligations.
- **Characteristic polynomial split.** For the specified block triangular A, the characteristic polynomial is the product of a scalar yaw factor and two quadratics. Generalize to block-triangular dynamical Jacobians.
- **Controllability witness.** For the given A and B, the determinant of the selected five-column controllability matrix has the stated factorization (78), conditional on nonzero denominators and sin²+cos²=1. Generalize to rank witnesses for structured linear systems.
- **Conditional input feasibility and local robust transfer.** Invert the coupled actuator relations only inside the admissible friction region; connect to constrained-input design and a robust invariant sublevel set. This is an unverified candidate, not a consequence already extracted into the proof library.

## The Margin: Reproduction

[check_identities.py](../../artichoke/check_identities.py) (run with `python check_identities.py`, SymPy 1.14.0) independently reconstructed the arithmetic transcriptions of the source's equations. The script executed successfully with four zero-residual results ([symbolic-check.json](../../artichoke/symbolic-check.json)); symbolic normalization is not native kernel verification. [DonutEnergyCandidate.lean](../../artichoke/DonutEnergyCandidate.lean) is an original **uncompiled** Lean candidate reproducing the exact inner energy identity with explicit nonzero denominators, not the paper's full theorem.

The reported timing ratio is arithmetically consistent: 39/0.03=1300. With radius 7 m, friction coefficient 0.9, g≈9.81 m/s², and 50 ms sampling, the reported 7.45 s total NMPC compute time corresponds to approximately 2219 computed laps at 0.03 ms/evaluation. This check uses only reported rounded inputs and does not establish implementation performance.

**Next native check:** apply the project's existing pinned Mathlib/PVS route to the candidate. Once accepted, reconstruct all missing hypotheses and target dynamics in the actual vehicle model, obtain a native receipt, and test reuse by an independent consumer. No claim that this has happened yet.

[Machine-readable claim report](../../artichoke/donut.json).

[Companion exhibit: Skolem and positivity](../artichoke-skolem/).
