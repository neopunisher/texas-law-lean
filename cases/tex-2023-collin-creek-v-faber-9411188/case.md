# Collin Creek Assisted Living Center, Inc. v. Faber

- Court: Supreme Court of Texas
- Docket: 21-0470
- Decided: 30 June 2023
- CourtListener cluster: 9411188
- Block: `TxLaw.Rules.CP.CommonClaims` (§§ 74.001(a)(13), 74.351)

## Facts (from the opinion)

Smith, a new resident with a history of falls, lived at DaySpring, a licensed
assisted living facility, on her physician's recommendation. Her daughter Faber
asked an employee, a personal care assistant, to help Smith to Faber's car. The
assistant wheeled Smith, seated backward on her rolling walker, along the
sidewalk outside the front entrance; a wheel caught in a crack, the walker
tipped, Smith hit her head and died about a week later. State rules require such
a facility's walks to be uniform and slip-resistive and require it to help with
ambulation. Faber sued for negligence and premises liability; after DaySpring
moved to dismiss for want of an expert report she pleaded premises liability
only. No report was served. The trial court dismissed; the en banc court of
appeals reversed, finding only a sidewalk claim.

## What the court decided

Using the seven *Ross* factors, a health care liability claim; every applicable
factor (all but the fourth) points that way. Rendered judgment dismissing with
prejudice, with fees. (Concurrence and a dissent by three justices.)

> "For these reasons, each applicable Ross factor supports the
> conclusion that Faber’s cause of action is a health care liability claim."

Results checked:

1. The claim is a health care liability claim.
2. No report served: dismissed with fees.
3. Rejected: the en banc court of appeals' result, that § 74.351 does not reach
   the claim.

## Formalization notes

- Governing date: the filing of the suit, not given; the deaths follow 2014
  medical evaluations and the court applies the answer-based deadline.
  3 March 2016 (filed), 1 April 2016 (answer) and 1 June 2017 (decision) stand
  in.
- The *Ross* factors are set as the court found them on these facts: (1) the
  assistant was helping Smith walk under her service plan; (2) residents are
  moved there; (3) she was receiving that care; (5) a standard for assisted
  living walks; (6) the walker; (7) the agency rule on walks. Factor (4) does
  not apply. Each factor is itself a judgment the court made; what is tested is
  that the block's count rule reaches the court's result, not the factors.
- `duringPatientCare` is left false: the court rested on the safety prong, the
  health care prong needing a physician-patient relationship.
- The block's "two or more factors" threshold (`CaseLaw.rossWeight`) is not
  tested by six factors.
