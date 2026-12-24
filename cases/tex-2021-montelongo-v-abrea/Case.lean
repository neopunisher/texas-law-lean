import TxLaw.Cases.Harness
import TxLaw.Rules.CP.TcpaMotionTimeline
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2021-montelongo-v-abrea/case.md`, formalized. -/

namespace Cases.MontelongoVAbrea

#date "the amended petition (the new legal action) was served" (date 2019 1 22)

/-- The amended petition was filed on 22 January 2019; the opinion does not give
its service date, only that the motion came "within sixty days after he was
served with the amended petition". Service on the filing day is assumed.

`day y m d` numbers days from the calendar's own day 0, so `day0` is `⟨0⟩`;
that lets § 311.014(b) see weekends. No legal holiday is supplied. -/
def timeline : CP.TcpaMotionTimeline.Timeline :=
  { actionServed := day 2019 1 22, motionFiled := day 2019 3 25, day0 := some ⟨0⟩ }

-- The calendar of `day0`: the plain 60th day, 23 March 2019, is a Saturday.
example : weekday (day 2019 3 23) = 5 := by decide

#rules timeline

#claim "The TCPA motion (25 March 2019) to dismiss the new claims was timely" :
  CP.TcpaMotionTimeline.s003b timeline = true

#rejected "REVERSED (court of appeals): the motion to dismiss the new claims was untimely" :
  CP.TcpaMotionTimeline.s003b timeline = false

/-! ### The same 60 days under Gov't Code § 311.014 -/

def amendedServed : Date := ⟨2019, 1, 22⟩
def motionFiled : Date := ⟨2019, 3, 25⟩

#rules in GV.ComputationOfTime amendedServed

#claim "§ 311.014(a)–(b): the 60th day (Saturday 23 March 2019) rolls to Monday 25 March" :
  GV.ComputationOfTime.daysDeadline (fun _ => false) amendedServed 60 = some motionFiled.toDay

end Cases.MontelongoVAbrea
