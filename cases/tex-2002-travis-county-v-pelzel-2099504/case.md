# Travis County v. Pelzel & Associates, Inc.

- Court: Supreme Court of Texas
- Decided: 9 May 2002 (rehearing overruled 27 June 2002)
- Docket / cite: 77 S.W.3d 246
- CourtListener cluster: 2099504

## Facts (from the opinion)

Pelzel built an office building for Travis County; the county withheld $5,500 as
liquidated damages. Pelzel presented a claim to the commissioners court under
Local Government Code § 89.004 and then sued. The trial court denied the county's
plea to the jurisdiction; the court of appeals affirmed, with one justice
concurring, on waiver by conduct and on § 89.004.

## What the court held

The justices below disagreed on whether § 89.004 waives immunity, giving
jurisdiction over the interlocutory appeal. Waiver must be "clear and
unambiguous" (Gov't Code § 311.034); § 89.004 only requires presentment before
suit and does not waive immunity, and neither did the county's conduct.
Dismissed for want of jurisdiction.

> "This statutory language does not clearly and unambiguously waive immunity from suit."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Pelzel sued while the presentment statute was still § 81.041, so before 1999; the order day is a stand-in.
- `dissent := true`: footnote 2 says the court of appeals justices disagreed on a material question (the opinion below had a concurrence).
- `saysWaived := false`: § 89.004(a), as quoted, says a person may not sue without presenting the claim; it has no words of waiver.
- `readableWithImmunityKept := true`: a presentment condition still has work to do in suits the Legislature permits (chapter 107 consent). This flag is a reading of the statute and is close to the answer; the waiver claim is a weak test for that reason.
- Not modelled: waiver by conduct.

Not legal advice.

## Analysis

The three claims hold. The checker marks the waiver claim *stale* because
§ 311.034 was amended in 2005 and `waivesImmunity` takes no date. That
amendment added the sentence on statutory prerequisites; the clear-and-unambiguous
standard the claim tests is the one the court applied.
