import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1743920

open CR.StatementsAndSuppression

#date "the statement was made" (date 1971 12 21)
def made : Day := date 1971 12 21

/-- "What were you doing at the gas station?" asked at the moment of arrest, with
the State's res gestae premise. -/
def answer : Statement :=
  { custody := { formallyArrested := true }
    spontaneousAtOffenseOrArrest := true }

#rules answer made

#claim "Miranda required exclusion" : mirandaViolated made answer = true

#claim "The unwarned answer was inadmissible even if res gestae" :
  admissibleOn made answer = false

#rejected "The trial court: admissible as res gestae of the arrest" :
  admissibleOn made answer = true

end Cases.C1743920
