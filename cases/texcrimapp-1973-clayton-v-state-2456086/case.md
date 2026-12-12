# Clayton v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 25 April 1973 (493 S.W.2d 176)
- CourtListener cluster: 2456086
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 26.13)

## Facts (from the opinion)

Clayton waived a jury and pleaded guilty to two robberies by assault, twenty
years each. The judge stated the range, asked whether he acted freely and
voluntarily or had been forced, threatened or scared, whether he pleaded
because he was guilty and for no other reason, and whether his attorney had
explained his rights. The judge asked nothing about persuasion or delusive hope
of pardon. Afterwards, before judgment, his own attorney asked whether he was
pleading not because anybody had threatened him or offered hope of probation or
parole, and he answered no.

## What the court held

Affirmed (Onion, P.J., concurring in the result because of the attorney's
question).

> "We hold that there was a sufficient compliance with Article 26.13, supra. No reversible error being shown, the judgments are affirmed."

Results checked:

1. The plea could be accepted.

## Formalization notes

- `askedAboutPersuasion := false`: the field is documented as "the court asked
  about promises or persuasion", and the court did not. The question about hope
  of probation or parole came from defense counsel.
- The plea date is not given; 1972 stands in (any date before 19 June 1975
  gives the same result).
- Not legal advice.

## Analysis: claim 1 fails

`mayAcceptPlea` is false: before 19 June 1975 it requires the court to have
asked about both fear and persuasion. Art. 26.13 as then in force said a plea
shall not be received "unless it plainly appears that he is sane, and is
uninfluenced by any consideration of fear, or by any persuasion, or delusive
hope of pardon" (quoted in the concurrence in *Heathcock v. State*,
494 S.W.2d 570). The words
turn on what plainly appears, not on who asked. This court held there was
sufficient compliance on the whole record, including counsel's questions.
*Heathcock* (three weeks later) and *Wade* (1974) reversed where the record had
no inquiry into promise or persuasion, or into fear; here the record had one,
from counsel. So the block is stricter than this case: its two "the court
asked" fields leave no room for an inquiry that appears elsewhere in the
record. The line was disputed on the court at the time (see the concurrence
here).

## Block review (later)

The analysis above describes the block before this review. Fixed. The pre-1975 words ("unless it plainly appears") do not say who must ask. `PleaState.persuasionShownOtherwise` records counsel's question, and the claim holds.
