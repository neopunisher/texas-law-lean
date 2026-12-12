# Melody Home Manufacturing Co. v. Barnes

- Court: Supreme Court of Texas
- Docket: C-5508 (741 S.W.2d 349)
- Decided: 4 November 1987 (on motion for rehearing)
- CourtListener cluster: 1730755
- Block: `TxLaw.Rules.BC.DtpaDamagesAndNotice`

## Facts (from the opinion)

The Barneses ordered a modular home in 1979; it was delivered in May 1980. Over
two years after moving in they found a sink not connected to its drain.
Melody Home's workmen came twice to repair and caused more damage. The jury
found that Melody Home breached an implied warranty to repair in a good and
workmanlike manner, and did so knowingly. It awarded $5,000 in discretionary
damages. The trial court's judgment gave $3,100 actual damages, $2,000 as the
automatic doubling of the first $1,000 of actual damages, and the $5,000
discretionary damages, with attorney's fees.

## What the court decided

Affirmed. Breach of an implied warranty that repairs will be done in a good and
workmanlike manner is actionable under § 17.50(a)(2), so the knowing finding
supports the discretionary damages.

> "We overrule all of Melody Home's points of error and affirm the judgment of the court of appeals."

Results checked:

1. The $5,000 of discretionary damages is within what a knowing finding allows.
2. The judgment's damages, $10,100 in all on $3,100 actual, are within § 17.50(b)(1).

## Formalization notes

- Governing date: the repairs, about 1982 (the opinion gives no day; 1 June 1982
  stands in). The text then was that of Acts 1979, 66th Leg., ch. 603.
- `economic := 3_100_00`, the actual damages in the judgment. The 1979 text
  spoke of "actual damages"; the block's field is today's "economic damages".
  No mental anguish is stated (`mentalAnguish := 0`).
- `state := .knowing`, the jury's finding.
- Whether breach of an implied warranty of workmanlike repair is actionable,
  and whether the Barneses were consumers, are not computed by any block.

## Analysis

Claim 1 holds: today's § 17.50(b)(1) lets a knowing finding add up to $6,200 to
$3,100.

Claim 2 does not hold under today's text: the block's ceiling on a knowing
finding is three times economic damages, $9,300, and the judgment was $10,100.
The difference is the text, not the court. In 1982 § 17.50(b)(1), as amended in
1979, gave two times the first $1,000 of actual damages as of right and, on a
knowing finding, up to three times the actual damages in excess of $1,000
(a ceiling of $11,400 here; this reading of the 1979 text is not checked against
the corpus, which holds only today's). The 1989 and 1995 amendments replaced
that scheme. The block needs a dated version of § 17.50(b)(1) to decide this
case; the checker marks the claims stale.
