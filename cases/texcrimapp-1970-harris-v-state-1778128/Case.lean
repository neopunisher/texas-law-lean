import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1778128

open CR.StatementsAndSuppression

#date "the statements were made" (date 1967 1 15)
def made : Day := date 1967 1 15

def warned : Warnings :=
  { fromMagistrate := true, silent := true, usedAtTrial := true, lawyerPresent := true,
    appointedLawyer := true }

/-- The typed confession, signed at about 1:29 p.m. -/
def written : Statement :=
  { medium := .written
    custody := { formallyArrested := true }
    warnings := warned
    expresslyWaived := true }

/-- The conversation on the drive, which led to the knife. -/
def knife : Statement :=
  { custody := { formallyArrested := true }
    warnings := warned
    answeredAfterWarnings := true
    assertsFactAboutOffense := true
    factFoundTrue := true }

#rules written made
#rules knife made

#claim "The written confession was admissible" : admissibleOn made written = true

#claim "The earlier oral confession that led to the knife was admissible" :
  admissibleOn made knife = true

end Cases.C1778128
