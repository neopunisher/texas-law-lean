import TxLaw.Cases.Harness
import TxLaw.Rules.CP.ExemplaryDamagesCap
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.ExemplaryDamagesCap

/-! The facts of `cases/tex-2014-waste-management-v-tds-2831368/case.md`, formalized. -/

namespace Cases.C2831368

#date "the suit was filed (1997; day not given)" (date 1997 1 1)

/-- The verdict's compensatory findings, reputation damages counted as noneconomic. -/
def verdict : Claim :=
  { findings := { economic := 450_592_03, noneconomic := 5_000_000_00 } }

/-- TDS's contention: the $5,000,000 counted as economic damages. -/
def asEconomic : Claim :=
  { findings := { economic := 450_592_03 + 5_000_000_00 } }

/-- What survived on appeal: the remediation costs only. -/
def surviving : Claim :=
  { findings := { economic := 450_592_03 } }

#rules verdict
#rules surviving

#claim "Cap with reputation damages as noneconomic: the trial court's $1,651,184.06" :
  limited verdict 20_000_000_00 = 1_651_184_06

#rejected "TDS: reputation damages are economic, so the cap is $10,901,184.06" :
  limit verdict = some 10_901_184_06

#rejected "The $1,651,184.06 award still stands after the reputation damages fall" :
  withinLimit surviving 1_651_184_06 = true

-- Not a holding (the Court remanded): the cap on the surviving findings.
#claim "On the surviving findings the cap is $901,184.06" :
  limit surviving = some 901_184_06

end Cases.C2831368
