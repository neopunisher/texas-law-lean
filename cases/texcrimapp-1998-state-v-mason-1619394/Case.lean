import TxLaw.Cases.Harness
import TxLaw.Rules.PE.UnlawfulCarryingWeapons
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.UnlawfulCarryingWeapons

/-! The facts of `cases/texcrimapp-1998-state-v-mason-1619394/case.md`, formalized. -/

namespace Cases.C1619394

#date "the firearm was possessed" (date 1996 9 6)

/-- Burglary of a motor vehicle, finally convicted 10 July 1991: a felony when
committed. By 1996 burglary of a vehicle was a Class A misdemeanor (§ 30.04,
from 1 September 1994), with no felony having the same elements. -/
def burglaryOfVehicle : PriorOffense :=
  { designatedWhenCommitted := true, elementsWhenCommitted := true, penitentiaryYear := true,
    designatedAtPossession := false, elementsAtPossession := false }

def mason : Person := { conviction := some burglaryOfVehicle }

/-- A firearm (kind not stated) possessed away from the premises where he lived. -/
def possession : Scene := { date := 19960906, otherFirearm := true, whereLives := false }

#rules mason possession

#claim "The indictment states an offense under § 46.04(a), a third degree felony" :
  offenses04 mason possession = [.third]

#rejected "Court of appeals: former § 46.05 controls, so the facts are no offense under § 46.04" :
  offenses04 mason possession = []

end Cases.C1619394
