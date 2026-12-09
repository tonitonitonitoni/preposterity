# Checker receipts

Run on the MacBook Pro on 1 December 2026. The toolchain is Lean 4.36.0 with Lake 5.0.0, both built from Lean revision 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9. The [dependency record](dependencies.txt) compares every checked-out package against the manifest. The build and replay use the already installed Mathlib objects from that pinned dependency set.

| Check | Retained evidence |
|---|---|
| Public Lake library build | [Build receipt](lake-build.log) |
| Fresh own-source elaboration at trust zero, with warnings as errors | [Lean replay receipt](lean-replay.log) |
| Exact theorem statements and transitive axiom dependencies | [Audit input](Audit.lean), [audit output](audit.log), [axiom names](axioms.txt) |
| Native replay of each new module’s declarations into its imported environment | [Lean replay receipt](lean-replay.log) |
| Empty-environment Lean kernel replay of the exact export | [Target list](targets.txt), export digest and size in the [Lean replay receipt](lean-replay.log) |
| Independent typechecking of the same export by Nanoda 0.4.17 | [Allowlist and checker configuration](nanoda.json), [Nanoda receipt](nanoda.log) |
| Dependency check against Git revisions | [Dependency record](dependencies.txt), [locked manifest](../lake-manifest.json) |

The audit covers 52 public theorems. The only axioms in their transitive dependency closure are propext, Classical.choice and Quot.sound. A source scan also found no placeholder proofs or locally declared axioms. The Göbel residue calculation and the allocation count use kernel reduction through decide +kernel. Nanoda admits only the three named axioms and rejects an export containing any other axiom. Nanoda exited zero after checking 35,368 declarations. Its receipt reports zero typechecker errors and one separate pretty-printer diagnostic about printing axioms.

A Lean4Lean module-mode probe returned an incompatible local object header. The independent check uses Nanoda’s export-format verifier. Native empty-environment replay and Nanoda check the selected closure. A whole replay of every theorem in the dependency libraries would have a larger scope.

The raw proof export is generated under .lake/replay by [replay.sh](../replay.sh). The archive retains its checked digest and the complete list of roots. Run the replay to regenerate the export when required.
