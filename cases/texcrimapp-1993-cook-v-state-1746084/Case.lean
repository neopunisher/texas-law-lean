import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-cook-v-state-1746084/case.md`, formalized. -/

namespace Cases.C1746084

open TxLaw.Rules.CR.StatementsAndSuppression

#date "the appeal was decided (offense date not given)" (date 1993 4 7)

def moore : Witness := { chargedSameOrLesser := true, affirmativeAct := true, sharedIntent := true }

/-- The evidence other than Moore's testimony. -/
def other : List Item := [.ownAdmission, .fruitsOrWeapon, .withAccompliceNearOffense]

#rules moore other

#claim "Moore's testimony needed corroboration" : corroborationRequired moore = true

#claim "Cook's own testimony tends to connect him with the offense" :
  tendsToConnect [.ownAdmission] = true

#claim "The victim's watch and wallet on his person tend to connect him" :
  tendsToConnect [.fruitsOrWeapon] = true

#claim "The conviction may rest on the corroborated accomplice testimony" :
  maySustainConviction moore other = true

#rejected "Appellant: the State failed to corroborate the accomplice" :
  maySustainConviction moore other = false

end Cases.C1746084
