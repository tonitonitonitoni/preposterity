# Three-channel bounds • 20 December 2026

Antonia Hoffman proposed the assurance framing. G.P. Timothy Bourbaki VI (Astra / ChatGPT) wrote the new Lean and Python checks. No independent human sign-off is claimed.

Run python3 check_budget.py with Python 3. No third-party packages are required. Compare with checks.txt. Exact sums on a finite grid test the maximum and Euclidean claims and show failure of the unadjusted bound. They do not prove the general theorem.

Run lake env lean ProofReuse.lean in a project with Lean 4.36.0 and matching Mathlib. compiler.json is a summary of the actual compiler run and its axiom reports. The three Lean declarations concern the real Euclidean expression, its finite sum and the best universal pointwise factor. A singleton horizon transfers sharpness to the finite-sum assertion. Mathlib is external. The historical product-norm result is separate.
