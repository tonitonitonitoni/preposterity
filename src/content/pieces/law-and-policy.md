---
title: "Formal specification in law and policy"
description: "A fictional benefit scheme shows how to distinguish a calculation, a duty and the power to change a decision."
slug: law-and-policy
room: reading-room
type: editorial
published: "2026-12-22"
---

<div class="turtle-edition" aria-hidden="true"></div>

Two applicants report the same income. One has received a hardship determination. The other has asked for one and is waiting for a decision. Should a benefits calculator return the same answer for both?

Our fictional scheme sets an income limit and allows a designated official to grant an exception. A programmer who records only whether the applicant has an exception will put a pending application in the same category as a refusal. The amount payable today might be identical. The next action for the agency could be quite different.

## Who can change a decision?

[Wesley Newcomb Hohfeld](https://doi.org/10.2307/785533) distinguished four pairs of legal positions in 1913. Each pair describes one relationship from the perspectives of two parties. The examples below assume that the fictional scheme expressly provides for each rule.

- **Claim-right and duty.** The applicant has a claim to written reasons for a refusal. The agency owes the applicant a duty to supply them.
- **Liberty and no-right.** The applicant may seek advice. The agency has no claim that the applicant refrain from doing so. Whether the agency must pay for advice is a separate question.
- **Power and liability.** A designated official can grant a hardship exception. The applicant’s legal position can change through that decision. Hohfeld’s *liability* here means susceptibility to that change.
- **Immunity and disability.** A clerk cannot revoke a granted exception. The applicant has immunity from that particular action by the clerk. The clerk’s *disability* is the absence of that power.

Suppose an applicant appeals a refusal. Filing starts a clock for the agency to respond. A review officer can reverse the refusal. Recording only that an appeal occurred leaves a reviewer unable to tell whether the agency met its deadline or whether the applicant’s entitlement changed.

## Calculations and exceptions

[Catala](https://doi.org/10.1145/3473582), developed by Merigoux, Chataing and Protzenko, lets authors place legislative prose beside executable rules. Defaults and exceptions follow the organisation of the source text. In our scheme the general calculation uses income. A valid hardship decision changes which rule applies.

A useful test puts the income exactly at the limit. Does the provision say “below” or “at or below”? Repeat the calculation just above the limit with a granted exception, a refusal and an application awaiting a decision. If the text leaves the handling of pending cases open, document that question before assigning a result.

[Read the Catala paper](https://arxiv.org/abs/2103.03198)

## Authority, duties and changes over time

[FLINT](https://ceur-ws.org/Vol-3526/paper-03.pdf) links an interpretation to the provisions from which it was drawn. An analyst can record who performs an act, which conditions permit it and what changes as a result. [eFLINT](https://doi.org/10.1145/3425898.3426958) provides an executable language for reasoning about such changes and violations of duties.

Try the same decision twice, first by the designated official and then by the clerk. Both might have access to the same button. Only one has the power to grant the exception under our rule. The test exposes a model that confuses access to a computer with authority to change an entitlement.

## Exchanging and reviewing rules

[LegalRuleML](https://www.oasis-open.org/standard/legalruleml-core-specification-version-1-0-oasis-standard/) is an OASIS standard for representing and exchanging legal rules. A receiving system may need the source provision, its jurisdiction and period of application, and the priority of an exception when rules conflict. For the hardship example, preserve the dates of application and decision so that a reviewer can examine which edition applies.

A proof assistant such as Lean can check consequences of an encoded interpretation. To assess the interpretation itself, a reviewer needs the governing text, the facts relied on and a record of contested choices. A person challenging the decision should be able to locate the rule that produced it and identify which fact or interpretation would change the outcome.

The scheme is fictional. The examples illustrate modelling choices and describe no jurisdiction’s benefit rules.

## Related reading

- [From natural language to formal specifications](/preposterity/read/natural-language-formal-specifications/) considers how examples expose different readings of the same sentence.
- [New Birds, Old Watchers](/preposterity/read/new-birds-old-watchers/) follows a flight controller from its written requirements to the evidence available in flight.
