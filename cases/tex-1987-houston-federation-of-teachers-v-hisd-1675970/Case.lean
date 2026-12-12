import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1987-houston-federation-of-teachers-v-hisd-1675970/case.md`, formalized. -/

namespace Cases.C1675970

open TxLaw.Rules.CP.AppellateJurisdiction

def signed : Day := date 1986 3 1
def filed : Day := date 1986 2 1

#date "the temporary injunction was granted (placeholder day)" (date 1986 3 1)

def injunction (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .temporaryInjunction, outcome := .granted }

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, under51_014a := [4] }

#rules (injunction signed)
#rules (review signed)

#claim "The temporary injunction was appealable, § 51.014(a)(4)" :
  subdivisions (injunction signed) = [4]

#claim "Without dissent or conflict, the judgment on a temporary injunction is final" :
  finalInCourtOfAppeals (review signed) = true

#claim "The Court may still review the decision on the jurisdictional question" :
  mayDecideAppealsCourtsJurisdiction (review signed).criminalLawMatter = true

end Cases.C1675970
