import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2021-in-re-jfg-4885461/case.md`, formalized. -/

namespace Cases.C4885461

open TxLaw.Rules.CP

-- The petition date is not given; it followed the May 2017 crash.
#date "the suit was filed (approximate)" (date 2017 6 1)

def dates : CommonClaims.SuitDates := { filed := date 2017 6 1, ordered := date 2019 9 30 }

/-- Possession of a controlled substance (2009), sale of marijuana (2009) and
robbery, each with prison or probation. -/
def father : CommonClaims.ParentFacts :=
  { acts := [.criminalConduct, .criminalConduct, .criminalConduct] }

/-- The trial court found best interest; the father did not contest it. -/
def suit : CommonClaims.Termination :=
  { dates := dates, parent := father, bestInterestFound := true }

#rules suit dates father

#claim "Ground (E), endangering conduct, is established by the criminal conduct and its imprisonment" :
  CommonClaims.groundProved dates father .endangeringConduct = true

#claim "Termination of the father's rights is affirmed" :
  CommonClaims.mayTerminate suit = true

end Cases.C4885461
