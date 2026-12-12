import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1970-sanchez-v-state-1720264/case.md`, formalized. -/

namespace Cases.C1720264

#date "the confession was signed" (date 1966 5 4)
def made : Day := date 1966 5 4

/-- Written confession in custody, after warnings by two justices of the peace,
on a form that printed them. -/
def confession : Statement :=
  { medium := .written, custody := { formallyArrested := true },
    warnings := { fromMagistrate := true, silent := true, usedInCourt := true, appointedLawyer := true },
    answeredAfterWarnings := true, trialBegan := some (date 1967 4 10),
    writing := { signed := true, showsWarnings := true } }

#rules confession made

#claim "The written confession was admissible" : admissibleOn made confession = true

end Cases.C1720264
