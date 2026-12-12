# Wade v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 2 July 1974 (511 S.W.2d 7)
- CourtListener cluster: 2407038
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 26.13)

## Facts (from the opinion)

Wade pleaded guilty to robbery before the court and got life. The judge asked
whether he pleaded because he was guilty and for no other reason, whether
anyone had held out hope of pardon or promise of reward, and told him the
range. He asked nothing about fear.

## What the court held

Reversed (Douglas, J., dissenting).

> "In the instant case the court’s admonishment does not include language from which it “plainly appears” that the plea of guilty was “uninfluenced by any consideration of fear or by persuasion.”"

Results checked:

1. The plea could not be accepted.
2. Rejected (the dissent and the State): it could.

## Formalization notes

- `askedAboutPersuasion := true`: the judge asked about promises and hope of
  pardon, and the field covers "promises or persuasion". The court's words also
  fault persuasion; the block has one field for the two, and the result here
  rests on the missing question about fear.
- The plea date is not given; 1973 stands in.
- Not legal advice.
