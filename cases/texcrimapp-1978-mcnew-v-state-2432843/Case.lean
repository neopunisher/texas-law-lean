import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-mcnew-v-state-2432843/case.md`, formalized. -/

namespace Cases.C2432843

open Theft

#date "the plea of guilty, standing for the offense date (20 May 1976)" (date 1976 5 20)

/-- One head of cattle. The value is not stated; see the formalization notes. -/
def cow : Theft.Facts :=
  { value := 500_00, livestock := some { kind := .cattle, head := 1, singleTransaction := true } }

#rules cow

#claim "Theft of one head of cattle is a third degree felony" :
  grade cow = .third

#claim "The grade does not turn on the unstated value (any figure under $150,000)" :
  grade { cow with value := 149_999_99 } = .third

#claim "Ten years is within the range: two to ten years" :
  minConfinement (grade cow) = .years 2 ∧ maxConfinement (grade cow) = .years 10

end Cases.C2432843
