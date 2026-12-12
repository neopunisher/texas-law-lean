import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2005-in-re-j-l-5278379/case.md`, formalized. -/

namespace Cases.C5278379

#date "the suit was filed" (date 2000 6 1)
def filed : Day := date 2000 6 1
/-- Stand-in: the day of the trial court's order is not stated. -/
def ordered : Day := date 2002 1 1

def dates : SuitDates := { filed := filed, ordered := ordered }

/-- The belt spanking (1998), the rough handling and the confrontation (April
2000), and the delays in getting medical care (December 1998, May 2000). -/
def bettina : ParentFacts :=
  { acts := [.abuseOrNeglect, .abuseOrNeglect, .domesticViolence, .abuseOrNeglect,
             .abuseOrNeglect] }

def suit : Termination := { dates := dates, parent := bettina, bestInterestFound := true }

#rules suit dates bettina

#claim "Ground (E), endangering conduct, is established" :
  groundProved { filed := filed, ordered := ordered } bettina .endangeringConduct = true

#claim "Termination of Bettina's rights to J.L. may be ordered" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := bettina,
                 bestInterestFound := true } = true

#rejected "Court of appeals: the evidence does not support termination" :
  mayTerminate { dates := { filed := filed, ordered := ordered }, parent := bettina,
                 bestInterestFound := true } = false

end Cases.C5278379
