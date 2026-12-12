import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-mitchell-v-state-1665637/case.md`, formalized. -/

namespace Cases.C1665637

open CR.JuryChargeAndPunishment

#date "the offense was committed (not in the opinion; 1989 assumed)" (date 1989 1 1)

/-- Burglary of a habitation as charged, § 30.02(a)(1). -/
def burglary : Offense :=
  { mental := .knowing,
    elements := ["entry", "without effective consent", "notice entry forbidden",
      "intent to commit theft"] }

/-- Criminal trespass, § 30.05. -/
def trespass : Offense :=
  { mental := .knowing,
    elements := ["entry", "without effective consent", "notice entry forbidden"] }

/-- Mitchell's testimony: he went in after a thief and meant to steal nothing. -/
def testimony : Account := { denies := ["intent to commit theft"] }

/-- For contrast: a version that denies any unconsented entry. -/
def flatDenial : Account := { denies := ["entry", "intent to commit theft"] }

#rules trespass burglary [testimony]

#claim "Criminal trespass is a lesser included offense of the burglary" :
  lesserIncluded trespass burglary = true

#claim "His testimony would let a jury find him guilty only of trespass" :
  secondStep trespass burglary [testimony] = true

#claim "The requested trespass instruction had to be given" :
  defenseEntitled true trespass burglary [testimony] = true

#claim "A denial of any entry would not have raised it" :
  secondStep trespass burglary [flatDenial] = false

#rejected "Court of appeals: no instruction on criminal trespass was required" :
  defenseEntitled true trespass burglary [testimony] = false

end Cases.C1665637
