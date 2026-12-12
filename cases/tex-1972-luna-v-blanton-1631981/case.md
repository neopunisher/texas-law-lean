# Luna v. Blanton

- Court: Supreme Court of Texas (certified questions)
- Decided: 26 January 1972
- CourtListener cluster: 1631981
- Block: `TxLaw.Rules.CN.OfficeQualifications` (art. III § 6, district residence)

## Facts (from the opinion)

Jack Blanton sought a place on the May 1972 primary ballot for the Texas Senate
from District 16. He had moved into the district on or about 6 November 1971.
The general election was to be held on 7 November 1972, and the last day to
file for the primary was 7 February 1972. The county chairman refused the
application because Election Code art. 1.05 asked six months' residence in the
district before the filing deadline.

## What the court held

Art. 1.05 does not apply to a candidate for senator, because art. III § 6
states the qualifications and differs from it. The trial court did not err in
holding that Blanton was entitled to have his name on the ballot as far as
residence in the district was concerned.

> "the statute has no application to one who is a candidate for that office"

## Results checked

1. Blanton met § 6's district residence: the year before the election.

## Formalization notes

- Governing date: the general election, 7 November 1972, the day § 6 keys on.
- `districtYears` is computed from the two dates (completed years, 366 days
  from 6 November 1971 to 7 November 1972).
- Only `Senate.district` is claimed. The opinion says there was no controversy
  or proof about state residence, and states nothing about age or citizenship,
  so `senator` as a whole is not run.
- Not modelled: Election Code art. 1.05 and why it does not apply. This is a
  narrow test: it checks that § 6's district year, counted to the election, is
  met by a move a year before it.
