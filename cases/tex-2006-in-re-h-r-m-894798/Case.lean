import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2006-in-re-h-r-m-894798/case.md`, formalized. -/

namespace Cases.C894798

#date "the petition was filed" (date 2004 7 6)
def filed : Day := date 2004 7 6
/-- Stand-in: the day of the trial court's order is not stated. -/
def ordered : Day := date 2005 7 1

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- Convicted and imprisoned; just under thirteen years left on the sentence. -/
def keith : ParentFacts :=
  { convictedForKnowingCrime := true, monthsConfinedFromPetition := 150 }

def suit : Termination :=
  { dates := dates, parent := keith, bestInterestFound := true, departmentSuit := false }

#rules suit dates keith

#claim "Ground (Q), imprisonment for two years or more, is established" :
  groundProved { filed := filed, ordered := ordered } keith .imprisonment = true

#claim "The ground was lettered (Q) in this suit" :
  letter { filed := filed, ordered := ordered } .imprisonment = "Q"

#claim "Termination of Keith's rights may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := keith,
                 bestInterestFound := true, departmentSuit := false } = true

#rejected "Court of appeals: confinement for two years was not shown" :
  groundProved { filed := filed, ordered := ordered } keith .imprisonment = false

end Cases.C894798
