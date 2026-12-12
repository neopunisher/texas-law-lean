import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1633972

#date "the appeal was decided" (date 2005 10 5)

def objection : Complaint := { means := .dictated }

/-- Trial and appellate decision: preservation keys on these days. -/
def tried : Day := date 2002 1 1
def decided : Day := date 2005 10 5

def review : Review :=
  { trial := tried, appealDecided := decided, complaint := some objection,
    punishmentPhase := true }

#rules review

#claim "The objection preserved the complaint" :
  preserved tried (some objection) = true
#claim "Preserved error with some harm reverses" :
  s3619 (preserved tried (some objection)) .some = true
#claim "The rules leave harmlessness to the court" :
  reversal { review with trial := tried, appealDecided := decided } = none

end Cases.C1633972
