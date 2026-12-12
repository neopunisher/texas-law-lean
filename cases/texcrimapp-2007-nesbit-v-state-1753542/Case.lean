import TxLaw.Cases.Harness
import TxLaw.Rules.GV.ComputationOfTime
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2007-nesbit-v-state-1753542/case.md`, formalized. -/

namespace Cases.C1753542

#date "community supervision was imposed" (date 1994 4 29)

/-- The day Nesbit was placed on ten years' community supervision. -/
def imposed : GV.ComputationOfTime.Date := ⟨1994, 4, 29⟩

/-- The day the State filed its motion to revoke. -/
def motion : GV.ComputationOfTime.Date := ⟨2004, 4, 29⟩

#rules imposed (10 : Nat)

#disputed "The ten-year period expired at the end of 28 April 2004"
  "§ 311.014(c), through § 311.005(12), ends ten years from 29 April 1994 on the same numerical day, 29 April 2004; the court applied a rule, which no block models, that a sentence or probation includes its first day and excludes the anniversary" :
  GV.ComputationOfTime.yearsEnd imposed 10 = ⟨2004, 4, 28⟩

#disputed "The motion to revoke filed 29 April 2004 came after the period ended"
  "Counting under § 311.014(c), 29 April 2004 is the last day of the period, not the day after it" :
  (GV.ComputationOfTime.yearsEnd imposed 10).serial < motion.serial

end Cases.C1753542
