import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2022-in-re-cleeg-6346850/case.md`, formalized. -/

namespace Cases.C6346850

open TxLaw.Rules.CP

-- The petition date is not given; see case.md.
#date "the suit was filed (approximate)" (date 2020 1 1)

def dates : CommonClaims.SuitDates := { filed := date 2020 1 1, ordered := date 2020 7 1 }

/-- Guilty pleas; concurrent seven-year sentences begun when the child was six
months old; petition seven months later: 84 - 7 = 77 months unexpired. -/
def father : CommonClaims.ParentFacts :=
  { convictedForKnowingCrime := true, monthsConfinedFromPetition := 77 }

#rules dates father

#claim "Ground (Q): knowing criminal conduct, confinement and inability to care for at least two years" :
  CommonClaims.groundProved dates father .imprisonment = true

#claim "The ground was lettered (Q) in this suit" :
  CommonClaims.letter dates .imprisonment = "Q"

#rejected "Court of appeals: ground (Q) was not proved" :
  CommonClaims.groundProved dates father .imprisonment = false

/-- Parole after 18 months, as the father's testimony would have it: no ground. -/
example : CommonClaims.groundProved dates { father with monthsConfinedFromPetition := 18 }
    .imprisonment = false := by decide

end Cases.C6346850
