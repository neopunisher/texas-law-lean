import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2388790

#date "the first confession was made" (date 1979 3 4)
def first : Day := date 1979 3 4
def second : Day := date 1979 3 19

/-- Full *Miranda* and art. 15.17 compliance was not contested; the face of the
typed statement did not show the warnings. -/
def confessionOne : Statement :=
  { medium := .written,
    custody := { formallyArrested := true },
    warnings := Warnings.full,
    answeredAfterWarnings := true,
    writing := { showsWarnings := false } }

/-- Given at the police station while he was free on bail, having come in with
his father; also without the warnings on its face. -/
def confessionTwo : Statement :=
  { medium := .written,
    custody := {},
    warnings := Warnings.full,
    answeredAfterWarnings := true,
    writing := { showsWarnings := false } }

#rules confessionOne first

#claim "First confession inadmissible: the warnings do not appear on its face" :
  admissibleOn first confessionOne = false

#claim "For that reason alone (§ 2)" :
  barsOn first confessionOne = [.writtenRequirements]

#date "the second confession was made" (date 1979 3 19)

#claim "Second confession properly admitted: not in custody" :
  admissibleOn second confessionTwo = true

end Cases.C2388790
