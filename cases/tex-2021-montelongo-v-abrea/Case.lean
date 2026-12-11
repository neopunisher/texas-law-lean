import TxLaw.Cases.Harness
import TxLaw.Rules.CP.TcpaMotionTimeline
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2021-montelongo-v-abrea/case.md`, formalized. -/

namespace Cases.MontelongoVAbrea

#date "the amended petition (the new legal action) was served" (date 2019 1 22)

/-- The amended petition was filed on 22 January 2019; the opinion does not give
its service date, only that the motion came "within sixty days after he was
served with the amended petition". Service on the filing day is assumed. -/
def timeline : CP.TcpaMotionTimeline.Timeline :=
  { actionServed := day 2019 1 22, motionFiled := day 2019 3 25 }

#rules timeline

#claim "The TCPA motion (25 March 2019) to dismiss the new claims was timely" :
  CP.TcpaMotionTimeline.s003b timeline = true

#rejected "REVERSED (court of appeals): the motion to dismiss the new claims was untimely" :
  CP.TcpaMotionTimeline.s003b timeline = false

/-! ### The same 60 days under Gov't Code § 311.014 -/

def amendedServed : GV.ComputationOfTime.Date := ⟨2019, 1, 22⟩
def motionFiled : GV.ComputationOfTime.Date := ⟨2019, 3, 25⟩

#rules amendedServed

#claim "§ 311.014(a)–(b): the 60th day (Saturday 23 March 2019) rolls to Monday 25 March" :
  GV.ComputationOfTime.daysDeadline (fun _ => false) amendedServed 60 = some motionFiled.serial

end Cases.MontelongoVAbrea
