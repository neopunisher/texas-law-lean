# D Magazine Partners, L.P. v. Rosenthal

- Court: Supreme Court of Texas, No. 15-0790
- Decided: opinion delivered 17 March 2017 (CourtListener lists 29 September 2017)
- CourtListener cluster: 4444004
- Block: `TxLaw.Rules.CP.TcpaMotionTimeline` (§ 27.009)

## Facts (from the opinion)

D Magazine published an article about Janay Rosenthal in March 2013. She sued
for defamation and under the DTPA and the Identity Theft Enforcement and
Protection Act. On D Magazine's TCPA motion the trial court dismissed the
statutory claims, refused to dismiss the defamation claim, and awarded no
attorney's fees.

## What the court held

The refusal to dismiss the defamation claim was affirmed. The denial of fees
was reversed: each dismissed statutory claim was a "legal action", so fees for
those claims were mandatory under § 27.009(a)(1), whatever happened to the
defamation claim.

> "D Magazine was therefore entitled to an award of reasonable attorney’s fees."

## Results checked

1. D Magazine is entitled to fees for the dismissed statutory claims.
2. Rejected: no fee award for those claims (trial court).
3. The surviving defamation claim carries no fee award (D Magazine's first
   argument, rejected).

## Formalization notes

- Governing date: publication, taken as 31 March 2013; the filing day of the
  suit is not stated.
- `dismissed := true` for the statutory claims is the trial court's order, a
  fact the Supreme Court took as given; the fee rule applied to it is what is
  tested. No compulsory counterclaim.
- Not claimed: the refusal to dismiss the defamation claim on the merits, which
  rests on the court's prima facie finding and its rejection of the fair
  comment defense (both would be inputs).
- Not modelled: the amount of fees, sanctions (not at issue), appellate
  jurisdiction.
