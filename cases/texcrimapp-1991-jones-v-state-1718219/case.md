# Jones v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 23 January 1991 (803 S.W.2d 712)
- CourtListener cluster: 1718219
- Block: `TxLaw.Rules.CR.ReleaseBecauseOfDelay`

## Facts (from the opinion)

Jones was indicted for murder and capital murder and had been held continuously
on both since 7 October 1988 (the opinion's Part III also says he was arrested
on 6 October). The indictments were filed on 8 November 1988. A habeas hearing
on bail under art. 17.151 ran on 7 and 10 April 1989; on 10 April the
prosecutor said the State "has been ready" for trial. A key State witness was
in prison in California and nothing had been done to secure him within the 90
days. The court of appeals held art. 17.151 unconstitutional.

## What the court decided

Art. 17.151 is constitutional. A declaration of readiness after the 90 days,
taken alone, is not enough; the 10 April statement could be read back to
8 November, a prima facie showing; the missing witness rebutted it. Reversed:

> "On this state of the record it was not within the trial court’s discretion to
> find the State was timely ready for trial."

Results checked:

1. The period is 90 days.
2. Readiness first declared on 10 April 1989 does not defeat release, which may
   be by personal bond or reduced bail.
3. Readiness on 8 November 1988, had it stood unrebutted, would have been in
   time.

## Formalization notes

- Governing date: the hearing, 10 April 1989. The block reads today's art.
  17.151.
- `day`: 7 October 1988 to 10 April 1989 (185 days; the opinion says "roughly
  150"). Either start date and either figure is well past 90.
- `others`: the second murder accusation, held since the same day, whose period
  had also run, so Sec. 2(2) does not apply.
- Whether the State was in fact ready is a fact the block takes as given. The
  court's finding that the witness's absence rebutted the prima facie showing is
  not computed by any block, and is not entered as `readyOn := none` and then
  claimed. The claims test the two dates of declared readiness.
- The block's `CaseLaw.lateReadiness_ruling` cites this opinion, so claim 2
  checks the block against its own source rather than independently.
- Not modelled: the separation of powers holding and the severability holding.
- Not legal advice.
