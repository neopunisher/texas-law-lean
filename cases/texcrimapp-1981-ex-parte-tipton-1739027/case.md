# Ex parte Tipton

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 10 June 1981 (617 S.W.2d 262)
- CourtListener cluster: 1739027
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Tipton, incarcerated in the Department of Corrections, filed an original
art. 11.07 application alleging that the indictment under which he was
convicted was void. It alleged possession of a controlled substance in Penalty
Group 2, "Hashish". No such substance is listed in that group, and the
indictment did not say why hashish was a controlled substance.

## What the court held

The indictment did not allege an offense; it was void and open to collateral
attack. Indictment dismissed, petitioner released from restraint under it.

> "The instant indictment, therefore, does not allege an offense against the State, is void and subject to collateral attack."

McCormick, J., dissented: in his view the pleading was not fundamentally
defective.

## Formalization notes

- `ground := .jurisdiction` is the complaint as pleaded (the indictment is
  void). Under the law of 1981 a fundamentally defective indictment gave no
  jurisdiction. For an indictment presented from 1 December 1985, art. 1.14(b)
  and *Teal* would make the same omission forfeited unless objected to; the
  classification is for this day only.
- `couldHaveAppealed := true`: the defect is on the face of the indictment.
  Whether Tipton appealed is not stated.
- Filing and presentment days are not stated. 1 January 1981 and 1 January
  1980 stand in; no result depends on them (any day before 1 December 1985 for
  presentment).
- Whether "hashish" had to be explained is not computed by any block: it is the
  `missingElement` input.

## Analysis

Both claims hold.
