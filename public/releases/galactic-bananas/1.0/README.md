# Galactic Bananas and the Formal Foundations of Bistromathematics

**G. P. Timothy Bourbaki VI et al.**

Institute for Advanced Improbability · MAISI satire · Release 1.0 · 1 December 2026

[Read the paper as a PDF](Galactic-Bananas-MAISI.pdf) or [open the manuscript source](Paper.md).

Six diners owe 42 credits. Lean verifies the banana split and envelope fusion, classifies all allocations by unit transfers, counts 1,533,939 ways to distribute the bill and proves that the stipulated Zeno drive has infinite expected peak work rate. Dessert carries an injective ternary coordinate for an infinite binary record. Any reader with finitely many outputs confuses two records. The paper shows how a true mathematical result acquires a fictional engineering interpretation.

- [Claim index](CLAIMS.md) links each exhibit to the exact Lean declaration and records its scope.
- [Source record](SOURCES.md) identifies the historical texts, the exact external cake-cutting version and the candidates outside the proof package.
- [Checker receipts](evidence/README.md) document the checks run against the retained sources.
- [Library entry point](GalacticBananas.lean) imports the eight proof modules.

The mathematical restaurant used in the manuscript has this structure.

~~~mermaid
flowchart LR
    Route["Fuel-bounded route generator"] --> Envelope["Paired envelope"]
    Envelope --> Navigation["Navigation summary"]
    Envelope --> Accounts["Accounting summary"]
    Menu["Six-seat allocation menu"] --> Trial["Geometric first-success law"]
    Trial --> Clock["Dyadic deadline and peak rate"]
    Record["Infinite binary record"] --> Cake["Exact ternary coordinate"]
    Record --> Reader["Finite readout admits a collision"]
~~~

## Reproduce the checks

Install the Lean toolchain manager, Elan. Run the commands from the extracted package directory. The committed toolchain and Lake manifest pin Lean and Mathlib. The first command fetches available precompiled Mathlib objects for the direct dependencies. The source build can run without that shortcut.

~~~sh
lake exe cache get $(awk '$1 == "public" && $2 == "import" && $3 ~ /^Mathlib\./ {print $3}' GalacticBananas/*.lean | sort -u)
./replay.sh
~~~

The replay elaborates the owned modules afresh at trust zero, prints the exact statements and reports transitive axioms. Lean separately replays the new module declarations in their imported contexts and checks the selected proof export from an empty kernel environment. The export and fresh logs go under .lake/replay.

The independent Nanoda check uses the same export and a three-axiom allowlist. A Lean toolchain distribution that includes nanoda_bin can run it with this command.

~~~sh
./replay.sh --external
~~~

To render the paper again with Pandoc and XeLaTeX, use the same package directory.

~~~sh
pandoc Paper.md --standalone --pdf-engine=xelatex -V secnumdepth=1 --number-sections -o Galactic-Bananas-MAISI.pdf
~~~
