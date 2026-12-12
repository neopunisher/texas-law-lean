import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2392163

open CR.StatementsAndSuppression

#date "the statement was made" (date 1976 2 12)
def made : Day := date 1976 2 12

/-- "Whose pistol is it?" asked in the patrol car after the search found it. -/
def answer : Statement :=
  { custody := { formallyArrested := true }
    assertsFactAboutOffense := true
    factFoundTrue := true
    factAlreadyKnown := true }

#rules answer made

#claim "The answer led to no evidence: inadmissible as an oral confession under art. 38.22" :
  Bar.custodialConfession1965 ∈ statutoryBars made answer

#claim "The unwarned answer violated Miranda" : mirandaViolated made answer = true

#claim "The answer was inadmissible" : admissibleOn made answer = false

#rejected "The State: admissible as res gestae of the arrest" :
  admissibleOn made { answer with spontaneousAtOffenseOrArrest := true } = true

end Cases.C2392163
