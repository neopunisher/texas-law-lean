import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-williams-v-state-1797520/case.md`, formalized. -/

namespace Cases.C1797520

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the statement was made" (date 1974 12 11)
def made : Day := date 1974 12 11

def statement : Statement :=
  { medium := .written, listener := .peaceOfficer, prompt := .expressQuestion,
    custody := { formallyArrested := true, atPoliceStation := true },
    warnings := { Warnings.full with fromMagistrate := true },
    understood := true, answeredAfterWarnings := true,
    writing := { signed := true, showsWarnings := true, showsWaiver := false },
    offenseSection := "19.02", inPlaceOfDetention := true }

#rules statement made

#claim "The written statement was properly admitted" : admissibleOn made statement = true

#claim "Neither art. 38.22, voluntariness, Miranda nor an invocation keeps it out" :
  barsOn made statement = []

end Cases.C1797520
