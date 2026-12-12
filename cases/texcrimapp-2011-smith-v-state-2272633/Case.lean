import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2011-smith-v-state-2272633/case.md`, formalized. -/

namespace Cases.C2272633

#date "the offense was committed (7 December 2002)" (date 2002 12 7)

def other : List Item :=
  [.motiveOrOpportunity, .presentNearScene, .suspiciousConduct, .offenseOccurred]

/-- Stands for Gardner, whose status the jury decided. -/
def gardner : Witness :=
  { affirmativeAct := true, sharedIntent := true, participationDisputed := true }

#rules gardner other

#claim "The non-accomplice evidence tends to connect her with the murders" :
  tendsToConnect other = true

#rejected "Court of appeals: the non-accomplice evidence does not tend to connect her" :
  tendsToConnect other = false

end Cases.C2272633
