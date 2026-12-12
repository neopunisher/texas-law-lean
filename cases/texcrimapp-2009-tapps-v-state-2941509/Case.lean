import TxLaw.Cases.Harness
import TxLaw.Rules.PE.UnlawfulCarryingWeapons
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.UnlawfulCarryingWeapons

/-! The facts of `cases/texcrimapp-2009-tapps-v-state-2941509/case.md`, formalized. -/

namespace Cases.C2941509

-- The possession date is not stated; any day from 14 December 2004 to
-- 13 December 2009 gives the same result.
#date "the firearm was possessed (stand-in)" (date 2006 1 1)

/-- Failure to comply with sex-offender registration, a state jail felony.
Whether a state jail felony is "designated ... as a felony" is taken from
`Grade.isFelony` (§ 12.04's categories, `TxLaw.Rules.Core`). State jail is not a
penitentiary, so (f)(3) is false. -/
def registrationOffense : PriorOffense :=
  { designatedWhenCommitted := Grade.stateJail.isFelony,
    elementsWhenCommitted := Grade.stateJail.isFelony,
    penitentiaryYear := false,
    designatedAtPossession := Grade.stateJail.isFelony,
    elementsAtPossession := Grade.stateJail.isFelony }

/-- Convicted 14 December 2004, sentenced to seven months. Release was no
earlier than the conviction, so measuring from that day can only shorten the
window of (a)(1). -/
def tapps : Person :=
  { conviction := some registrationOffense, felonyConfinement := .on 20041214 }

def possession : Scene := { date := 20060101, otherFirearm := true }

#rules tapps possession

#claim "A state jail felony conviction makes him a felon under § 46.04(a)" :
  convictedFelon tapps = true

#claim "Within (a)(1): after conviction, before the fifth anniversary of release" :
  a1 tapps possession = true

#claim "Unlawful possession of a firearm by a felon, third degree: affirmed" :
  offenses04 tapps possession = [.third]

#rejected "Appellant: a state jail conviction is not a felony, so there is no offense" :
  offenses04 tapps possession = []

end Cases.C2941509
