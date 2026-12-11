import TxLaw.Cases.Harness
import TxLaw.Rules.CP.TcpaMotionTimeline
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2025-first-sabrepoint-v-farmland-partners/case.md`, formalized. -/

namespace Cases.FirstSabrepointVFarmlandPartners

#date "the hearing on the TCPA motion concluded" (date 2021 11 12)

/-- Only the hearing (12 November 2021) and the order (17 December 2021) are
dated; filing and service dates are not given and do not matter to the ruling
deadline. The hearing is taken to have begun and concluded the same day. -/
def timeline : CP.TcpaMotionTimeline.Timeline :=
  { hearingStarts := day 2021 11 12, hearingConcludes := day 2021 11 12,
    ruling := some (day 2021 12 17) }

/-- What the trial court's order granting the motion rests on, taken as its
findings: the claims were based on free speech (the article), and FPI did not
make a prima facie case (Sabrepoint's ground). The Supreme Court did not reach
the merits; it remanded them to the court of appeals. -/
def granted : CP.TcpaMotionTimeline.Showing :=
  { freeSpeech := true, primaFacie := false }

#rules timeline granted

#claim "The court did not rule within the thirty-day deadline (§ 27.005(a))" :
  CP.TcpaMotionTimeline.s005a timeline = false

#claim "The ruling came thirty-five days after the hearing" :
  (timeline.ruling.getD 0) - timeline.hearingConcludes = 35

#claim "The motion was overruled by operation of law (§ 27.008(a))" :
  CP.TcpaMotionTimeline.s008a timeline = true

#claim "The December 17 order granting the TCPA motion is not void: the motion stands granted" :
  CP.TcpaMotionTimeline.disposition timeline granted = .dismissed

#claim "The same, under the block's alternative reading (a late ruling takes effect)" :
  CP.TcpaMotionTimeline.dispositionLateCounts timeline granted = .dismissed

#rejected "REVERSED (court of appeals): the order was void; the motion stays denied by operation of law" :
  CP.TcpaMotionTimeline.disposition timeline granted = .deniedByOperationOfLaw

end Cases.FirstSabrepointVFarmlandPartners
