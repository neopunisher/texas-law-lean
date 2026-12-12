import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-1979-doty-v-state-2391338/case.md`, formalized. -/

namespace Cases.C2391338

#date "the offense was committed (stand-in; the opinion gives no date)" (date 1976 1 1)
def committed : Day := date 1976 1 1

/-- As alleged: employed a killer for remuneration "paid and promised to be paid". -/
def alleged : Attempt :=
  { intended := .capital, mind := { consciousObjective := true },
    step := .hiredAndPaidKiller }

/-- As proved of the act alleged: an offer and promise, no money handed over. -/
def proved : Attempt :=
  { intended := .capital, mind := { consciousObjective := true },
    step := .promisedFuturePaymentOnly }

#rules alleged committed
#rules proved committed

#claim "Indictment: hiring with payment alleges attempted capital murder (a first degree felony)" :
  attemptGradeOn committed alleged = some .first

#claim "No payment shown: what was proved of the alleged act is not an attempt" :
  attemptGradeOn committed proved = none

#rejected "Jury's conviction of attempted capital murder on this proof" :
  (attemptGradeOn committed proved).isSome = true

end Cases.C2391338
