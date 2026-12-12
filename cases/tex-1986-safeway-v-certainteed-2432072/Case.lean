import TxLaw.Cases.Harness
import TxLaw.Rules.BC.SalesDepositAndLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1986-safeway-v-certainteed-2432072/case.md`, formalized. -/

namespace Cases.C2432072

open TxLaw.Rules.BC.SalesDepositAndLimitations

#date "Safeway filed suit" (date 1979 1 1)

/-- Months from the origin. -/
def mo (y m : Nat) : Nat := y * 12 + (m - 1)

def noTerm : Agreement := {}

/-- Implied warranties: roof delivered 1970, leaks found 1977. -/
def implied : Claim :=
  { kind := .warranty, tenderAt := mo 1970 12, discoveredAt := mo 1977 3 }

/-- The express warranty, if the jury finds it explicitly extends to future performance. -/
def expressExplicit : Claim :=
  { kind := .warranty, tenderAt := mo 1970 12, discoveredAt := mo 1977 3,
    explicitFuturePerformance := true, discoveryMustAwait := true }

def filed : Nat := mo 1979 1

#rules implied noTerm

#claim "The implied warranty claim is barred by § 2.725" :
  timely noTerm implied none filed = false

#rejected "The implied warranty claim accrued only when the leaks were discovered, so it was timely" :
  timely noTerm implied none filed = true

#claim "Express warranty: fact issue, since the claim is timely only if it explicitly extends to future performance" :
  timely noTerm expressExplicit none filed = true ∧ timely noTerm implied none filed = false

end Cases.C2432072
