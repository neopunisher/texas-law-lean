import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-ortiz-v-state-4863827/case.md`, formalized. -/

namespace Cases.C4863827

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the appeal was decided" (date 2021 3 10)

/-- § 22.01(b)(2)(B) as charged. -/
def occlusion : Offense :=
  { mental := .reckless, injury := 1, victim := "the family member",
    elements := ["impedes breathing or circulation", "family or dating relationship"] }

/-- § 22.01(a)(1) by an injury other than impeding, as requested. -/
def otherInjuryAssault : Offense :=
  { mental := .reckless, injury := 1, victim := "the family member",
    elements := ["non-impeding bodily injury"] }

/-- Ortiz: hands on her neck but no squeezing; the bruise remains. -/
def ortizAccount : Account := { denies := ["impedes breathing or circulation"] }

/-- Barrett: never choked her, punched her in the face. -/
def barrettAccount : Account := { denies := ["impedes breathing or circulation"] }

#rules otherInjuryAssault occlusion

#claim "Non-impeding bodily-injury assault is not a lesser included offense of occlusion assault" :
  lesserIncluded otherInjuryAssault occlusion = false

#claim "Art. 37.09(2) does not apply either" :
  s3709_2 otherInjuryAssault occlusion = false

#rejected "Ortiz was entitled to the simple-assault instruction (court of appeals)" :
  defenseEntitled true otherInjuryAssault occlusion [ortizAccount] = true

#claim "Barrett was not entitled to the simple-assault instruction" :
  defenseEntitled true otherInjuryAssault occlusion [barrettAccount] = false

end Cases.C4863827
