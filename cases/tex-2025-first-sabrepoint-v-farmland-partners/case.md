# First Sabrepoint Capital Management, L.P. v. Farmland Partners Inc.

- Court: Supreme Court of Texas
- Docket: 23-0634
- Decided: 25 April 2025
- CourtListener cluster: 10603744
- Block: `TxLaw.Rules.CP.TcpaMotionTimeline` (Civ. Prac. & Rem. Code §§ 27.005(a), 27.008(a))

## Facts (from the opinion)

Farmland Partners (FPI), a Colorado REIT, sued a Dallas hedge fund (First
Sabrepoint) and two employees in Texas state court over an allegedly defamatory
short-seller article, after a Colorado federal court dismissed for want of
personal jurisdiction (26 February 2021). Sabrepoint moved to dismiss under the
TCPA (the claims were based on free speech; FPI could not make a prima facie
case; later also collateral estoppel) and moved for summary judgment. "The
court heard the TCPA motion on November 12, 2021, but did not rule within the
thirty-day deadline ... Rather, on December 17, thirty-five days after the
hearing on the TCPA motion, it granted both the TCPA motion and the motion for
summary judgment." The court of appeals held the order granting the TCPA motion
void because the motion had already been overruled by operation of law.

## What was decided

Following *In re Panchakarla* (2020): the statute's consequence for a late
ruling is that "the motion is overruled by operation of law", but it "nowhere
limits the trial court's authority to revisit that ruling". "The trial court's
ruling on Sabrepoint's TCPA motion came only five days after the expiration of
Section 27.005(a)'s deadline to rule. At that time, no final judgment was in
place, and Sabrepoint had not appealed." The court of appeals "erred in holding
that the order granting the TCPA motion was void"; reversed and remanded for it
to review the TCPA ruling on the merits. (Summary judgment on collateral
estoppel was correctly reversed; not modelled.)

## Governing date

The day § 27.005(a)'s ruling period runs from: the hearing, 12 November 2021.
The Texas suit was filed in 2021, after the 2019 amendments took effect, so the
current text applies.

## Formalization notes

- Hearing begun and concluded on 12 November 2021 (one day, as the opinion
  describes it); ruling 17 December 2021. Filing, service and notice dates are
  not stated and do not bear on the ruling deadline; they are left at 0, so
  the block's hearing-timeliness rules (§ 27.004) say nothing meaningful here.
- `Showing`: the trial court's order rests on the claims being based on free
  speech and on FPI's failure to make a prima facie case (Sabrepoint's motion).
  These are the trial court's implicit findings, not the Supreme Court's; the
  merits were remanded. They are needed only so that `disposition` has a
  ruling to give effect to.

## Analysis

The court's main holding **fails** under the block's `disposition`: the rules
give `deniedByOperationOfLaw`, and the reversed court-of-appeals result (order
void, motion stays denied) holds. This is the block's documented reading of an
open question, not a formalization error. `s008a`'s docstring: "**A choice:** a
ruling after the deadline does not undo the denial (`late_ruling_readings_differ`)",
and the open question "Does a ruling made after the § 27.005(a) deadline
displace the denial by operation of law under § 27.008(a)?" is answered "No; the
motion stays denied by operation of law (`s008a`, `disposition`)".

The Supreme Court answered it the other way (for a trial court that still has
plenary power and before any appeal): the late order granting the motion is
effective. The block's alternative, `dispositionLateCounts`, matches the court,
and the claim under it is proved. The block should take *Panchakarla* (2020)
and this case as settling that question, perhaps with the plenary-power and
no-appeal conditions the court relied on, which the block has no fields for.

## Block change since the analysis above (December 2026)

`disposition` now gives effect to a late ruling, following this case
(`CaseLaw.lateRuling_ruling`), and the reading the court rejected is kept as
`dispositionLateVoid`. All claims are proved. The block still tracks no appeal
or final judgment, the conditions the court mentioned.
