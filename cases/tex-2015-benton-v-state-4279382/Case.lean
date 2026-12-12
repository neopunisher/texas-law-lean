import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/tex-2015-benton-v-state-4279382/case.md`. -/

namespace Cases.C4279382

#date "the statements were made in Oregon" (date 2012 1 1)
def made : Day := date 2012 1 1

/-- The Miranda warnings only: no right to terminate. -/
def oregonWarnings : Warnings :=
  { silent := true, usedInCourt := true, lawyerPresent := true, appointedLawyer := true }

/-- At his home: the warnings themselves not on the recording. -/
def atHome : Statement :=
  { custody := { formallyArrested := true },
    warnings := oregonWarnings,
    answeredAfterWarnings := true,
    recording := some { warningsOnRecording := false },
    takenBy := .otherState }

/-- The recorded second interview at the Oregon police station. -/
def atStation : Statement :=
  { atHome with
    custody := { formallyArrested := true, atPoliceStation := true },
    recording := some {},
    inPlaceOfDetention := true }

#rules made atHome

#claim "First statement admissible under § 8 even if custodial" :
  admissibleOn made atHome = true

#claim "Station-house statement admissible under § 8" :
  admissibleOn made atStation = true

end Cases.C4279382
