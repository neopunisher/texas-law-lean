import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CommunitySupervisionPeriods
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-lozoya-9388792/case.md`, formalized. -/

namespace Cases.C9388792

open TxLaw.Rules.CR

#date "community supervision was imposed on the plea" (date 2013 10 7)

/-- Count 2: obtaining a controlled substance by fraud, a third degree felony
under Health and Safety Code chapter 481. -/
def count2 : CommunitySupervisionPeriods.Offense := { grade := .third, ch481 := true }

#rules count2

#claim "The maximum period of community supervision for Count 2 was five years" :
  CommunitySupervisionPeriods.maxRegular count2 = 60

#rejected "The ten years of community supervision imposed was within the maximum" :
  120 ≤ CommunitySupervisionPeriods.maxRegular count2

end Cases.C9388792
