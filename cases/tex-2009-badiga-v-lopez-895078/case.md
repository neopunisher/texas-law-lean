# Badiga v. Lopez

- Court: Supreme Court of Texas
- Docket: 05-0801
- Decided: 9 January 2009 (274 S.W.3d 681)
- CourtListener cluster: 895078
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 1, CPRC §§ 74.351, 51.014(a)(9))

## Facts (from the opinion)

Lopez filed a health care liability claim against Dr. Badiga on 24 October
2003, alleging that he perforated her colon during a colonoscopy. The report
was due 23 February 2004. She served none by then; her counsel had earlier sent
medical records to Badiga's insurer. Badiga moved to dismiss. On 18 May the
trial court extended the deadline to 18 June without ruling on the motion.
Lopez served Dr. Guerrero's report on 8 June. Badiga filed a second motion,
incorporating the first; on 10 August it was denied. The court of appeals
dismissed his appeal as directed at the extension.

## What the court decided

Reversed and remanded to the court of appeals to decide the merits.

> "A provider may pursue an interlocutory appeal of the denial of a motion to
> dismiss when no expert report has been timely served, whether or not the
> trial court grants an extension of time."

Results checked:

1. The report was due 23 February 2004.
2. The denial is appealable although an extension was granted, no report having
   been timely served.
3. Rejected: that the extension makes the order unappealable.

## Formalization notes

- The 120th day after 24 October 2003 is Saturday 21 February 2004; the block's
  Gov't Code § 311.014(b) rollover gives Monday 23 February, the court's date.
- `denialAppealable`: `reportServed := false` means none within the statutory
  period, which the block computes here (`curableReports` is empty).
- Medical records sent to an insurer are not entered as a report.
- Not claimed: whether the motion must be granted. The court remanded that. On
  these facts `dispose` gives `dismissedWithFees`.
- Cluster 2834680 is Justice Brister's dissent in the same decision.

Not legal advice.
