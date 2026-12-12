import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

namespace Cases.C2942932

#date "the case was tried" (date 2008 1 30)

/-- Murder as indicted. -/
def murder : Offense :=
  { mental := .knowing, injury := 3, victim := "complainant",
    elements := ["causes the death of the complainant"] }

/-- Conspiracy to commit aggravated robbery (Penal Code §§ 15.02, 29.03). -/
def conspiracy : Offense :=
  { mental := .intentional,
    elements := ["agrees with others to commit aggravated robbery",
      "performs an overt act in pursuance of the agreement"] }

/-- Trial and appellate decision: `reversal` keys on these days. -/
def tried : Day := date 2008 1 30
def decided : Day := date 2010 10 6

def review : Review :=
  { trial := tried, appealDecided := decided, defendantAskedForIt := true }

#rules murder
#rules review

#claim "Conspiracy to commit aggravated robbery is not included in the murder charged" :
  lesserIncluded conspiracy murder = false
#claim "Having helped put it in the charge, he cannot complain first on appeal" :
  reversal { review with trial := tried, appealDecided := decided } = some false
#rejected "Court of appeals: egregious harm, reversed" :
  reversal { review with trial := tried, appealDecided := decided } = some true

end Cases.C2942932
