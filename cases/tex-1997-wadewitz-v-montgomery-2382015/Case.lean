import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1997-wadewitz-v-montgomery-2382015/case.md`, formalized. -/

namespace Cases.C2382015

#date "the trial court denied summary judgment (stand-in day)" (date 1995 8 1)

def signed : Day := date 1995 8 1

/-- The order denying the officer's motion on official immunity. -/
def order (d : Day) : Order :=
  { signed := d, actionFiled := date 1994 1 1, motion := .summaryJudgment,
    movant := .publicServant, grounds := { individualImmunity := true },
    outcome := .denied }

/-- The application for writ of error, one justice having dissented below. -/
def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := date 1994 1 1, interlocutory := true,
    under51_014a := [5], dissent := true }

#rules (order signed)
#rules (review signed)

#claim "The denial of the officer's motion was appealable under § 51.014(a)(5)" :
  subdivisions (order signed) = [5]

#claim "A dissent below gives the Supreme Court jurisdiction of the interlocutory appeal" :
  supremeCourtHasJurisdiction (review signed) = true

end Cases.C2382015
