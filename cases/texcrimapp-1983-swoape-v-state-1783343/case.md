# Swoape v. State

- Court: Court of Criminal Appeals of Texas (opinion on appellant's motion for rehearing)
- Decided: 26 October 1983
- CourtListener cluster: 1783343
- Blocks: `TxLaw.Rules.PE.RepeatFelonyOffenders`, `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Two counts of aggravated robbery (first degree) on or about 7 August 1978,
tried together. One prior conviction, a 1977 burglary of a building, was
alleged for enhancement and admitted ("true"). The jury was charged, for both
counts, life or 15 to 99 years, and assessed 50 years on count one and 99 years
on count two. No objection was made to the punishment charge; the complaint
(the same prior used twice) was first raised on appeal. Verdict 5 January 1979.

## What the court held

The prior was available under § 12.42(c) for count one only; on count two the
range should have been that of an unenhanced first degree felony (5 to 99 years
or life). The error was harmless; the judgment was reformed to show that range.

> "The sentence is reformed to show that on the second count the appellant is sentenced to serve not less than five years nor more than 99 years."

Results checked:

1. Count one (first degree, one prior): life, or 15 to 99 years.
2. The unenhanced range applied to count two has a minimum of 5 years.
3. The unobjected charge error does not require a new trial.

## Formalization notes

- Governing date: the offense, 7 August 1978. `RepeatFelonyOffenders` dates its
  text only from 1 September 1994, so claims 1 and 2 are read against today's
  § 12.42(c)(1) and are reported as stale. The words quoted in the opinion give
  the same range.
- The single-use rule (a prior could enhance only one of two counts tried
  together before § 12.46, effective 7 June 1979) is not modelled. Count two is
  entered with no prior, which is the court's conclusion about availability, so
  nothing here tests that rule; claim 2 tests only the resulting range.
- Claim 3: `reversal` is given an unobjected error at the punishment phase,
  decided before *Almanza*. It answers `some false` because nothing was
  preserved and the error is not one of its fundamental kinds; the court spoke
  of harmlessness and noted the lack of objection.
