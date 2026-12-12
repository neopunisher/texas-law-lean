# Paxton v. City of Austin and Austin Transit Partnership

- Court: Supreme Court of Texas
- Docket: 24-1078
- Decided: 22 May 2026
- CourtListener cluster: 10863324
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

The City of Austin and Austin Transit Partnership sought declarations under the
Expedited Declaratory Judgment Act that ATP may issue bonds. The Attorney
General filed a plea to the jurisdiction: neither is an "issuer" under the Act.
At ATP's suggestion the trial court took the plea under advisement, expressly
made no ruling, and called the case to trial. The State noticed an
interlocutory appeal, arguing the plea was implicitly denied. The Fifteenth
Court of Appeals dismissed for want of an appealable order.

## What the court held

With no order there is no appeal, and the court of appeals was right; the
petition is treated as one for mandamus, and the trial court is directed to
rule. The City and ATP also argued that the "issuer" point is really a merits
argument, so no interlocutory appeal should lie at all; the court rejected
that, "not because the State is right" about its argument being jurisdictional
(it expressed no view) "but because the State’s position is that its argument is
a jurisdictional one."

> "And the government may not appeal from an interlocutory order that does not exist."

## Formalization notes

- Governing date: the notice of appeal on the morning of trial; the opinion
  gives no dates, 2024 assumed (court of appeals decision 2024).
- `outcome := .notRuled`: the trial court said it had not ruled, expressly or
  implicitly.
- The State's plea (the court lacks jurisdiction under the Act because neither
  entity is an "issuer") is not immunity, justiciability, exhaustion or a
  missed prerequisite, so it is recorded as `otherJurisdictional`.
- The second claim is hypothetical: had the plea been denied. The court's
  answer to the City and ATP is that the State could then appeal.

## Analysis

The second claim failed at first: the block counted only listed grounds, so a
denied plea on the "issuer" point was computed as not appealable. The block now
has `otherJurisdictional`, written with this opinion in mind, so the claim
checks that the case records the plea correctly more than it tests the block.

*Loutzenhiser* (2004, cluster 2343401) said the court of appeals had no
interlocutory jurisdiction to affirm a ruling on a notice requirement held not
jurisdictional; the block still follows that for missed conditions.

Not legal advice.
