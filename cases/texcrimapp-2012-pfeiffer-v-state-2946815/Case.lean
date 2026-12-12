import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2946815

#date "the judgment the defendant appealed (day not stated)" (date 2010 12 1)

/-- Stands in for the judgment date, which the opinion does not give. -/
def judgment : Day := date 2010 12 1

/-- The State's cross-issue: a notice of appeal of its own was not filed. The
order kind is not used by the rule run here. -/
def suppressionDenial : Order := { kind := .otherRuling }

#rules suppressionDenial judgment

#claim "The State may raise the cross-point in the defendant's appeal without its own notice" :
  mayRaiseCrossPoint judgment (convicted := true) (defendantAppeals := true) = true

#rejected "Court of appeals: no jurisdiction over the State's cross-issue" :
  mayRaiseCrossPoint judgment (convicted := true) (defendantAppeals := true) = false

end Cases.C2946815
