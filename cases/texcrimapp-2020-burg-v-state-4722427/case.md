# Burg v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0527-18
- Decided: 29 January 2020
- CourtListener cluster: 4722427
- Block: `TxLaw.Rules.PE.DwiGrading`

## Facts (from the opinion)

A DPS trooper stopped Burg late one night on I-45 and arrested him for driving
while intoxicated. Burg refused a blood specimen; blood drawn under a warrant
showed an alcohol concentration of 0.212. He was a first-time offender. The
jury convicted him and assessed one year in county jail with community
supervision recommended. The judgment has a one-year term suspended for
eighteen months, a $1,500 fine, court costs and a one-year driver's license
suspension.

## What the court held

The complaint that the license suspension was unauthorized was not preserved:
a suspension is not punishment, so the "illegal sentence" exception to the
objection requirement does not reach it. Affirmed. On the way, the court took
the offense to be Class A under § 49.04(d) and the term and fine to be within
§ 12.21.

> "a Class A misdemeanor in this case given the proof of an alcohol concentration"

Results checked:

1. DWI with an analysis of 0.212 is a Class A misdemeanor (§ 49.04(d)).
2. A one-year term and a $1,500 fine are within the Class A limits.

## Formalization notes

- Governing date: the opinion does not give the offense date. It cites § 49.04(d),
  in force for offenses from 1 September 2011, and the appeal was docketed in
  2016. 1 January 2014 stands in (the opinion cites the 2014 code); any day from
  1 September 2011 to the trial gives the same text.
- `analysisResult := 212` (0.212 in thousandths). No priors: "first-time
  offender". Open container and school crossing zone are not mentioned and are
  left false.
- The $1,500 fine and one-year term are compared with `maxFine` and
  `maxConfinement` of the grade the block gives, not of a grade entered by hand.
- Not modelled: the dispositive question, preservation of a complaint about a
  license suspension and whether a suspension is punishment (Penal Code
  § 12.01(c), Transportation Code §§ 521.341, 521.344, Tex. R. App. P. 33.1).
  The grade was not disputed; it is the premise of the holding.

Not legal advice.
