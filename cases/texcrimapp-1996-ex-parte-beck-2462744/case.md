# Ex parte Beck

- Court: Court of Criminal Appeals of Texas
- Decided: 22 May 1996 (per curiam; 922 S.W.2d 181)
- CourtListener cluster: 2462744
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Beck was indicted for burglary of a building, a state jail felony under Penal
Code § 30.02(c)(1), committed on or about 7 March 1995 in Dallas County. The
indictment alleged two prior convictions for burglary of a habitation. On
3 April 1995 he pleaded guilty and true under a plea bargain and was sentenced
to twenty-five years as a habitual offender under § 12.42(d).

## What the court decided

Relief granted. When the offense was committed a state jail felony could not be
enhanced under § 12.42(d), so the sentence exceeded the maximum; the judgment
was vacated and Beck remanded to answer the indictment.

> "At the time that Applicant committed the offense, Texas law provided that a
> state jail felony could not be enhanced under § 12.42(d)."

Results checked:

1. The punishment for the offense on 7 March 1995 is that of a state jail felony.
2. The punishment is not the § 12.42(d) range of 25 to 99 years or life.
3. Twenty-five years exceeds the maximum.

## Formalization notes

- Governing date: the offense, 7 March 1995 (version `v1994`).
- Burglary of a habitation is a felony above state jail, so each prior is
  `kind := .other`. It was not one of the art. 42.12 § 3g offenses and no deadly
  weapon finding is mentioned, so `aggravated := false`, `deadlyWeapon := false`.
- The opinion does not say when the two burglaries were committed or became
  final. `beck` puts them in the § 12.42(d) sequence, the case most favourable to
  the sentence; `beckUnsequenced` does not. Both give the same answer. The day
  numbers are placeholders that only fix the order.
- The block reads *State v. Mancuso* (1996), on which Beck rests, as its answer
  for the 1994 text (`CaseLaw.dReach1994_ruling`). So this test is not
  independent of the block: it checks that the block applies *Mancuso* to the
  facts of a later case.
- Under § 12.425(b) (offenses from 1 September 2011) the sequenced priors would
  make the punishment that of a second degree felony. The dated rule keeps the
  1995 text.
- Not modelled: the remedy (set aside the whole plea bargain).
