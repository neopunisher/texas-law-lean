import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-hicks-v-state-2946398/case.md`, formalized. -/

namespace Cases.C2946398

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 2008 8 23)

/-- Intentionally or knowingly causing bodily injury to Jackson using a firearm. -/
def charged : Offense :=
  { mental := .knowing, injury := 1, victim := "Angelo Jackson",
    elements := ["uses or exhibits a deadly weapon"] }

/-- The same, recklessly. -/
def reckless : Offense := { charged with mental := .reckless }

/-- Hicks's testimony: the gun "accidentally went off" during the struggle. -/
def accident : Account := { mentalShown := some .reckless }

#rules reckless charged [accident]

#claim "Art. 37.09(3): reckless aggravated assault differs only in the less culpable mental state" :
  s3709_3 reckless charged = true

#claim "Reckless aggravated assault is a lesser-included offense of knowing aggravated assault" :
  lesserIncluded reckless charged = true

#claim "Reckless aggravated assault is a lesser-included offense of intentional aggravated assault" :
  lesserIncluded reckless { charged with mental := .intentional } = true

#rejected "Court of appeals: reckless aggravated assault is not a lesser-included offense" :
  lesserIncluded reckless charged = false

#rejected "The converse: knowing aggravated assault is included in reckless" :
  lesserIncluded charged reckless = true

#claim "Appellant's testimony raised the lesser culpable mental state" :
  secondStep reckless charged [accident] = true

#claim "§ 6.02(e): proof of intent or knowledge proves recklessness" :
  (PE.CulpabilityAndParties.s6_02e .intentional .reckless
    && PE.CulpabilityAndParties.s6_02e .knowing .reckless) = true

#claim "§ 6.02(d): recklessness is lower than knowledge, which is lower than intent" :
  (PE.CulpabilityAndParties.s6_02e .reckless .knowing
    || PE.CulpabilityAndParties.s6_02e .knowing .intentional) = false

end Cases.C2946398
