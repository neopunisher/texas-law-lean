import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1566507

open CR.StatementsAndSuppression

#date "the statements were made (the arrest)" (date 1967 4 10)
def made : Day := date 1967 4 10

/-- "I'm glad you got me", at the moment of arrest, after being told he was under
arrest and that what he said might be used against him. -/
def glad : Statement :=
  { prompt := .volunteered
    custody := { formallyArrested := true }
    warnings := { usedAtTrial := true }
    spontaneousAtOffenseOrArrest := true }

#rules glad made

#claim "The statements blurted at the arrest are admissible" :
  admissibleOn made glad = true

#claim "Volunteered at the arrest, they needed no Miranda warnings" :
  mirandaViolated made glad = false

end Cases.C1566507
