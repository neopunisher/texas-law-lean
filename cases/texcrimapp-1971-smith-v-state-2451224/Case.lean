import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2451224

open CR.StatementsAndSuppression

#date "the confession was given" (date 1969 12 19)
def made : Day := date 1969 12 19

/-- The written confession to the police chief. -/
def confession : Statement :=
  { medium := .written
    custody := { formallyArrested := true }
    warnings := { fromMagistrate := true, silent := true, usedAtTrial := true,
                  lawyerPresent := true, appointedLawyer := true }
    expresslyWaived := true }

#rules confession made

#claim "The written confession was admissible" : admissibleOn made confession = true

#claim "The warnings and waiver satisfied Miranda" : mirandaViolated made confession = false

end Cases.C2451224
