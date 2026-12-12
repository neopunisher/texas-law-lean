import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1993-walling-v-metcalfe-2429609/case.md`, formalized. -/

namespace Cases.C2429609

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1993 1 27
def signed : Day := date 1993 2 15

#date "the temporary injunction was granted (placeholder day)" (date 1993 2 15)

def injunction (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .temporaryInjunction, outcome := .granted }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [4],
    dissent := true }

#rules (injunction signed)
#rules (review signed)

#claim "The temporary injunction was appealable, § 51.014(a)(4)" :
  subdivisions (injunction signed) = [4]

#claim "The dissent gave the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction (review signed) = true

#claim "Ordinarily there is none: without the dissent the judgment is final" :
  finalInCourtOfAppeals { review signed with dissent := false } = true

end Cases.C2429609
