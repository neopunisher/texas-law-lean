# Campbell v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 2031-99
- Decided: 7 March 2001 (49 S.W.3d 874)
- CourtListener cluster: 1463831
- Blocks: `TxLaw.Rules.PE.RepeatFelonyOffenders`,
  `TxLaw.Rules.HS.ControlledSubstanceDelivery`

## Facts (from the opinion)

A jury convicted Campbell of possession of less than one gram of cocaine with
intent to deliver, an unaggravated state jail felony. He pleaded true to two
prior state jail felony convictions, which were sequential. The jury was told
the range was two to twenty years (second degree) and assessed eight years.

## What the court decided

Reversed and remanded. In § 12.42(a) "felony" and "state jail felony" are
mutually exclusive, so the two priors make the punishment third degree under
(a)(1), not second degree under (a)(2).

> "We thus hold that, as used in subsection 12.42(a), the terms \"felony\" and
> \"state jail felony\" are mutually exclusive"

Results checked:

1. Delivery of less than one gram of cocaine is a state jail felony.
2. The punishment is third degree, whether or not the priors are sequential.
3. It is not second degree (the court of appeals).

## Formalization notes

- Governing date: the offense date is not given. 1 January 1998 is used; former
  § 12.42(a) read the same from 1 January 1996 to 31 August 2007, and the court
  of appeals decided the case in 1999.
- "Less than one gram" is entered as 500 mg; cocaine is Penalty Group 1.
- Both priors are `kind := .stateJail`, not punished under § 12.35(c).
- The block follows this very opinion for the meaning of "felony" in former (a)
  (`CaseLaw.felonyInFormerA_ruling` names cluster 1463831). Claims 2 and 3 are
  therefore a check that the block applies its recorded ruling to the case's own
  facts, not an independent test of it.
- Not modelled: the jury charge and the eight-year sentence (within the third
  degree range, but assessed under the wrong charge).
