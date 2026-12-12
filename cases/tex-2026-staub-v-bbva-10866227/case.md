# Staub v. BBVA USA

- Court: Supreme Court of Texas
- Docket: 24-1057
- Decided: 29 May 2026
- CourtListener cluster: 10866227
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty`

## Facts (from the opinion)

In May 2018 Young took a home-equity line of credit, secured by his homestead,
with a promotional rate 0.26% below prime. In late 2020 he found the bank was
giving him about 0.01% below prime. He called on 2 December 2020 to report the
error. The bank denied it on 29 January 2021 and did not answer his February
follow-up. After sixty days he sued for forfeiture of the loan. The bank later
conceded the overcharge (about $10,000) and paid $12,630.32 after summary
judgment.

## What the court decided

Affirmed: no forfeiture. The remedy in § 50(a)(6)(Q)(x) covers breaches of the
conditions the Constitution requires, not every term of the loan agreement.

> "the forfeiture remedy applies to breaches of constitutional obligations"

Results checked:

1. No forfeiture for the uncorrected interest-rate breach.
2. Young's reading, that any breach uncorrected for 60 days forfeits, is
   rejected.

## Formalization notes

- Governing date: the notice, 2 December 2020 (the 60-day text of 2003).
- The court did not decide whether a telephone call is notice; the call date is
  used. Any later date gives the same result.
- `breaksConstitutionalTerm := false`: the broken term was a promotional
  interest rate. The opinion records that Young asserted no violation of a
  constitutional obligation.
- `daysSinceNotice := 90` stands for "more than sixty"; the error was not
  corrected within 60 days (`correctedAfterDays := none`).
- The loan is a line of credit, § 50(a)(6) with (t). The block does not model
  (t), but `forfeits` does not depend on it.
- The block's condition that the term be constitutionally required was written
  from this opinion. The claims check that rule against the case's own facts;
  they are not an independent test of it.

Not legal advice.
