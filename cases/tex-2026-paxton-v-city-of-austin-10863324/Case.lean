import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2026-paxton-v-city-of-austin-10863324/case.md`, formalized. -/

namespace Cases.C10863324

def signed : Day := date 2024 6 1

/-- The State's plea, on which the court had not ruled when the State appealed. -/
def plea : Order :=
  { signed := signed, actionFiled := date 2023 6 1, motion := .pleaToJurisdiction,
    movant := .stateOrAgency, grounds := { otherJurisdictional := true },
    outcome := .notRuled }

/-- Hypothetical: the same plea, denied. -/
def pleaDenied : Order := { plea with outcome := .denied }

#date "the State noticed its appeal" (date 2024 6 1)

#rules plea

#claim "No order, no interlocutory appeal" :
  appealableByRight { plea with signed := signed } = false

#rejected "City and ATP: the 'issuer' point is a merits argument, so even a denial would not be appealable" :
  appealableByRight { pleaDenied with signed := signed } = false

end Cases.C10863324
