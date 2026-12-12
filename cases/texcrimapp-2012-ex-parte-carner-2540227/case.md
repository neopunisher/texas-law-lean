# Ex parte Carner

- Court: Court of Criminal Appeals of Texas
- Decided: 25 April 2012
- CourtListener cluster: 2540227
- Block: `TxLaw.Rules.PE.EvadingArrest`

## Facts (from the opinion)

Carner was charged with evading arrest "on or about February 14, 2010"; the
indictment alleged a previous conviction for evading arrest on 5 November 2008.
He was found guilty of a state jail felony under § 38.04(b)(1)(A) (2009 text),
enhanced to second degree punishment. The 2009 amendment making a prior alone
enough took effect 1 September 2009.

## What the court held

Relief denied. The date of the prior conviction is not an element: a prior from
before the 2009 amendment counts.

> "We hold that Applicant’s state-jail-felony conviction is not void because the
> State’s burden was to prove that Applicant evaded arrest “on or about February
> 14, 2010” and that, at the time he did so, he had previously been convicted of
> evading arrest."

Result checked: with a prior evading conviction and no vehicle alleged, the
offense of 14 February 2010 is a state jail felony.

## Formalization notes

- **Vehicle.** None is mentioned for the 2010 flight, and the conviction was
  under the prior-conviction paragraph, so `usedVehicle := false`.
- **The prior.** The block's `priorConviction` is a yes-or-no with no date, which
  is the court's reading ("has been previously convicted"): a prior of November
  2008 is a prior. The block has nothing that could ask when it was entered, so
  the date question itself is not tested, only the grade it leads to.
- **Text.** `TxLaw.Rules.PE.EvadingArrest` has no dated version, so the claim
  reads today's two subsections (b). Both give a state jail felony for a repeat
  flight on foot, as the 2009 (b)(1)(A) did.
- **Enhancement** to second degree punishment is not tested: the opinion gives
  nothing about the enhancing convictions.
- Not legal advice.
