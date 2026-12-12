import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1998-underwriters-v-celebrity-2424736/case.md`, formalized. -/

namespace Cases.C2424736

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1995 6 1
def signed : Day := date 1996 6 1

#date "the trial court denied the motion to compel (placeholder day)" (date 1996 6 1)

def arbitrationDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .compelArbitration, outcome := .denied }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true,
    conflict := some { wouldOverrule := false } }

#rules (arbitrationDenied signed)
#rules (review signed)

#claim "The appeal did not rest on § 51.014(a)" :
  appealableByRight (arbitrationDenied signed) = false

#claim "The court of appeals' judgment was final" :
  finalInCourtOfAppeals (review signed) = true

#claim "No jurisdiction without a dissent or conflict" :
  supremeCourtHasJurisdiction (review signed) = false

end Cases.C2424736
