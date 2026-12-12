import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C1770285

#date "the appeal was decided" (date 2008 5 7)

/-- A written proposed instruction that no one asked the court to rule on. -/
def neverPresented : Complaint := { means := .writing, specialRequest := true, refused := false }

def consent : Instruction := { subject := .defensiveIssue, givenWrongly := true }

/-- Trial and appellate decision: preservation keys on these days. -/
def tried : Day := date 2005 1 1
def decided : Day := date 2008 5 7

def review : Review :=
  { trial := tried, appealDecided := decided, complaint := some neverPresented }

#rules review consent

#claim "The consent instruction, once given, had to be right" : isError consent = true
#claim "A proposed instruction never ruled on preserved nothing" :
  preserved tried (some neverPresented) = false
#claim "So some harm is not enough to reverse" :
  s3619 (preserved tried (some neverPresented)) .some = false
#claim "Egregious harm is a matter of weighing the record" :
  reversal { review with trial := tried, appealDecided := decided } = none

end Cases.C1770285
