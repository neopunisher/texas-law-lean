import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2007-druery-v-state-2939292/case.md`, formalized. -/

namespace Cases.C2939292

#date "the offense was committed" (date 2002 10 31)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 2003 12 1
def decided : Day := date 2007 4 4

def capitalMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "individual",
    elements := ["causes the death of an individual", "in the course of robbery"] }

def abuseOfCorpse : Offense :=
  { mental := .knowing, victim := "human corpse",
    elements := ["damages or offensively treats a human corpse", "without legal authority"] }

def murderChargeComplaint : Review :=
  { trial := tried, appealDecided := decided, defendantAskedForIt := true }

#rules abuseOfCorpse capitalMurder
#rules murderChargeComplaint

#claim "Abuse of corpse is not a lesser-included offense of capital murder" :
  lesserIncluded abuseOfCorpse capitalMurder = false

#claim "Defense told the judge it did not want the lesser offense: no reversal" :
  reversal { murderChargeComplaint with trial := tried, appealDecided := decided } = some false

end Cases.C2939292
