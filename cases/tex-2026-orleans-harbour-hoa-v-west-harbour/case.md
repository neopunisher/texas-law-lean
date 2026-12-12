# Orleans Harbour Homeowners Association, Inc. v. West Harbour, LLC

- Court: Supreme Court of Texas
- Docket: No. 24-1063 (Justice Huddle)
- Decided: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/241063.txt`
- Modules: `TxLaw.Precedent.EasementByEstoppel`, `TxLaw.Precedent.NoEvidenceReview`,
  `TxLaw.Precedent.JudgmentLandDescription`, `TxLaw.Precedent.DeclaratoryJusticiability`,
  `TxLaw.Rules.CP.DeclaratoryJudgmentPurpose`

## Facts (from the opinion)

The association's members own condominiums on Lot 34, next to Lot 35 on Lake
Austin. A peninsula built in the 1950s lay wholly on Lot 34. In 1987 the
association asked Lot 35's owners, the Depwes, whether it could build a new
bulkhead a few feet north, on Lot 35; there was testimony that they agreed, and
the association's engineer recorded a memo of the meeting that the Depwes did
not sign. The association built the wider peninsula as part of a $350,000
project and kept it up for about thirty years. No land was ever sold between
the owners of the two lots. West Harbour bought Lot 35 in 2018 with notice of
the memo.

The association also used a fenced driveway partly on Lot 35. The parties
stipulated that the Holt Carson Survey shows the true boundary, but the judgment
attached the Delta Land Survey, which differs and does not say which fence line
bounds the tract.

## What the court decided

Reversed in part and remanded. An easement by estoppel needs no
seller/purchaser relationship; there is legally sufficient evidence of an
easement for access to Lake Austin but not for general recreation; the driveway
description is inadequate but is to be corrected without a new trial; and West
Harbour's boundary counterclaim was wrongly dismissed.

> "We hold that such a relationship is not required and disapprove of the court of appeals cases suggesting that the absence of a seller/purchaser relationship, alone, defeats a claim of easement by estoppel."

Results checked:

1. The easement exists although no sale links the lots; the court of appeals'
   contrary rule is rejected.
2. It reaches access to the lake and not general recreation.
3. The judgment is modified, not retried.
4. Dismissing the counterclaim for want of jurisdiction was error.

## Formalization notes

- The day of the 1987 meeting is not stated; 1 January 1987 stands in.
- Representation, belief and detrimental reliance are the jury's findings,
  upheld as supported by evidence. They are inputs; the claim tests only that
  the rule needs nothing more.
- The narrowing to water access is computed from the scope rule, but what was
  represented (water access only) is itself the Court's reading of the evidence.
- The driveway description is inadequate on one input, that the stipulated line
  was not used; that is the ground the Court gave. The Court did not find that
  an officer could not follow the attached survey, and the input says he could.
  The claim for adverse possession itself was not contested here; its
  sufficiency is an input and `TxLaw.Rules.CP.AdversePossessionPeriods` is not
  run.
- `TxLaw.Precedent.NoEvidenceReview` is not run. The Court's rulings on the
  evidence (enough of a representation as to access to the water, rejecting the
  court of appeals' alternative holding; none as to general recreation) enter as
  inputs.
- Justiciability is judgment: all three inputs are the Court's conclusions, and
  the claim adds nothing beyond the conjunction.
- Attorney's fees on remand are not formalized.
- *Boerschig*'s text is not on disk; its node quotes this opinion.

## Analysis

The opinion quotes the court of appeals' alternative holding at 736 S.W.3d at
56, while its other pins place that discussion at 46-48 and its latest other
pin is 55. The pin may be wrong; the reporter is not on disk.
