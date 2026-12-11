# Kinder Morgan SACROC, LP v. Scurry County

- Court: Supreme Court of Texas
- Docket: 19-1122
- Decided: 30 April 2021 (622 S.W.3d 835)
- CourtListener cluster: 4879413
- Block: `TxLaw.Rules.CP.TcpaMotionTimeline` (Civ. Prac. & Rem. Code § 27.003(b), pre-2019 text)

## Facts (from the opinion)

Scurry County taxing units appealed an appraisal review board order to district
court (petition for judicial review), alleging Kinder Morgan's mineral interests
were undervalued and omitted from the rolls for 2013–2018. A second amended
petition added an allegation that Kinder Morgan knowingly provided inaccurate
information to the appraiser to evade taxes. Kinder Morgan then moved to dismiss
under the TCPA. "The TCPA motion was filed 110 days after service of the
original petition for judicial review, 53 days from the first amended petition,
and 34 days from the second amended petition." The trial court denied it as
untimely (more than sixty days after the original petition); the court of
appeals affirmed.

## What was decided

The second amended petition's taxpayer-fraud allegations were new essential
facts, a new legal action, so "Kinder Morgan's TCPA motion to dismiss, which was
filed within sixty days after service of a legal action asserting new essential
facts", was timely. "We hold that Kinder Morgan's TCPA motion to dismiss was
timely filed." Reversed and remanded. (The jurisdictional challenge was also
rejected; not modelled.)

## Governing date

The day the § 27.003(b) period is counted from, service of the triggering
pleading. The calendar date is not stated; the suit was filed before the 2019
amendments (the opinion applies the 2011 text), so 31 December 2018 is used as
a stand-in. Only intervals are given, and the result depends only on them.

## Formalization notes

- Day 0 is service of the original petition; second amended petition served on
  day 76 (110 − 34); motion on day 110.
- `actionServed` is the second amended petition, the court's new legal action;
  the block does not decide what a "legal action" is.
- The reversed lower-court result is claimed on the Supreme Court's trigger; a
  third claim shows that on the lower courts' trigger (the original petition)
  the block agrees the motion was late, so the courts differed on the trigger
  (an input), not on the count.
- 34 days is far from 60, so weekends and holidays (Gov't Code § 311.014(b)) do
  not matter.

## Analysis

The court's result holds and the reversed result fails as expected; all are
marked stale because § 27.003 was amended by 2019 H.B. 2730 (effective
1 September 2019), which added extension "by agreement of the parties" to (b)
and narrowed (a). The 60-day count from service is unchanged and no extension
is involved, so the result should be the same under the 2011 text.
