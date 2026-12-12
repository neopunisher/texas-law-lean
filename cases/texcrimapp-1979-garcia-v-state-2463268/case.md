# Garcia v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 11 April 1979 (581 S.W.2d 168)
- CourtListener cluster: 2463268
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder in a store robbery on 26 September 1974; death sentence.
Venirewoman Lucille Jetter said she could not ever vote to impose the death
penalty and would automatically vote no on the punishment questions; the State's
challenge was sustained. Venireman Orth Carlton had trouble filling out the
juror card and said he did not understand it; the State's challenge that he
could not read or write was sustained.

## What the court held

Both challenges were properly sustained; affirmed.

> "Thus, the record reflects that the trial court properly sustained the State's
> challenge for cause to Jetter; there was no violation of the Witherspoon
> doctrine."

Results checked:

1. Jetter was subject to the State's challenge.

## Formalization notes

- `neverDeath`: she could never vote to impose death. The court also relied on
  Penal Code § 12.31(b) (now repealed), which the block does not compute.
- Carlton is not claimed. Whether he could read or write was the disputed fact;
  the block takes `canReadAndWrite` as input, so a claim would only repeat the
  trial court's finding. The ground he falls under, then (a)(10), is `a11` in
  the block's current numbering.
- The oral statement, the arrest, the extraneous offenses and the other grounds
  are not modelled.
- The art. 35.16 rules are the current ones; `challengeableOn` starts in 1991.
- Not legal advice.
