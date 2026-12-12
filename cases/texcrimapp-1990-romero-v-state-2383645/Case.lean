import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2383645

#date "the statements were made" (date 1987 7 20)
def made : Day := date 1987 7 20

/-- At his door at night: officers told him two men identified him as the
stabber, and that he had to go downtown. No warnings yet; no recording. -/
def atDoor : Custody := { toldNotFreeToLeave := true, probableCauseManifested := true }

/-- "I stabbed him." The police had already been told that he did. -/
def stabbedHim : Statement :=
  { prompt := .confrontation,
    custody := atDoor,
    assertsFactAboutOffense := true,
    factFoundTrue := true,
    factAlreadyKnown := true }

/-- That the knife he produced was the one. No test or other evidence ever
showed that it was. -/
def thatKnife : Statement :=
  { custody := atDoor,
    assertsFactAboutOffense := true,
    factFoundTrue := false }

#rules thatKnife made

#claim "The oral admission of the stabbing was properly suppressed" :
  admissibleOn made stabbedHim = false

#claim "The identification of the knife was properly suppressed" :
  admissibleOn made thatKnife = false

#rejected "Court of Appeals: producing the knife let the oral confession in under § 3(c)" :
  statutoryBars made thatKnife = []

end Cases.C2383645
