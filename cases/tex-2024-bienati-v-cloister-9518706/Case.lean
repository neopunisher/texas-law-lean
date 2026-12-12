import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2024-bienati-v-cloister-9518706/case.md`, formalized. -/

namespace Cases.C9518706

def signed : Day := date 2022 6 1

def injunction : Order :=
  { signed := signed, actionFiled := date 2022 3 1, motion := .temporaryInjunction,
    outcome := .granted }

#date "the temporary injunction was signed" (date 2022 6 1)

#rules injunction

#claim "An appeal lies from the temporary injunction, (a)(4)" :
  subdivisions { injunction with signed := signed } = [4]

#rejected "Court of appeals: dismiss the appeal for want of jurisdiction" :
  appealableByRight { injunction with signed := signed } = false

#claim "The appeal does not stay the trial (parties ordinarily proceed to trial)" :
  b_staysTrial { injunction with signed := signed } = false

end Cases.C9518706
