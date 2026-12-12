# Ex parte Moore

- Court: Court of Criminal Appeals of Texas (per curiam, not published)
- Docket: AP-76,558 (115th District Court, Upshur County, cause no. 15,536)
- Decided: 25 May 2011
- CourtListener cluster: 2944994
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Moore was convicted, on a plea agreement, of delivery of less than one gram of
cocaine in a drug-free zone, enhanced with two previous felony convictions
under Penal Code § 12.42(d), and sentenced to 25 years. The second previous
offense occurred before, not after, the first previous conviction became final.
The State conceded that the sequential enhancement was not proper.

## What the court decided

The sentence was not authorized by law; relief granted, the conviction and
sentence set aside and the parties returned to where they stood before the plea.

> "we agree with the trial court's recommendation"

The rule the applicant invoked and the court applied:

> "the second previous felony conviction [was] for an offense that occurred
> subsequent to the first previous conviction having become final."

Results checked:

1. § 12.42(d) is not met: the two priors are not in sequence.
2. Without (d) the offense (third degree) reaches second degree at most, so
   25 years is above the maximum.
3. Rejected: the range of 25 to 99 years or life.

## Formalization notes

- `grade := .third`: delivery of less than one gram of a Penalty Group 1
  substance is a state jail felony (§ 481.112(b)), raised to third degree in a
  drug-free zone (§ 481.134). The delivery block does not model § 481.134, so
  the grade is entered from the statutes the opinion cites.
- The priors' dates are not given. Only their order is stated, so the day
  numbers are illustrative: the second offense (day 100) falls before the first
  conviction became final (day 400). Both priors are taken to be felonies other
  than state jail felonies, which the opinion does not dispute.
- The offense date is not given. 1 January 2008 is assumed, and the first claim
  is repeated on the first day of each version from 1994 to 2011.

Not legal advice.
