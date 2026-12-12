# Apache Corp. v. Apollo Exploration, LLC

- Court: Supreme Court of Texas
- Docket: 21-0587
- Decided: 28 April 2023; CourtListener lists this version under 21 July 2023
- CourtListener cluster: 9415186
- Block: `TxLaw.Rules.GV.ComputationOfTime`
- CourtListener cluster 9395654 is the earlier posting of the same opinion, with
  the same holding on the expiration date.

## Facts (from the opinion)

The Bivins Ranch oil-and-gas lease had an effective date of 1 January 2007,
"from which date the anniversary dates of this Lease shall be computed", and a
primary term "of three years from the effective date". A recorded memorandum
listed 31 December 2009 as the end of the primary term. After the primary term
the continuous-drilling requirements had to be met each year. Amendments for
2010 to 2014 allowed them to be met in the aggregate; for 2015 they were not
met for the North Block. The Sellers said the block expired 31 December 2015;
Apache said 1 January 2016.

## What the court decided

Under the common-law default rule the measuring date is excluded, so the
primary term expired on 1 January 2010 and the North Block on 1 January 2016.
The court of appeals was reversed.

> "ends on the anniversary of the measuring date, not on the day before the anniversary"

Results checked:

1. The primary term ended 1 January 2010, not 31 December 2009.
2. The North Block expired 1 January 2016, not 31 December 2015.

## Formalization notes

- Governing date: 1 January 2007, the lease's effective date.
- This is a contract, so the rule applied is the common-law one. The court notes
  that the legislature "has adopted this principle" for statutes, citing
  § 311.014(a), (c); `yearsEnd` is that statutory form.
- § 311.014(b) is not part of the contract rule and is not applied. It would
  matter: 1 January is a legal holiday, so `monthsDeadline` would push both
  dates into the following week.
- The 2015 drilling year is the sixth year after the primary term; that count,
  `6`, is a fact from the lease history (2010 to 2015).
- A release signed in 2016 "effective" 31 December 2015 was held not to change
  the termination date. No block models that.

## Analysis

All results agree with the block.

The report marks these claims stale only because H.B. 229 (2025) amended
§ 311.005 by adding other definitions; § 311.005(12) and § 311.014 are unchanged.

Not legal advice.
