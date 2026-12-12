import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2004-hoff-v-nueces-county-894624/case.md`, formalized. -/

namespace Cases.C894624

def signed : Day := date 2002 6 1
def filed : Day := date 2001 6 1

#date "the trial court signed the order appealed" (date 2002 6 1)

def plea : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction, movant := .county,
    grounds := { governmentalImmunity := true }, outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions plea, conflict := some { wouldOverrule := true } }

#rules plea
#rules review

#claim "The county's denied plea was appealable under § 51.014(a)(8)" :
  subdivisions { plea with signed := signed } = [8]

#claim "The 2003 inconsistency standard does not govern: mere inconsistency is not enough" :
  holdsDifferently { inconsistent := true } filed = false

#claim "The conflict with McKinney gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

#claim "A final judgment would not have had to meet the interlocutory requirements" :
  finalInCourtOfAppeals
    { review with orderSigned := signed, interlocutory := false, conflict := none } = false

end Cases.C894624
