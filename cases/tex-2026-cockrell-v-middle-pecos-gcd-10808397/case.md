# Cockrell Investment Partners, L.P. v. Middle Pecos Groundwater Conservation District

- Court: Supreme Court of Texas
- Decided: 13 March 2026 (argued 4 November 2025)
- CourtListener cluster: 10808397
- Block: `TxLaw.Rules.GV.ComputationOfTime`

## Facts (from the opinion)

Cockrell sought party status in two permit proceedings of the District on
applications by Fort Stockton Holdings. Under the District's Rule 4.9 it had
20 days after each permit was granted to ask for rehearing, and a request the
District neither granted nor denied was denied by operation of law after
45 days. The District granted the 2017 permit on 18 July 2017; Cockrell
requested rehearing 10 days later. It granted the 2020 permit on 16 June 2020
(assumed, not decided); Cockrell requested reconsideration exactly 20 days
later. The District acted on neither. Cockrell sued 74 days after the first
request and 67 days after the second.

## What the court decided

The requests were timely; they were denied by operation of law on 11 September
2017 and 20 August 2020; Cockrell sued afterwards. The 90-day period of Water
Code § 36.412 applies only to a permit applicant or a party, so it did not
govern Cockrell, and the court of appeals' dismissal was reversed.

> "so they were denied on September 11, 2017, and August 20, 2020,
> respectively."

Results checked:

1. Both rehearing requests were within 20 days of the grant.
2. The 45 days from the first request ran out on 11 September 2017.
3. The 45 days from the second ran out on 20 August 2020.
4. Both suits were filed after those days.

## Formalization notes

- Governing dates: the two grants. § 311.014 reaches rules adopted under a
  code (§ 311.002(4)); the District's Rule 4.9 is under the Water Code. The
  opinion does not cite § 311.014 for the count; the block is applied to the
  court's own arithmetic. The block does not model § 311.002.
- Request dates are computed from the opinion's "10 days later" (28 July 2017)
  and "Exactly 20 days later" (6 July 2020). The 74- and 67-day figures give
  the suit days.
- Holidays: Independence Day and Labor Day of the two years. None is the last
  day of any period here.
- The holding that § 36.412 does not apply to a non-party (and so the court of
  appeals' 90 days was wrong) is not computed by any block and is not claimed.
  Rule 4.9 itself is not modelled; its 20 and 45 are passed in.

## Analysis

All six claims hold. The checker marks them stale because § 311.005 was amended
by H.B. 229 (2025), which added definitions (14)–(20), of words for sex; the
count of days does not use them.
