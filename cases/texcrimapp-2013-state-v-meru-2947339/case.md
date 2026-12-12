# State v. Meru

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1635-12
- Decided: 27 November 2013
- CourtListener cluster: 2947339 (cluster 2947337 is the same opinion)
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09)

## Facts (from the opinion)

On 8 November 2011 an apartment door was broken open while the tenant was
inside; nothing was taken. Meru was indicted for burglary: with intent to commit
theft he entered a habitation without the owner's effective consent. He asked
for criminal trespass as a lesser included offense; none was given; he was
convicted. The trial court granted a new trial and the court of appeals
affirmed.

## What the court decided

Reversed. Burglary is complete on entry of any part of the body (§ 30.02(b));
trespass needs entry of the entire body (§ 30.05(b)(1)), and the indictment
alleges no facts from which full entry follows.

> "Appellee fails to meet the first prong of the lesser-included offense
> analysis because the entry element of criminal trespass does not require the
> same or less proof than entry for burglary"

Results checked:

1. Criminal trespass is not a lesser included offense of this burglary (rejected:
   the court of appeals' contrary result).
2. Had the indictment alleged entry of the entire body, it could have been one.

## Formalization notes

- Governing date: the offense, 8 November 2011.
- The two statutory entries are two different facts, as the two definitions
  make them. The block matches facts as written and does not know that entry of
  the whole body implies entry of a part, so the hypothetical indictment lists
  both.
- "Had notice that the entry was forbidden" is put in the burglary's facts, as
  deducible from "habitation" (*Salazar v. State*, 2009), so that the result
  turns on entry, as in the opinion.
- The block's `Offense` docstring itself names the two kinds of entry as
  different facts, so this case mostly tests the element comparison.
- The second step was not reached and is not claimed.
