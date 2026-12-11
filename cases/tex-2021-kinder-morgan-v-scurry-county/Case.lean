import TxLaw.Cases.Harness
import TxLaw.Rules.CP.TcpaMotionTimeline
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2021-kinder-morgan-v-scurry-county/case.md`, formalized. -/

namespace Cases.KinderMorganVScurryCounty

#date "the legal action was served (before the 2019 amendments; exact day not stated)" (date 2018 12 31)

/-! Days counted from service of the original petition (day 0). The opinion
gives only intervals: the motion came "110 days after service of the original
petition for judicial review, 53 days from the first amended petition, and 34
days from the second amended petition". -/

/-- The Supreme Court's trigger: the second amended petition, which first
alleged taxpayer fraud (new essential facts). -/
def timeline : CP.TcpaMotionTimeline.Timeline :=
  { actionServed := 110 - 34, motionFiled := 110 }

/-- The trial court's and court of appeals' trigger: the original petition. -/
def fromOriginal : CP.TcpaMotionTimeline.Timeline :=
  { actionServed := 0, motionFiled := 110 }

#rules timeline

#claim "Kinder Morgan's TCPA motion to dismiss was timely filed" :
  CP.TcpaMotionTimeline.s003b timeline = true

#rejected "REVERSED (trial court, court of appeals): the motion was untimely" :
  CP.TcpaMotionTimeline.s003b timeline = false

#claim "Lower courts' trigger, for comparison: more than sixty days after the original petition" :
  CP.TcpaMotionTimeline.s003b fromOriginal = false

end Cases.KinderMorganVScurryCounty
