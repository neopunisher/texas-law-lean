import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1998-gross-v-innes-2425057/case.md`, formalized. -/

namespace Cases.C2425057

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1995 6 1
def signed : Day := date 1995 10 1

#date "the trial court denied the motion (placeholder day)" (date 1995 10 1)

def immunityDenied (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .summaryJudgment, movant := .publicServant,
    grounds := { individualImmunity := true }, outcome := .denied }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [5],
    conflict := some { wouldOverrule := false } }

#rules (immunityDenied signed)
#rules (review signed)

#claim "The paramedics properly appealed to the court of appeals under (a)(5)" :
  subdivisions (immunityDenied signed) = [5]

#claim "The court of appeals' judgment was final" :
  finalInCourtOfAppeals (review signed) = true

#claim "The Supreme Court had no jurisdiction" :
  supremeCourtHasJurisdiction (review signed) = false

end Cases.C2425057
