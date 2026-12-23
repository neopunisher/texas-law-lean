import TxLaw.Cases.Harness
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2009-edwards-aquifer-v-chemical-lime-895141/case.md`,
formalized. -/

namespace Cases.C895141

#date "the period began to run" (date 1996 6 28)

/-- The day the Authority began operations. -/
def began : Date := ⟨1996, 6, 28⟩

/-- The day APG filed its declaration of historical use. -/
def filed : Date := ⟨1997, 1, 17⟩

#rules in GV.ComputationOfTime began (6 : Nat)

#claim "Six months from 28 June 1996 ends Saturday, 28 December 1996" :
  GV.ComputationOfTime.c began 6 = ⟨1996, 12, 28⟩ ∧
  isSaturday (GV.ComputationOfTime.c began 6).toDay = true

#claim "The filing deadline was Monday, 30 December 1996" :
  GV.ComputationOfTime.monthsDeadline noHolidays began 6 =
    some (Date.toDay ⟨1996, 12, 30⟩)

#claim "The filing of 17 January 1997 was late" :
  (GV.ComputationOfTime.monthsDeadline noHolidays began 6).map
    (fun last => decide (last < filed.toDay)) = some true

end Cases.C895141
