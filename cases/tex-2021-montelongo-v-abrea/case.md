# Montelongo v. Abrea

- Court: Supreme Court of Texas
- Docket: 19-1112
- Decided: 30 April 2021 (622 S.W.3d 290)
- CourtListener cluster: 4879416
- Blocks: `TxLaw.Rules.CP.TcpaMotionTimeline` (Civ. Prac. & Rem. Code § 27.003(b));
  `TxLaw.Rules.GV.ComputationOfTime` (Gov't Code § 311.014)

## Facts (from the opinion)

Abrea sued Montelongo on 17 July 2018 (DTPA, negligence, negligent
misrepresentation). On 22 January 2019 Abrea filed a first amended petition
adding fraud, conspiracy, fraudulent concealment and breach of contract on the
same essential facts. "On March 25, 2019, within sixty days after he was served
with the amended petition, Montelongo filed a TCPA dismissal motion" directed at
the new claims. The trial court denied it; the court of appeals affirmed,
holding the deadline ran from service of the original petition.

## What was decided

"We hold that Abrea's amended petition asserting new legal claims asserted new
'legal actions' and thus triggered a new sixty-day period for Montelongo to file
a motion to dismiss those new claims ... The court of appeals thus erred in
holding that Montelongo's motion to dismiss those new claims was untimely."
Reversed and remanded. The court notes the 2019 amendments came after suit and
"did not affect the provisions at issue here".

## Governing date

The day the 60-day period of § 27.003(b) is counted from: service of the
amended petition, 22 January 2019 (the filing date; see notes).

## Formalization notes

- `actionServed` is the amended petition (the court's "new legal action"),
  which is the point of the case; the block takes the triggering service as an
  input and does not decide what a "legal action" is (§ 27.001(6)).
- The service date of the amended petition is not stated. It is taken as the
  filing date, 22 January 2019. If service was on 24 January or later, the
  block's plain count would also make the motion timely.
- No extension (`motionExtension := 0`); hearing and ruling dates not needed.
- The reversed court-of-appeals result is claimed on the Supreme Court's
  trigger (the amended petition).

## Analysis

The court's result **fails** (reported stale, see below): with service on 22
January 2019, the block's 60th day is 23 March 2019, and the motion was filed
on 25 March, 62 days later. So the reversed result ("untimely") holds.

This is the block's day count, not the court's reading. 23 March 2019 was a
Saturday. Gov't Code § 311.014(b), which the Code Construction Act applies to
the Civil Practice and Remedies Code (§ 1.002), extends a period whose last day
is a Saturday or Sunday to the next business day, Monday 25 March; the
`ComputationOfTime` claim proves exactly that. `TcpaMotionTimeline` counts
plain whole days (`s003bDeadline` is "the 60th day after the date of service
... plus any extension") and does not apply § 311.014(b) or Tex. R. Civ. P. 4.
Either the service date was later than the filing date (unknown), or the block
should compose its deadlines with `GV.ComputationOfTime.daysDeadline`.

Stale: § 27.003 was amended by 2019 H.B. 2730 (effective 1 September 2019, for
actions filed on or after that day), which added extension "by agreement of the
parties" to (b). No extension was claimed here, so the amendment does not change
the result; a dated rule would let the claim be checked without the stale mark.
The GV claim is marked stale by 2025 H.B. 229 amending § 311.005, which does not
affect the day count.
