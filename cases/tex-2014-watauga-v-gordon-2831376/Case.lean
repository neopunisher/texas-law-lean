import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2014-watauga-v-gordon-2831376/case.md`, formalized. -/

namespace Cases.C2831376

def signed : Day := date 2012 6 1
def filed : Day := date 2011 6 1

#date "the trial court signed the order appealed" (date 2012 6 1)

def plea : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .municipality, grounds := { governmentalImmunity := true }, outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions plea, conflict := some { inconsistent := true } }

#rules plea
#rules review

#claim "The city's denied plea was appealable under § 51.014(a)(8)" :
  subdivisions { plea with signed := signed } = [8]

#claim "Without a dissent or conflict a petition for review does not lie" :
  supremeCourtHasJurisdiction { review with orderSigned := signed, conflict := none } = false

#claim "The conflict gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C2831376
