import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2003-in-re-av-1868703/case.md`, formalized. -/

namespace Cases.C1868703

#date "the petition seeking termination was filed (April 1998)" (date 1998 4 15)
/- The claims spell out `⟨filed, ordered⟩` so the checker sees they are dated:
the block picks the text of § 161.001 from these two days. -/
def filed : Day := date 1998 4 15
def ordered : Day := date 2000 1 26

/-- Imprisoned for a drug offense, release projected June 2003. -/
def puig : ParentFacts :=
  { convictedForKnowingCrime := true, monthsConfinedFromPetition := 62 }

def judgment (d : SuitDates) : Termination := { dates := d, parent := puig, bestInterestFound := true }

#rules (judgment ⟨filed, ordered⟩) puig

#claim "Ground (Q) is established counting forward from the petition" :
  groundProved ⟨filed, ordered⟩ puig .imprisonment = true

#claim "The ground bore the letter Q" : letter ⟨filed, ordered⟩ .imprisonment = "Q"

#claim "Termination may be ordered on (Q) with the best-interest finding" :
  mayTerminate (judgment ⟨filed, ordered⟩) = true

#rejected "Court of appeals: the judgment terminating Puig's rights could not stand" :
  mayTerminate (judgment ⟨filed, ordered⟩) = false

end Cases.C1868703
