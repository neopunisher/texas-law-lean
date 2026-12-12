# Lewis v. Funderburk

- Court: Supreme Court of Texas
- Docket: 06-0518
- Decided: 11 April 2008 (253 S.W.3d 204)
- CourtListener cluster: 894979
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 1, CPRC §§ 74.351, 51.014(a)(9))

## Facts (from the opinion)

Funderburk, for his daughter, sued Dr. Lewis for negligent treatment of her
broken wrist. Lewis moved to dismiss for failure to serve an expert report;
Funderburk pointed to a thank-you-for-your-referral letter in the medical
records, which said nothing about standard of care, breach or causation. The
trial court refused to dismiss and granted a 30-day extension, during which
Funderburk served a report by a local osteopath. Lewis moved to dismiss again
and was again denied. He appealed only the second order. The Tenth Court of
Appeals dismissed the appeal for want of jurisdiction, treating the motion as
a challenge to adequacy under § 74.351(l).

## What the court decided

Reversed and remanded: the second motion, which sought dismissal and fees,
falls under § 74.351(b), so its denial may be appealed.

> "erred in concluding that it did not."

The court also held that a claimant may change experts to cure a deficiency.
It did not decide whether the first extension was proper.

Results checked:

1. The order denying the second motion to dismiss (no extension granted by that
   order) is appealable.
2. Rejected: the court of appeals' holding that it is not.

## Formalization notes

- The filing date is not given. It is after 1 September 2003 (the interlocutory
  appeal exists); 1 June 2004 is a stand-in. No claim turns on it.
- The second order: `deniesDismissal := true`, `grantsExtension := false`,
  `reportServed := true` (the osteopath's report).
- Not claimed: on the raw facts `dispose` gives `dismissedWithFees`, because
  the block treats a letter that states no opinion that the claim has merit as
  no report at all, so no extension was available and the osteopath's later
  report is not considered. The majority expressly did not reach this (Lewis
  did not appeal the extension order), so it is not tested.
- Not testable: changing experts during the extension. The block has no field
  for who wrote an earlier report, so it cannot give the other answer.
- Cluster 2834321 is the slip-opinion copy of the same decision.

Not legal advice.
