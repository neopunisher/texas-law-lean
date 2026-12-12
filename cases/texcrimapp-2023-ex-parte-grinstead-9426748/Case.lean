import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CommunitySupervisionPeriods
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-ex-parte-grinstead-9426748/case.md`, formalized. -/

namespace Cases.C9426748

open TxLaw.Rules.CR

#date "community supervision was imposed (former art. 42.12 as of 2010)" (date 2010 1 1)

/-- Count 1: a third degree felony under HS chapter 481. -/
def count1 : CommunitySupervisionPeriods.Offense := { grade := .third, ch481 := true }
/-- Count 2: in fact a second degree felony under HS § 481.129(d)(1). -/
def count2 : CommunitySupervisionPeriods.Offense := { grade := .second, ch481 := true }

#rules count1

#claim "Count 1: the maximum period of community supervision was five years" :
  CommunitySupervisionPeriods.maxRegular count1 = 60

#rejected "Count 1: ten years of community supervision was authorized" :
  120 ≤ CommunitySupervisionPeriods.maxRegular count1

#claim "Count 2: ten years of community supervision was authorized; relief denied" :
  120 ≤ CommunitySupervisionPeriods.maxRegular count2

end Cases.C9426748
