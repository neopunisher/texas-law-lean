import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `cases/texcrimapp-1997-anson-v-state-1785330/case.md`, formalized. -/

namespace Cases.C1785330

#date "the trial (stand-in day)" (date 1992 1 1)

/-- All peremptories used, the three jurors struck, no more requested. -/
def steps : Preservation :=
  { usedAllPeremptories := true, askedForMore := false, refusedMore := false,
    objectionableJurorSat := true }

#rules steps

#claim "No harm shown: additional challenges were never requested" :
  preserved steps = false

end Cases.C1785330
