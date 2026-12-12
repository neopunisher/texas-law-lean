import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2003-nonn-v-state-1427754/case.md`. -/

namespace Cases.C1427754

#date "the Chicago statement was made" (date 1995 1 1)
def made : Day := date 1995 1 1

/-- The statement written at a Chicago police station: warnings given (the right
to terminate only orally), signed; the face lacks one warning. -/
def chicago : Statement :=
  { medium := .written,
    custody := { formallyArrested := true, atPoliceStation := true },
    warnings := Warnings.full,
    answeredAfterWarnings := true,
    writing := { showsWarnings := false },
    takenBy := .otherState,
    offenseSection := "19.03",
    inPlaceOfDetention := true }

def texasMade : Day := date 1995 2 1

/-- The videotaped statement in Texas about a month later. -/
def texasVideo : Statement :=
  { custody := { formallyArrested := true },
    warnings := Warnings.full,
    expresslyWaived := true,
    recording := some {},
    offenseSection := "19.03" }

#rules made chicago

#claim "The Chicago written statement did not conform to art. 38.22" :
  barsOn made chicago = [.writtenRequirements]

#claim "The Chicago statement met the criteria of Miranda" :
  mirandaViolated made chicago = false

#claim "The Texas videotaped statement conformed to art. 38.22" :
  admissibleOn texasMade texasVideo = true

end Cases.C1427754
