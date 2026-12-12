# Hooks v. Samson Lone Star, Limited Partnership

- Court: Supreme Court of Texas
- Docket: 12-0920
- Decided: 30 January 2015
- CourtListener cluster: 2831451
- Block: `TxLaw.Rules.FI.JudgmentInterest`

## Facts (from the opinion)

Hooks sued Samson on three oil and gas leases. Each lease provides that past
due royalties bear a late charge "calculated at the maximum rate allowed by
law". Hooks pointed to no lease provision for interest on anything else. The
trial court's final judgment was rendered in December 2008; the consumer credit
commissioner's judgment interest rate for it was five percent. The trial court
applied 18% to the judgment; the court of appeals, having reversed most of the
damages, reduced the rate to 5%.

## What the court decided

On postjudgment interest, affirmed in part and reversed in part: 18% on past
due royalties (§ 304.002), 5% on the other recoveries (§ 304.003(c)).

> "For other recoveries, the statutory rate of 5% applies because Hooks has not
> directed us to any portion of the leases providing otherwise."

Results checked:

1. Past due royalties bear 18%.
2. Other recoveries bear 5%.
3. Rejected: 18% on the other recoveries (the trial court's one rate).
4. Rejected: 5% on the past due royalties (the court of appeals' one rate).

## Formalization notes

- Governing date: rendition, December 2008; the day is not given, 1 December
  stands in.
- Royalties: `.contract`, because the lease provides for interest on them.
  "The maximum rate allowed by law" is not a number, so `10_000` (100% a year)
  stands for "as much as the law allows"; the 18% comes from § 304.002(2)
  capping it, and any figure of 1800 or more gives the same result.
- Other recoveries: `.other 400`. **The opinion does not state the prime
  rate.** 4.00% is the published U.S. prime rate in mid-November 2008, taken
  from outside the opinion; verify it. The opinion states only the resulting 5%
  judgment rate, and any prime of 5.00% or less gives it.
- `award`, `rendered` and `satisfied` do not affect the rate; the amounts the
  block prints (`owed` of 0) mean nothing here.
- Not modelled: limitations, fraud, most-favored-nations and attorney's-fee
  holdings.
- Not legal advice.
