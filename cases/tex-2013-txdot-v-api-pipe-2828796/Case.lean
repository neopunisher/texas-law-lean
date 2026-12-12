import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2013-txdot-v-api-pipe-2828796/case.md`, formalized. -/

namespace Cases.C2828796

def signed : Day := date 2008 9 1
def filed : Day := date 2005 9 1

#date "the trial court signed the order appealed" (date 2008 9 1)

def plea : Order :=
  { signed := signed, actionFiled := filed, motion := .pleaToJurisdiction,
    movant := .stateOrAgency, grounds := { governmentalImmunity := true }, outcome := .denied }

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    under51_014a := subdivisions plea, conflict := some { inconsistent := true } }

#rules plea
#rules review

#claim "The denied plea was appealable under § 51.014(a)(8)" :
  subdivisions { plea with signed := signed } = [8]

#claim "Without a conflict the interlocutory appeal is final in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed, conflict := none } = true

#claim "The inconsistency with Wall v. Lubbock gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C2828796
