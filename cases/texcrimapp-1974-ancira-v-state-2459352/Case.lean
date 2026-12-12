import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2459352

open CR.StatementsAndSuppression

#date "the statements were made" (date 1972 10 8)
def made : Day := date 1972 10 8

/-- The answers in the patrol car. -/
def inCar : Statement :=
  { custody := { probableCauseManifested := true, otherRestraintSigns := true } }

/-- The heroin handed over at the officer's request. -/
def heroin : Evidence := { act := .questioning, onlyUnwarned := true }

#rules inCar made
#rules heroin made

#claim "This was custodial interrogation: Miranda was violated" :
  mirandaViolated made inCar = true

#claim "The statements were inadmissible for want of warnings" :
  admissibleOn made inCar = false

#claim "The surrendered heroin was inadmissible" : excludedOn made heroin = true

end Cases.C2459352
