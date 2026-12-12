import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-1995-thomas-v-oldham-2457165/case.md`, formalized. -/

namespace Cases.C2457165

#date "suits filed (stand-in: not stated)" (date 1990 6 1)

/-- Thomas and McNeal sued Oldham and the City; judgment against both. -/
def oldham : ElectionFacts :=
  { filed := date 1990 6 1, sued := .bothAtOnce, withinScope := true,
    judgmentForOrAgainstUnit := true }

/-- Spinks sued Gibson and the Town; judgment against both. -/
def gibson : ElectionFacts :=
  { filed := date 1990 6 1, sued := .bothAtOnce, withinScope := true,
    judgmentForOrAgainstUnit := true }

#rules oldham
#rules gibson

#claim "Oldham: the judgment against the City bars the simultaneous judgment against him" :
  employeeDismissed oldham = true

#claim "Gibson: the judgment against the Town bars the judgment against him" :
  employeeDismissed gibson = true

#rejected "Corpus Christi Court of Appeals: concurrent judgments are not barred" :
  employeeDismissed gibson = false

#claim "The bar protects the employee; the judgment against the unit stands" :
  unitBarred oldham = false

end Cases.C2457165
