import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2001-lawson-v-state-1874909/case.md`, formalized. -/

namespace Cases.C1874909

#date "the appeal was decided" (date 2001 12 5)

/-- § 22.02(a)(1) as indicted: "intentional and knowing", serious bodily injury. -/
def aggravatedAssault : Offense := { mental := .knowing, injury := 2, victim := "the deceased" }

/-- § 19.04: recklessly causing an individual's death. -/
def manslaughter : Offense := { mental := .reckless, injury := 3, victim := "the deceased" }

#rules aggravatedAssault manslaughter

#claim "Intentional and knowing aggravated assault is not a lesser included offense of manslaughter" :
  lesserIncluded aggravatedAssault manslaughter = false

#rejected "Appellant: it is included in manslaughter, so it cannot support felony murder" :
  lesserIncluded aggravatedAssault manslaughter = true

end Cases.C1874909
