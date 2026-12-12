# Donwerth v. Preston II Chrysler-Dodge, Inc.

- Court: Supreme Court of Texas
- Docket: C-6821 (775 S.W.2d 634)
- Decided: 5 July 1989
- CourtListener cluster: 2455468
- Block: `TxLaw.Rules.BC.DtpaDamagesAndNotice` (`feeAwards`, § 17.50(c)–(d))

## Facts (from the opinion)

The Donwerths bought a used car from Preston II in March 1983 and, sued for
defamation by Preston II, counterclaimed under the DTPA. The jury found one
misrepresentation, did not find it was made knowingly, and found in a single
answer that the Donwerths' claim was both groundless and brought in bad faith
($7,000 fees to Preston II). The trial court disregarded that answer and
expressly refused to find the action groundless. The court of appeals held the
suit groundless as a matter of law, treated the bad-faith finding as
unattacked, and awarded Preston II the $7,000. Preston II did not complain of
the trial court's failure to find harassment.

## What the court decided

Reversed. The claim was not groundless as a matter of law, and only the court,
not the jury, may find groundlessness, bad faith or harassment.

> "We hold that the court of appeals erred in holding that the Donwerths' action was groundless and brought in bad faith."

The court also said fees may be awarded on a court finding of harassment alone
(a concurrence disagreed).

Results checked:

1. No fees to Preston II on the court-level findings.
2. A bad-faith finding gives no fees when the suit is not groundless.
3. A finding of harassment alone gives the defendant fees.

## Formalization notes

- Governing date: the sale, March 1983 (the version of § 17.50(c) quoted in the
  opinion: "groundless and brought in bad faith, or brought for the purpose of
  harassment").
- `groundless := false` is the court's determination "as a matter of law". No
  block computes groundlessness, so claims 1 and 2 test only what follows from
  it for fees.
- `juryBadFaith := true` is the jury's answer; the court held it was not the
  jury's to give. `courtBadFaith := false`: no court found bad faith.
- `harassment := false`: none found, and the point was not preserved.
- `consumerPrevails := false`: the court remanded for factual sufficiency, so
  no prevailing consumer is assumed; it does not bear on the defendant's fees.
- Claim 3 is the court's statement of law, applied to bare findings; Preston II
  had not preserved harassment.
- Not modelled: who determines the findings, the test for groundlessness, and
  the preservation of cross-points.

## Analysis

Claims 1 and 3 hold. Claim 2 does not hold under today's text: the block gives
the defendant fees on bad faith alone, because § 17.50(c) now reads
"groundless in fact or law or brought in bad faith, or brought for the purpose
of harassment". The 1983 text was conjunctive, "groundless and brought in bad
faith" (changed by Acts 1995, 74th Leg., ch. 414). The court read the text it
had; the block reads the current text rightly. A dated version of § 17.50(c)
is needed; the checker marks the claims stale.
