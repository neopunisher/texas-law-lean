# Edwards Aquifer Authority v. Chemical Lime, Ltd.

- Court: Supreme Court of Texas
- Docket: 06-0911
- Decided: 26 June 2009 (291 S.W.3d 392); rehearing denied 25 September 2009
- CourtListener cluster: 895141
- Block: `TxLaw.Rules.GV.ComputationOfTime`
- CourtListener cluster 2834550 is the same opinion.

## Facts (from the opinion)

Barshop (opinion 28 June 1996) required declarations of historical use to be
filed "six months after the Authority becomes effective". The Authority began
operations on 28 June 1996. Its rules first set Saturday, 28 December 1996, and
were changed to Monday, 30 December 1996. Chemical Lime's predecessor filed on
17 January 1997. Rehearing in Barshop was denied 16 August 1996 and the mandate
issued 10 February 1997.

## What the court decided

The Authority correctly applied Barshop: the period ran from the day the
Authority began operations, and the 30 December 1996 deadline was valid. The
17 January 1997 filing was late. The judgment for Chemical Lime was reversed.

> "We hold that the Authority correctly applied Barshop, and therefore we reverse the judgment of the court of appeals."

Results checked:

1. Six months from 28 June 1996 is 28 December 1996, a Saturday.
2. The deadline is Monday, 30 December 1996.
3. The filing of 17 January 1997 was after the deadline.

## Formalization notes

- Governing date: 28 June 1996, the day the period is counted from.
- The disputed legal question, which event started the six months (the
  opinion, the denial of rehearing, the mandate), is not something any block
  computes. The start date is the day the Authority began operations, a fact of
  the record; the block computes the end of the period from it.
- The deadline was a judicial one carried into an agency rule, not a period in
  a code, so § 311.014 does not govern of its own force. The court cites
  § 311.014(b) and (c) by "cf." and treats the move from Saturday to Monday as
  the Authority's extension.
- No legal holiday is near 28–30 December 1996 (`noHolidays`).
- The court of appeals' date, 10 August 1997 (six months from the mandate), was
  a Sunday; the block would give 11 August from that start. The court rejected
  the start date, not the arithmetic, so it is not a claim here.

## Analysis

All three results are what the block gives.

The report marks these claims stale only because H.B. 229 (2025) amended
§ 311.005 by adding other definitions; § 311.005(12) and § 311.014 are unchanged.

Not legal advice.
