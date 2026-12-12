# Franka v. Velasquez

- Court: Supreme Court of Texas
- Citation: 332 S.W.3d 367 (Tex. 2011); No. 07-0131
- Date: 21 January 2011
- CourtListener cluster: 895288

## Facts (from the opinion)

- Parents sued two doctors, a faculty member and a resident at a state health
  science center, over a birth injury. They did not sue the Center.
- Each doctor moved for summary judgment under § 101.106(f) of the Tort Claims
  Act. The trial court denied the motions; the court of appeals affirmed.

## What the court held (the part checked)

The interlocutory appeal lay under § 51.014(a): the motions asserted immunity.
The Supreme Court had jurisdiction because the court of appeals' decision
conflicted with *Sykes*, *Bossley* and *Newman*. On the merits it reversed.

> "By moving for summary judgment on section 101.106(f), defendants were asserting claims of governmental immunity."

Results checked:

1. The denial was appealable under § 51.014(a)(5).
2. The Supreme Court had jurisdiction of the interlocutory appeal.
3. Without the conflict (no dissent being shown), it would not have had it.

## Formalization notes

- Block: `CP.AppellateJurisdiction`.
- The signing and filing days are not in the opinion. Section 101.106(f) is the
  2003 text, so the suit was filed after 1 September 2003; 2 January 2004 and
  1 June 2005 are placeholders.
- A § 101.106(f) motion is `grounds.individualImmunity` (the field's docstring
  counts § 101.106), and each doctor is `movant := .publicServant`. The court's
  second reason (under (f) the suit is against the employee in an official
  capacity) would point to `.officialCapacity`; the order is appealable either
  way, under (a)(8) instead of (a)(5). The claim follows the court, which
  quoted the individual-immunity subdivision.
- Claim 2 takes the conflict the court found as a fact. It tests only that a
  conflict lifts the finality of an interlocutory appeal, not whether the
  decisions conflict.
- Not modelled: the construction of § 101.106(f); Reddy's employee status.

## Analysis

All claims agree with the block.
