import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1967-charles-v-state-2412261/case.md`, formalized. -/

namespace Cases.C2412261

#date "the confession" (date 1966 3 17)
def confessed : Day := date 1966 3 17

/-- The magistrate's warning of 11 March and the district attorney's of 17 March. -/
def warned : Warnings :=
  { silent := true
    usedAtTrial := true
    usedInCourt := true
    appointedLawyer := true
    fromMagistrate := true }

/-- The written confession in Dallas, six days after the magistrate's warning. -/
def confession : Statement :=
  { medium := .written, listener := .policeAgent, prompt := .expressQuestion,
    custody := { formallyArrested := true },
    warnings := warned,
    understood := true, answeredAfterWarnings := true,
    -- tried in August 1966; the day is a stand-in
    trialBegan := some (date 1966 8 1),
    writing := { signed := true, showsWarnings := true, showsWaiver := false } }

#rules confession confessed

#claim "Former art. 38.22 did not bar the confession" :
  statutoryBars confessed confession = []

#claim "The confession was admissible" :
  admissibleOn confessed confession = true

end Cases.C2412261
