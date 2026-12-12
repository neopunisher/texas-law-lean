import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2002-in-re-jfc-1377577/case.md`, formalized. -/

namespace Cases.C1377577

#date "the suit was filed (October 1997)" (date 1997 10 15)
/- The claims spell out `⟨filed, ordered⟩` so the checker sees they are dated:
the block picks the text of § 161.001 from these two days. -/
def filed : Day := date 1997 10 15
def ordered : Day := date 1999 3 15

/-- Either parent: court-ordered tasks not done, sixteen months in conservatorship
after a chapter 262 removal. -/
def parent : ParentFacts :=
  { missedCourtOrderedTasks := true, monthsInConservatorship := 16,
    removedForAbuseOrNeglectUnder262 := true }

def judgment (d : SuitDates) : Termination :=
  { dates := d, parent := parent, bestInterestFound := true }

#rules (judgment ⟨filed, ordered⟩) parent

#claim "Ground (O), noncompliance with a court order, is established for each parent" :
  groundProved ⟨filed, ordered⟩ parent .courtOrderNoncompliance = true

#claim "The ground bore the letter O" :
  letter ⟨filed, ordered⟩ .courtOrderNoncompliance = "O"

#claim "Termination may be ordered on that ground with the best-interest finding" :
  mayTerminate (judgment ⟨filed, ordered⟩) = true

#rejected "Court of appeals: the judgment terminating the rights could not stand" :
  mayTerminate (judgment ⟨filed, ordered⟩) = false

end Cases.C1377577
