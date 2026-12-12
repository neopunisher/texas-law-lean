import TxLaw.Cases.Harness
import TxLaw.Rules.WA.GroundwaterOwnership
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2012-edwards-aquifer-v-day/case.md`, formalized. -/

namespace Cases.EdwardsAquiferVDay

open TxLaw.Rules.WA.GroundwaterOwnership

#date "the Supreme Court of Texas decided the case" (date 2012 2 24)
def decided : Day := date 2012 2 24
/-- The last day for filing the application. -/
def applied : Day := date 1996 12 30

/-- Day owns the land; asked to pump 700 acre-feet a year for irrigation and was
allowed 14, on a finding (by the administrative law judge) that the proven
historical use was irrigation of seven acres. -/
def permit : Permit := { ownsSurface := true, askedAcreFeet := 700, grantedAcreFeet := 14 }

#rules permit decided

#claim "A landowner owns the groundwater below the surface of the land as real property" :
  statesInPlaceOn decided = some true

#claim "Day's ownership is an interest that art. I § 17(a) protects" :
  protectedByTextOn decided permit = some true

#rejected "The State's position: the ownership is too inchoate to be protected from taking" :
  protectedByTextOn decided permit = some false

#claim "Ownership entitles no landowner to capture a specific amount of water" :
  specificAmountOn decided = some false

#claim "§ 36.002 leaves regulation under the Edwards Aquifer Authority Act in place" :
  preservesOn decided .edwardsAquiferAct = some true

#claim "The statute in force when Day applied recognized ownership without describing it" :
  statesInPlaceOn applied = some false

end Cases.EdwardsAquiferVDay
