import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2023-in-re-rjg-9452857/case.md`, formalized. -/

namespace Cases.C9452857

open TxLaw.Rules.CP

-- Petition and order dates are not given; see case.md.
#date "the suit was filed (approximate)" (date 2020 1 1)

def dates : CommonClaims.SuitDates := { filed := date 2020 1 1, ordered := date 2021 10 1 }

/-- One written requirement not shown met (the class certificates, and classes
taken elsewhere with the Department's approval); undisputed removal and time in
conservatorship. -/
def mother : CommonClaims.ParentFacts :=
  { missedCourtOrderedTasks := true, noncomplianceTrivial := true,
    monthsInConservatorship := 14, removedForAbuseOrNeglectUnder262 := true }

def suit : CommonClaims.Termination :=
  { dates := dates, parent := mother, bestInterestFound := true }

#rules suit dates mother

#claim "Ground (O) is not established: the noncompliance was too trivial" :
  CommonClaims.groundProved dates mother .courtOrderNoncompliance = false

#claim "The mother's rights may not be terminated" :
  CommonClaims.mayTerminate suit = false

end Cases.C9452857
