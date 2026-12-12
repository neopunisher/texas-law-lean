import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1497383

#date "the judgment of forfeiture was made final" (date 1988 8 16)

/-- C.C.P. art. 22.16(c)(2): no final judgment on a felony bond for 18 months. -/
def eighteenMonthWait : Measure := .waitingPeriodBeforeBondJudgment

#rules eighteenMonthWait

#claim "Art. 22.16(c)(2) is invalid under art. II § 1" :
  measureViolates eighteenMonthWait = true

#rejected "Surety: art. 22.16(c)(2) is a valid regulation of the trial court's power" :
  measureViolates eighteenMonthWait = false

end Cases.C1497383
