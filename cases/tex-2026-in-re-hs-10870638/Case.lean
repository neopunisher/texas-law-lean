import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-in-re-hs-10870638/case.md`, formalized. -/

namespace Cases.C10870638

open TxLaw.Rules.CP

#date "the suit was filed (approximate)" (date 2022 10 1)

def dates : CommonClaims.SuitDates := { filed := date 2022 10 1, ordered := date 2023 9 30 }

/-- The May 2022 assault on the mother, and self-harm with the children there. -/
def father : CommonClaims.ParentFacts :=
  { acts := [.domesticViolence, .otherEndangering, .otherEndangering] }

/-- The jury's best-interest finding, upheld for the father. -/
def suit : CommonClaims.Termination :=
  { dates := dates, parent := father, bestInterestFound := true }

#rules suit dates father

#claim "Father: ground (E), endangering conduct, is established" :
  CommonClaims.groundProved dates father .endangeringConduct = true

#claim "Father: termination of parental rights is affirmed" :
  CommonClaims.mayTerminate suit = true

end Cases.C10870638
