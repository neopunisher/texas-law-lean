import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2947161

#date "the DNA evidence was excluded orally" (date 2010 1 20)
def ruled : Day := date 2010 1 20

/-- The oral exclusion of the DNA evidence; no written order was signed. -/
def ruling : Order := { kind := .grantsSuppression, signedInWriting := false }

/-- The State's interlocutory notice of 25 January 2010, certification
assumed. -/
def notice : Notice := { filed := date 2010 1 25, certified := some (date 2010 1 25) }

#rules ruling notice ruled

#claim "No State appeal from an oral ruling excluding evidence" :
  mayAppeal ruled ruling notice = false

end Cases.C2947161
