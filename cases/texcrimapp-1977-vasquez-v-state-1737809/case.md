# Vasquez v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 16 November 1977, on rehearing (557 S.W.2d 779)
- CourtListener cluster: 1737809
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Vasquez pleaded guilty to two sales of heroin, committed 8 and 9 June 1971
(20 years each). The first indictments were returned 26 January 1972. Second
indictments for the same offenses, alleging the pendency of the first, were
returned 19 February 1975. The first indictments were dismissed as "faulty" on
3 March 1975. Vasquez argued the three-year limitation had run, because only an
invalid indictment tolls it.

## What the court decided

The pending indictments tolled limitations whether valid or not; the second
indictments were in time; judgments affirmed as reformed:

> "we conclude the first indictments, be they “faulty” or valid, did toll the
> running of the statute of limitations in each case."

Results checked:

1. Sale of heroin took the three-year felony period.
2. Both second indictments were in time.
3. Vasquez's plea in bar (both barred) is rejected.

## Formalization notes

- Governing dates: the offenses, 8 and 9 June 1971. The block reads today's
  arts. 12.01 and 12.05; the residual three years and the words of 12.05(b)
  match what the court quoted.
- `kind := .other`, `grade := .first` (any felony grade gives the same residual
  period).
- `pendingDays`: from 26 January 1972 (the file mark; the tolling paragraph says
  "on or about" 19 January) to the presentment of 19 February 1975, when the
  first indictments were still pending. Using 19 January would change nothing.
- The block counts the pendency of any indictment the caller reports, as art.
  12.05(b) is worded. It has no field for whether that indictment is valid, so
  the test checks the period and the arithmetic, and that the block does not
  add the invalidity condition Vasquez argued for. It does not test an
  independent decision of that argument.
- Not legal advice.
