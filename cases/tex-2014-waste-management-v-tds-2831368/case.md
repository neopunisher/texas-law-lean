# Waste Management of Texas, Inc. v. Texas Disposal Systems Landfill, Inc.

- Court: Supreme Court of Texas
- Docket: 12-0522
- Decided: 9 May 2014
- CourtListener cluster: 2831368
- Block: `TxLaw.Rules.CP.ExemplaryDamagesCap`

## Facts (from the opinion)

In 1995 WMT anonymously published an "Action Alert" about TDS's landfills. TDS
sued for defamation in 1997. The jury awarded $450,592.03 in remediation
expenses, $0 lost profits, $5,000,000 for injury to reputation and $20,000,000
exemplary damages on a finding of malice. The trial court applied the cap,
treating reputation damages as noneconomic, and rendered $1,651,184.06 in
exemplary damages.

## What the court decided

Injury to reputation is noneconomic for § 41.008(b), so the trial court
classified it rightly. But no evidence supported the $5,000,000, so the
exemplary award had to be recalculated; TDS keeps $450,592.03 in actual
damages and only nominal damages for reputation.

> "Such recovery is a non-economic injury for purposes of the statutory cap on
> exemplary damages in the pre-2003 version of the Civil Practice and Remedies
> Code."

Results checked:

1. With reputation damages as noneconomic, the cap on the verdict is
   $1,651,184.06 (the trial court's figure, approved on the classification).
2. TDS's contention that reputation damages are economic, which would give a
   cap of $10,901,184.06, rejected.
3. Once the reputation damages fall, the $1,651,184.06 award can no longer
   stand.

## Formalization notes

- Governing date: the 1997 filing date (the publication was in 1995).
- Economic or noneconomic is an input of the block (`Findings`); it does not
  decide the classification (the pre-2003 § 41.001(4)). Claims 1 and 2 test
  only the arithmetic of (b)(1) and (2) on each classification, including the
  $750,000 limit on the noneconomic part. The classification itself is not
  tested.
- The $450,592.03 remediation costs are taken as economic damages: out-of-pocket
  expenses, not disputed as such.
- Nominal damages for reputation are taken as zero.
- The Court did not state the new cap; it remanded. Claim 4 records what the
  block gives on the surviving findings and is not a holding.
- No conduct in § 41.008(c) is alleged (libel is not listed).
- Interest (§ 304.005(b) extensions) was remanded and not applied.

Not legal advice.
