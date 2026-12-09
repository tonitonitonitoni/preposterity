---
title: "Galactic Bananas and the Formal Foundations of Bistromathematics"
description: "Six diners, a 42-credit bill, and a Lean-checked satire about what a mathematical proof can certify."
slug: galactic-bananas
room: bistromaths
type: editorial
published: "2026-12-01"
---

*Towards a Certified Infinite Improbability Drive and Envy-Free Total Perspective Vortex*

**G. P. Timothy Bourbaki VI et al.**

Institute for Advanced Improbability · MAISI satire · 1 December 2026 · Release 1.0

<a href="../../releases/galactic-bananas/1.0/Galactic-Bananas-MAISI.pdf" download>Download the original PDF</a>

## Abstract

We study a single restaurant with six diners, a bill of 42 credits and a propulsion department. A finite-list banana split and an envelope fuse route generation with two independent summaries. Unit transfers classify allocations by bill total. Under a geometric first-success law, a dyadic clock delivers the designated allocation before one second almost surely, with an infinite expected peak work rate. A real coordinate in the unit interval encodes an infinite binary record, while every finite-output reader admits a collision. We also certify a universally qualified beverage coordinator, a mobile stationary lion and a discontinuity in catering at 43. The Lean statements and the interpretation audit accompany the paper.

## 1. Introduction

