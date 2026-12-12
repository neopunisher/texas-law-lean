# Ex parte Pena

- Court: Court of Criminal Appeals of Texas
- Docket: 71246, 71247
- Decided: 11 December 1991 (820 S.W.2d 806)
- CourtListener cluster: 1522073
- Blocks: `TxLaw.Rules.PE.RobberyAndBurglary`, `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

One indictment charged burglary of a habitation (count one) and aggravated
robbery (count two), both committed 23 March 1987, each enhanced with a prior
burglary of a habitation committed 22 August 1983. Applicant pleaded guilty and
got 50 years on each. No deadly weapon finding was entered.

## What the court held

Relief granted: two offenses were misjoined, and only one conviction could
stand. On the way to choosing which, the court said each was a first degree
felony punishable, with the prior, by life or 15 to 99 years, so the two
appeared equally serious until parole eligibility was considered; burglary, the
less serious, was set aside.

> "Thus, on the surface these two convictions appear to be equally"

Results checked:

1. Burglary of a habitation in 1987 is a first degree felony (§ 30.02(d)(1)).
2. With one prior: life, or 15 to 99 years.
3. The same for aggravated robbery.

## Formalization notes

- Governing date: the offense, 23 March 1987. The burglary grade uses the
  block's dated rule (`burglaryGradeOn`).
- The opinion does not say what the burglar meant to steal or do; intent to
  commit theft is assumed (under the 1974 text a habitation makes it first degree
  either way).
- Aggravated robbery is first degree (§ 29.03(b)); the opinion does not give the
  aggravating fact, so the grade is entered, not computed.
- Not modelled: misjoinder (art. 21.24, former Penal Code § 3.01), and the "most
  serious offense" choice by parole eligibility (art. 42.18 § 8(b)). The
  disposition turns on these; only the grade and range step is tested.
- The § 12.42 claims read today's text (stale); (c)(1)'s range is unchanged.
