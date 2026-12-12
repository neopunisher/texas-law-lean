import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2013-state-v-meru-2947339/case.md`, formalized. -/

namespace Cases.C2947339

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 2011 11 8)

/-- Burglary of a habitation as indicted (§ 30.02(a)(1), (b)). -/
def burglary : Offense :=
  { mental := .intentional,
    elements := ["entry of any part of the body", "habitation of another",
      "without effective consent", "had notice entry was forbidden",
      "intent to commit theft"] }

/-- The same, had it alleged that the whole body entered. -/
def burglaryFullEntryAlleged : Offense :=
  { burglary with elements := "entry of the entire body" :: burglary.elements }

/-- Criminal trespass (§ 30.05(a)(1), (b)(1)). -/
def trespass : Offense :=
  { mental := .knowing,
    elements := ["entry of the entire body", "habitation of another",
      "without effective consent", "had notice entry was forbidden"] }

#rules trespass burglary

#rejected "Criminal trespass is a lesser included offense of this burglary (court of appeals)" :
  lesserIncluded trespass burglary = true

#claim "Had the indictment alleged full-body entry, trespass could be a lesser included offense" :
  lesserIncluded trespass burglaryFullEntryAlleged = true

end Cases.C2947339
