import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1968-umsted-v-state-2404520/case.md`, formalized. -/

namespace Cases.C2404520

#date "the offense was committed" (date 1967 2 5)

def lebow : Witness := { chargedSameOrLesser := true }

def other : List Item := [.motiveOrOpportunity, .suspiciousConduct, .offenseOccurred]

#rules lebow other

#claim "Lebow is an accomplice whose testimony needs corroboration" :
  corroborationRequired lebow = true

#claim "Conviction cannot stand: Lebow is not corroborated" :
  maySustainConviction lebow other = false

end Cases.C2404520
