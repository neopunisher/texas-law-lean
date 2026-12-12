# State v. Credit Bureau of Laredo, Inc.

- Court: Supreme Court of Texas
- Decided: 5 November 1975 (530 S.W.2d 288)
- CourtListener cluster: 2376388
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

The State and Credit Bureau of Laredo agreed to an injunction against deceptive
collection notices in April 1972. Believing the revised forms still violated it,
the State petitioned on 8 March 1973 for civil penalties under art. 5069,
§ 10.08(c). The defendants answered and asked for a jury. The trial court denied
the jury, found seven violations and assessed $35,000. The court of civil
appeals reversed and remanded for a jury trial.

## What the court decided

The suit is one for civil penalties, not contempt; art. I § 15 (and art. V § 10)
give a right to a jury. Affirmed.

> "In our opinion the Bill of Rights Article preserved the right to a trial by jury in a suit for the collection of civil penalties."

Results checked:

1. Art. I § 15 preserves a jury in this suit.
2. The judge could not decide the violations over the jury demand.
3. Rejected: the trial court's denial of a jury.

## Formalization notes

- Governing date: the petition for penalties, 8 March 1973.
- `Proceeding.civilPenaltySuit`: the statute says a violator "shall forfeit and
  pay to the State a civil penalty"; the State petitioned for penalties.
- `juryDemandedAndNotWaived := true`: the defendants requested a jury.
- `evidenceConflicts := true`: assumed. The opinion does not summarize the
  defendants' evidence; liability was contested and the court held they were
  entitled to have a jury decide "whether it committed the violations".
- The art. V § 10 holding and the holding on "knowingly" are not computed by
  this block and are not claimed.
- Not legal advice.
