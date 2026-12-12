import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1563012

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the retrial (voir dire rulings)" (date 1986 1 1)

/-- What the defense did after the challenge to Johnson was overruled. -/
def afterDenial : Preservation :=
  { clearSpecificChallenge := true, usedAllPeremptories := true, askedForMore := true,
    refusedMore := true, objectionableJurorSat := true }

#rules afterDenial

#claim "The error from the denied challenge was preserved" :
  preserved afterDenial = true

end Cases.C1563012
