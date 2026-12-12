# Williams v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 64651 · Decided: 4 January 1984; on rehearing 11 July 1984 (675 S.W.2d 754)
- CourtListener cluster: 1487249
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Aggravated robbery of Clara Sherman in her home on 22 March 1979; 99 years.
Counsel's supplemental brief raised as fundamental error that the charge did not
require a finding that the robbery occurred during theft "without the owner's
consent". The court says the charge is identical to the one condemned in *Evans
v. State*.

## What the court held

The ground was overruled: *Evans* had been overruled in *Woods v. State*, 653
S.W.2d 1 (1982). Later in the opinion, on the same charge:

> "fundamental error in the charge does not require an objection for preservation
> and, as noted above, the charge as given was not erroneous at all."

Result checked: no reversal for fundamental error.

## Formalization notes

- No objection is treated as shown (`complaint := none`). The trial day is taken
  from the sentence date, 16 July 1979; it does not change the result.
- `convictsOnUnallegedTheory := false` and `lawNeverApplied := false`: these
  describe the charge (it applied the law on the alleged theory and left out one
  matter).
- Not modelled: the other grounds (identification, jury discussion of parole, the
  cumulation order under art. 42.08, set aside on original submission and dealt
  with again on rehearing, ineffective assistance).

## Analysis

The rejected result does not follow: `reversal` gives `some false`. The block
gets there because nothing was objected to and neither mark of fundamental error
is set; the court's own reason is that the charge was not erroneous at all, which
the block does not ask (`Review` assumes an erroneous charge). The case is the
control for *Hill* (`cases/texcrimapp-1982-hill-v-state-2418946`) and *Young*
(`cases/texcrimapp-1981-young-v-state-2375611`): the same omission reversed while
*Evans* stood and did not after *Woods*, so a rule added for those two has to be
dated. Not legal advice.
