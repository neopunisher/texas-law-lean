import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2015-dads-v-cannon-5445153/case.md`, formalized. -/

namespace Cases.C5445153

#date "suit filed (stand-in: after September 2003)" (date 2004 3 1)

def tortClaim : ElectionFacts :=
  { filed := date 2004 3 1, theory := .commonLawTort, sued := .bothAtOnce,
    unitMovedToDismiss := true }

def federal1983 : ElectionFacts :=
  { filed := date 2004 3 1, theory := .federalClaim, sued := .bothAtOnce,
    unitMovedToDismiss := true }

#rules tortClaim
#rules federal1983

#claim "The employees are dismissed from the common-law tort claims" :
  employeeDismissed tortClaim = true

#claim "Subsection (e) does not dismiss the employees from the § 1983 claims" :
  employeeDismissed federal1983 = false

#rejected "The Department: the filed motion dismisses the employees from the § 1983 claims too" :
  employeeDismissed federal1983 = true

end Cases.C5445153
