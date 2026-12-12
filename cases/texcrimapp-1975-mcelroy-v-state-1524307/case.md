# McElroy v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 49956
- Decided: 4 June 1975 (528 S.W.2d 831; rehearings denied 15 October and 12 November 1975)
- CourtListener cluster: 1524307
- Block: `TxLaw.Rules.PE.AssaultGrading`

## Facts (from the opinion)

On or about 26 April 1974, in a parking lot, McElroy twice struck at Gary Eoff
with a pocket knife. Eoff's shirt was torn and his chest cut. The treating
doctor testified that the weapon was capable of causing death and could be a
deadly weapon in the manner of its use; the wound was six inches long, reached
the cartilage of the rib cage and needed about thirty sutures. The indictment
alleged that McElroy intentionally and knowingly used a deadly weapon and caused
bodily injury by cutting. The jury convicted of aggravated assault and assessed
two years.

## What the court decided

Affirmed. A pocket knife is not a deadly weapon per se but can be one through
the manner of its use, and nothing raised simple assault.

> "The court did not err in denying appellant's requested charge on simple assault, for the same was not raised by the evidence."

Results checked:

1. The knife, not deadly per se, is a deadly weapon as used.
2. The assault is aggravated assault, a felony (the court states a range of two
   to ten years, which is third degree).

## Formalization notes

- Governing date: the offense, 26 April 1974, under the 1974 § 22.02 (third
  degree). The same facts today would be second degree.
- `capableAsUsed := true` rests on the doctor's testimony, which the court
  relied on. `madeToInflictHarm := false`: a pocket knife.
- Injury: `impairment := true` (the cut). The opinion does not find serious
  bodily injury and none is entered.
- `injuryMens := intentional`, as alleged and charged.
- Not modelled or not tested: sufficiency of the indictment; whether a
  lesser-included charge on simple assault was raised
  (`CR.JuryChargeAndPunishment.defenseEntitled` would need the court's "not
  raised by the evidence" as its input); the other charge, evidence and argument
  complaints.

Not legal advice.
