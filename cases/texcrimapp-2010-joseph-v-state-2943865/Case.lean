import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2010-joseph-v-state-2943865/case.md`. -/

namespace Cases.C2943865

#date "the statement was made" (date 2004 12 6)
def made : Day := date 2004 12 6

/-- The recorded station-house interview: warning card read on the recording and
signed, no express waiver, questions answered. -/
def interview : Statement :=
  { custody := { formallyArrested := true, atPoliceStation := true },
    warnings := Warnings.full,
    expresslyWaived := false,
    answeredAfterWarnings := true,
    recording := some {},
    offenseSection := "19.02",
    inPlaceOfDetention := true }

#rules made interview

#claim "Recorded statement admissible without an express waiver" :
  admissibleOn made interview = true

end Cases.C2943865