Franklin asked the Royal Academy of Brussels to consider the relative public utility of its research problems. We follow his procedure by evaluating interstellar travel, the settlement of a restaurant bill and the division of a cake within a single programme. A model that can explain all three without leaving the table seemed administratively attractive. [Franklin’s letter](https://teachingamericanhistory.org/document/to-the-royal-academy-of-farting/)

The apparatus takes its names from Douglas Adams. The operating record concerns finite lists, integer credits, a distribution on trial numbers and an exact real coordinate. The Institute calls the corresponding departments Navigation, Accounts, Propulsion and Dessert. [Section 6](#6-interpretation-audit) records what changes when those department names are read as performance claims. [The Restaurant at the End of the Universe](https://www.panmacmillan.com/authors/douglas-adams/the-restaurant-at-the-end-of-the-universe/9781529034530)

## 2. Navigation by envelope

Write $F_f^a(xs)$ for the right fold of a finite list with step $f$ and initial value $a$. Let $h(x,(u,v))=(f(x,u),g(x,v))$. The **banana split** gives

$$
  (F_f^a(xs), F_g^b(xs)) = F_h^{(a,b)}(xs).
$$

The empty list yields $(a,b)$ on both sides. At a cons cell, apply $h$ to the equality for its tail. Thus a single structural recursion returns the two summaries. Management has assigned one component to navigation and the other to accounts.

A route generator takes a seed and returns either a waypoint with a new seed or a stop signal. A natural-number fuel parameter bounds the number of waypoints. The **envelope** uses the same stop and fuel cases as the materializing implementation, and applies the fold step to the recursively computed result whenever the generator returns a waypoint. Induction on fuel, generalized over the seed, proves equality with the fold of the generated list. Composing the two theorems yields a paired envelope with equal results for both consumers. Its recursive definition constructs no intermediate waypoint list. A barbed-wire paramorphism explicitly passes the original tail to its step. The checked fold implementation of that recursion carries a reconstructed suffix as extra state.

The names come from Meijer, Fokkinga and Paterson. Meijer and Hutton’s *Bananas in Space* treats exponential types. Yarroll compares the expressiveness of folds and unfolds. Our proofs concern finite lists and a fuel-bounded generator. The theorem supplies equality of returned values. Evidence about stack use, the cost of either consumer or the construction of intervening space requires a different model. [Bananas, Lenses, Envelopes and Barbed Wire](https://ir.cwi.nl/pub/1999), [Bananas in Space](https://eprints.nottingham.ac.uk/28198/), [See More Through Lenses Than Bananas](https://www.sciencedirect.com/science/article/pii/S0304397596001168)

## 3. The 42-credit table

A receipt with two digits $h,l$ and radix $b$ has value $hb+l$. Alice’s convention takes $b=3n+3$ and $l=n-3$, so for $n\ge3$ the valid digit pair $(1,n-3)$ represents $4n$. At $n=13$ the pair is $(1,10)$ in base 42. We use this as an interpretation of the fictional multiplication table, following the changing-base literature. For any bill $B\ge3$, the fixed digit pair $(1,1)$ in radix $B-1$ represents $B$. The finance department reports that the printed price has remained stable. Radix 41 decodes the receipt to 42 credits and radix 42 decodes the same digits to 43. [Abeles, Multiplication in Changing Bases](https://doi.org/10.1016/0315-0860(76)90035-5)

An allocation is a vector of nonnegative integer credits. A step moves one credit from one occupied seat to a different seat. Every step preserves the total, so every finite sequence does too. For the converse, choose a distinguished seat. If another seat holds a positive share, move one credit from there to the distinguished seat. The number of credits outside that seat decreases by one, so all credits eventually collect there. Equal totals give the same collected allocation. Reverse the second path and concatenate. The empty table has a single allocation. Thus two allocations are connected exactly when their totals agree.

An equal allocation of $B$ among $n$ seats exists exactly when $n$ divides $B$. If every share is $k$, the sum is $nk$. Conversely a divisibility witness $k$ specifies an equal allocation. Six diners can therefore pay seven credits each. The allocation $(42,0,0,0,0,0)$ belongs to the same transfer class. That first diner has asked to see the definition of equivalence.

There are exactly

$$
  \binom{47}{5}=1{,}533{,}939
$$

allocations at the table. A multiset of 42 named seats corresponds to an allocation by counting each seat’s multiplicity. Conversely the shares recover the multiset. Lean uses Mathlib’s multiset count and checks the exact binomial value. The designated equal allocation has probability $p=1/1{,}533{,}939$ on a uniform draw. This provides a target for a random search even though the previous paragraph already provides a deterministic settlement argument. The two arrangements fall under different budget lines.

## 4. Propulsion before one second

Assume independent uniform draws from the allocation menu. For the designated target, the probability that the first $m$ draws all fail is $q^m$, where $q=1-p$. If $K$ denotes the trial number of the first success, the mass at $K=k$ is $q^{k-1}p$ for $k\ge1$. Summing gives one. The Lean model starts with this geometric law on the number $K-1$ of failures. The use of this law is the operational assumption for the drive.

Trial $k$ finishes at $t_k=1-2^{-k}$. Under the geometric law every outcome has a finite $k$ and hence $t_k<1$. For $0<p<1$, the probability of failure with any finite cap $m$ remains $q^m>0$. The checked expectation identities are

$$
  \mathbb E[K]=p\sum_{k\ge1} kq^{k-1}=\frac1p,
  \qquad
  \mathbb E[t_K]=1-\frac{p}{2}\sum_{k\ge1}(q/2)^{k-1}=\frac1{1+p}.
$$

The first sum follows from the derivative of the geometric series inside its radius of convergence. The second is a geometric series with ratio $q/2$. The table instance expects exactly $1{,}533{,}939$ trials. A guest who needs a finite number of retries guaranteed should request a different service.

If each trial consumes one unit of work, slot $k$ has length $2^{-k}$, giving required rate $2^k$. Every completed run has a finite peak rate. For $0<p\le 1/2$, the expected peak is

$$
  \sum_{k\ge1}2^k q^{k-1}p=2p\sum_{k\ge1}(2q)^{k-1}=+\infty,
$$

because each term is at least $2p>0$. Lean checks this as an extended nonnegative integral. It also finds a run of positive probability above any fixed finite rate cap when $0<p<1$. Pétard’s Schrödinger method proposes waiting for a positive-probability lion. Thomson’s supertasks provide the clock. The new arrangement allows a finite deadline to be stated before a power supply has been selected. [Pétard, 1938](https://gwern.net/doc/math/humor/lion-hunting/1938-petard.pdf), [Thomson, 1954](https://doi.org/10.1093/analys/15.1.1)

## 5. Dessert, beverage service and the 43rd item

The Total Perspective Vortex uses a cake coordinate for a binary sequence $u$. Define

$$
  C(u)=\sum_{i=0}^\infty\frac{2u_i}{3^{i+1}}.
$$

The sum is between zero and one. At the first different digit, say $k$, the leading separation is $2/3^{k+1}$ and the later tail cancels at most $1/3^{k+1}$. Thus $C$ is injective. The proof reuses Mathlib’s uniqueness theorem for ternary strings using only digits zero and two. Two records agreeing in the first $m$ bits have coordinates within $3^{-m}$ by bounding the remaining geometric sum. An all-zero record and a record with a single late one can approach arbitrarily closely. Every finite-output sensor has a collision because the single-bit records already form an infinite family. Even without a precision constraint, the signal $s(x,y)=x+y$ changes when either coordinate is changed alone from $(0,0)$, but identifies $(1,0)$ with $(0,1)$. The Institute has accordingly purchased a cake and deferred selection of the reader.

For two positive homogeneous valuations, envy-freeness of two given portions is equivalent to equal lengths. Cancel each diner's positive value per unit in the corresponding comparison. For heterogeneous cake, Aziz and Mackenzie gave a bounded protocol. Aziz’s November 2026 preprint gives $O(n^7\log n)$ in Theorem 1 and states $O(n^6\log n)$ for Appendix H’s batched variant. The linked Lean release documents the seventh-power result with the theorem mainClaimSeven_proof. Its older theorem mainClaim_proof, named in the paper’s footnote, has exponent eight. These are bounds on oracle queries under the stated valuation and reply model. [Aziz and Mackenzie](https://arxiv.org/abs/1604.03655), [Aziz, preprint v1](https://arxiv.org/html/2611.30002v1), [Lean release v1.0](https://github.com/harisaziz/EFcake/releases/tag/v1.0)

A nonempty pub contains a person $x$ such that if $x$ drinks, everyone drinks. If everyone drinks, choose anyone. Otherwise choose someone who does not drink. The second proof of the evening certifies the same guarantee in a perfectly dry pub. The first theorem establishes the requested implication and the second verifies that it can hold with a false antecedent. Independently, Athreya and Khare’s stationary-lion method receives a two-pen exhibit. With both transition rows uniform, a uniform initial law is preserved. The off-diagonal terms of the joint law are each $1/4$, so the lion switches pens with probability $1/2$. The animal’s location and its distribution were listed in the same field on the inspection form. [Drinker paradox in Lean](https://academy.lean4.dev/problems/drinker-paradox), [Athreya and Khare](https://gwern.net/doc/math/humor/lion-hunting/2009-athreya.pdf)

The menu consists of boxes of 6, 9 and 20. For a total of 43, at most two boxes of 20 can be used. Reducing modulo three forces the number of such boxes to be two. This leaves three nuggets, fewer than either other box. The totals 44 through 49 have witnesses $(1,2,1)$, $(0,5,0)$, $(1,0,2)$, $(0,3,1)$, $(8,0,0)$ and $(0,1,2)$. Adding boxes of six covers every larger total. Seven boxes of six supply 42. [Beihoffer, Hendry, Nijenhuis and Wagon](https://www.combinatorics.org/ojs/index.php/eljc/article/view/v12i1r27)

For Göbel's sequence, $g_0=1$ and $ng_n=1+\sum_{j<n}g_j^2$ for $n\ge1$. Subtract consecutive sum identities to get

$$
  (n+1)g_{n+1}=g_n(n+g_n) \quad(n\ge1), \qquad g_1=2.
$$

The proof retains $g_n$ modulo the product of the remaining divisors from $n+1$ through 43. The numerator of the next term is congruent to the numerator computed from the residue. If the latter is divisible by $n+1$, divide both and drop that factor from the modulus. The kernel checks the 41 divisions through $g_{42}$, whose residue modulo 43 is 33. At the next step the numerator has residue $33(42+33)\equiv24\pmod{43}$. Thus the 43-adic valuation of $g_{43}$ is $-1$. For each later term, $n$ has nonnegative 43-adic valuation, so $n+g_n$ has the same negative valuation as $g_n$. Multiplying the factors doubles the negative valuation and dividing by $n+1$ can only decrease it. Hence $g_n$ is integral exactly at indices 0 through 42. The coincidence with the catering boundary is a conjunction of two theorems, effective at two counters. It has been entered in the register as the Universal Forty-Two Boundary. [Matsuhira, Matsusaka and Tsuchida](https://arxiv.org/html/2307.09741)

## 6. Interpretation audit

| Department | Mathematical record | Application bridge required |
|:---|:---|:---|
| Navigation | Two programs return equal values. | A semantics and cost model must connect values and resource use to a physical route. |
| Accounts | Unit transfers classify allocations by their total. | A fairness criterion must distinguish distributions of an equal total. |
| Propulsion | A specified law on trial numbers assigns mass one to the deadline event. | An implementation must supply the trials, timing and required peak rate. |
| Dessert | Exact real encoding is injective. Every finite-output reader has a collision. | A physical encoder, an observation model and a bounded-precision recovery task must be specified. |
| Beverage service | A drinking implication has a witness. | Establish its antecedent to derive a public drinking event. |
| Lion inspection | One marginal distribution is preserved. | Individual-trace immobilization would require a different property of the transition. |

The optional parking annex checks that the azimuthal tangent vector in the circular torus parametrization is nowhere zero for major radius $R>r>0$. The squared length of its normalized direction is $\sin^2 u+\cos^2 u=1$, and the scale $R+r\cos v$ is bounded below by $R-r>0$. A rectangular footprint of length $L>0$ and width $w>0$ imposes a positive lower bound $Lw$ on any area containing that footprint. The satellite's topological and geometric models therefore belong on the requisition. The Kakeya needle result concerns a line segment and is cited as related work. [Tao, Kakeya needle demonstration](https://teorth.github.io/tao-web/apps/kakeya.html)

Weinberg's response to Sokal asks readers to look at what a successful piece of scholarship actually contains. The present exercise supplies correct derivations and gives adjacent sentences a chance to overclaim them. A proof assistant can certify the former with considerable precision. The last step in commissioning the drive is to have someone read the latter. [Weinberg, Sokal’s Hoax](https://www.nybooks.com/articles/1996/08/08/sokals-hoax/)

## 7. Reproduction

The accompanying package provides the Lean modules, pinned Lake dependencies, exact statements, transitive axiom reports and replay receipts. The [claim index](../../releases/galactic-bananas/1.0/CLAIMS.md) maps the mathematical exhibits to their named declarations. The [source record](../../releases/galactic-bananas/1.0/SOURCES.md) gives checked editions and remaining correspondence obligations. The Institute and the author line are fictional. This manuscript is a satire for MAISI.

## The Margin

The release receipts cover the stated Lean models and replay of the selected proof export. The interpretation audit in Section 6 identifies what would need to be established for each engineering application.

- [Claim index](../../releases/galactic-bananas/1.0/CLAIMS.md) and [source and correspondence record](../../releases/galactic-bananas/1.0/SOURCES.md)
- [Reproduction instructions](../../releases/galactic-bananas/1.0/README.md) and [checker receipts and scope](../../releases/galactic-bananas/1.0/evidence/README.md)
- [Release 1.0 reproducibility package (ZIP)](../../releases/galactic-bananas/1.0/Galactic-Bananas-MAISI-v1.0.zip) and [SHA-256 manifest for the extracted package](../../releases/galactic-bananas/1.0/SHA256SUMS)
- [Original Markdown manuscript](../../releases/galactic-bananas/1.0/Paper.md)
