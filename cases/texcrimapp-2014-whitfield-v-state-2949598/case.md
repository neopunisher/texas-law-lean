# Whitfield v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0865-13
- Decided: 7 May 2014
- CourtListener cluster: 2949598
- Block: `TxLaw.Rules.CR.DnaTesting`

## Facts (from the opinion)

In 1981 a jury found Whitfield guilty of rape and assessed fifteen years. In
2007 he moved for and was granted post-conviction DNA testing under ch. 64. In
2009, after the results, the trial court held the art. 64.04 hearing and found
no reasonable probability that he would not have been convicted. He appealed.

## What the court held

The First Court of Appeals dismissed for want of jurisdiction. The Court of
Criminal Appeals reversed: a court of appeals has jurisdiction over a convicted
person's appeal of an unfavorable finding. On that question:

> "We hold that they do."

Result checked: the appeal of this non-death-penalty ch. 64 finding goes to a
court of appeals (art. 64.05).

## Formalization notes

- Governing date: the 2007 motion. The day is not stated; 1 January 2007 is a
  stand-in. Art. 64.05 as amended effective 1 September 2003 governs.
- `capitalCase := false`, `sentencedToDeath := false`: rape, fifteen years.
- The block computes only which court an appeal under ch. 64 goes to
  (`appealGoesTo`). It does not model whether a particular finding is
  appealable, which was the fight (advisory opinion, *Holloway*). The claim
  tests the forum the holding leaves the appeal in, no more.
- The `Motion` value is there to run the block. Only `filed` is from the case;
  the other fields are fillers, `percentNotConvicted := 50` standing for the
  trial court's finding of no reasonable probability. No claim reads them.
- Not legal advice.
