import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1985-bradley-v-state-1718992/case.md`, formalized. -/

namespace Cases.C1718992

open CR.JuryChargeAndPunishment

#date "the shooting of Daniel Lopez" (date 1982 1 16)

/-- Murder as charged, former § 19.02(a)(1). Sudden passion was not raised, so
its absence is no part of the State's proof. -/
def murder : Offense :=
  { mental := .knowing, injury := 3, victim := "Daniel Lopez",
    elements := ["causes the death of an individual"] }

/-- Voluntary manslaughter, former § 19.04(a). -/
def voluntaryManslaughter : Offense :=
  { mental := .knowing, injury := 3, victim := "Daniel Lopez",
    elements := ["causes the death of an individual",
      "under the immediate influence of sudden passion arising from an adequate cause"] }

/-- The defense evidence: self-defense, with nothing showing passion. -/
def selfDefense : Account := { denies := ["causes the death of an individual"] }

#rules voluntaryManslaughter murder

#claim "Voluntary manslaughter is not a lesser included offense of murder here" :
  lesserIncluded voluntaryManslaughter murder = false

#claim "It could not be submitted as a lesser included offense" :
  stateMaySubmit (date 1985 2 27) voluntaryManslaughter murder [selfDefense] = some false

#rejected "State: it is a lesser included offense whether or not passion is raised" :
  lesserIncluded voluntaryManslaughter murder = true

end Cases.C1718992
