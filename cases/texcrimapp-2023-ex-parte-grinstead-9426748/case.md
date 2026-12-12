# Ex parte Grinstead

- Court: Court of Criminal Appeals of Texas (per curiam, not designated for publication)
- Docket: WR-92,482-01 (cause no. F44452-A, 413th District Court, Johnson County)
- Decided: 13 September 2023
- CourtListener cluster: 9426748
- Block: `TxLaw.Rules.CR.CommunitySupervisionPeriods`

## Facts (from the opinion)

Grinstead pleaded guilty to two counts of obtaining a controlled substance by
fraud for ten years' community supervision on each, later revoked. The parties
took both counts to be third degree felonies. Count 2 was in fact a second
degree felony under HS § 481.129(d)(1) (hydrocodone, Schedule II). The State
alleged violations more than five years after supervision began.

## What the court decided

Relief as to Count 1 only. For a third degree felony under Chapter 481 the
maximum was five years, so the revocation after that was void; for the second
degree felony of Count 2 ten years was allowed.

> "her ten-year period of community supervision was not unauthorized and the
> trial court retained jurisdiction"

Results checked:

1. Count 1 (third degree, Chapter 481): maximum five years; ten was unauthorized.
2. Count 2 (second degree): ten years was authorized.

## Formalization notes

- Governing date: the plea date is not stated. The court cites former
  art. 42.12 § 3(b)(2)(B) as it read in 2010, so 1 January 2010 stands in. The
  block models the recodification, art. 42A.053(d) (in force 1 January 2017).
- `ch481 := true` for both counts.
- No block computes the jurisdiction to revoke, so only the periods are tested.
- The claims are reported *stale* only because art. 42A.053 replaced former
  art. 42.12 in 2017.
