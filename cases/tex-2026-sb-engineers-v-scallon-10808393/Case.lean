import TxLaw.Cases.Harness
import TxLaw.Rules.BC.SalesDepositAndLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2026-sb-engineers-v-scallon-10808393/case.md`, formalized. -/

namespace Cases.C10808393

open TxLaw.Rules.BC.SalesDepositAndLimitations

#date "Zurich intervened" (date 2021 12 1)

/-- Months from the origin. -/
def mo (y m : Nat) : Nat := y * 12 + (m - 1)

def noTerm : Agreement := {}

/-- The indemnity claim: liability fixed by the May 2019 settlement. -/
def indemnity : Claim := { kind := .other, breachAt := mo 2019 5 }

#rules indemnity noTerm

#claim "Zurich's claim is not time-barred" :
  timely noTerm indemnity none (mo 2021 12) = true

#claim "Had the four years run from the January 2015 accident, it would have been late" :
  timely noTerm { kind := .other, breachAt := mo 2015 1 } none (mo 2021 12) = false

end Cases.C10808393
