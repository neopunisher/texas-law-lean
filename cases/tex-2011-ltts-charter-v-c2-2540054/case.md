# LTTS Charter School, Inc. v. C2 Construction, Inc.

- Court: Supreme Court of Texas
- Docket: 09-0794 (342 S.W.3d 73)
- Decided: 17 June 2011
- CourtListener cluster: 2540054
- Related clusters: 3008288 (the same majority opinion), 2829349 (Guzman, J.,
  dissenting)
- Block: `TxLaw.Rules.CP.AppellateJurisdiction` (CPRC § 51.014(a)(8))

## Facts (from the opinion)

LTTS, doing business as Universal Academy, is an open-enrollment charter school
that hired C2 to build school facilities. C2 sued for breach of contract; the
school filed a plea to the jurisdiction claiming immunity from suit. The trial
court denied it and the school took an interlocutory appeal under
§ 51.014(a)(8). The court of appeals dismissed, holding the school is not a
"governmental unit".

## What the court decided

An open-enrollment charter school is a governmental unit under CPRC
§ 101.001(3)(D), so the court of appeals had jurisdiction. Reversed and
remanded; whether the school is immune was not decided. The Court could decide
the court of appeals' jurisdiction whether or not it had jurisdiction over the
substance of the appeal.

> Accordingly, because Universal Academy is a "governmental unit" under the
> Tort Claims Act, the court of appeals had jurisdiction to hear Universal
> Academy's interlocutory appeal under Section 51.014(a)(8).

Results checked:

1. The denial of the school's plea was appealable under § 51.014(a)(8).
2. Rejected: the court of appeals' holding that no appeal lay.

## Formalization notes

- The signing and filing days are not stated; stand-ins (2008 and 2007) are
  used.
- The movant is `openEnrollmentCharterSchool`. The block's rule that such a
  school is a governmental unit cites this very case, so these claims are a
  regression test of the block, not an independent check of the reading of
  § 101.001(3)(D), which no block computes from a school's attributes.
- `governmentalImmunity` records what the plea argued, not whether the school is
  immune.
- Not legal advice.
