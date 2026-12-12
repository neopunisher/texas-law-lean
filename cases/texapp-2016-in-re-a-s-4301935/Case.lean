import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/texapp-2016-in-re-a-s-4301935/case.md`, formalized. -/

namespace Cases.C4301935

#date "the petition was filed" (date 2015 3 13)
def filed : Day := date 2015 3 13
/-- Stand-in: the child was twenty-two months old at trial. -/
def ordered : Day := date 2016 3 1

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- Drug use, driving under the influence with the child, lying unrousable while
the child got outside, conflict with the older daughter, and crimes. -/
def st : ParentFacts :=
  { acts := [.drugUse, .drugUse, .abuseOrNeglect, .abuseOrNeglect, .criminalConduct] }

#rules dates st

#claim "Ground (E) is established" :
  groundProved { filed := filed, ordered := ordered } st .endangeringConduct = true

#claim "Termination of S.T.'s rights may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := st,
                 bestInterestFound := true } = true

end Cases.C4301935
