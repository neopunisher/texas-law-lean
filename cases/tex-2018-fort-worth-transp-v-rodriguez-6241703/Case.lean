import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2018-fort-worth-transp-v-rodriguez-6241703/case.md`. -/

namespace Cases.C6241703

#date "suit filed (stand-in: not stated)" (date 2010 6 1)

/-- Vaughn: the contractor's employee, on her regular route. -/
def vaughn : ElectionFacts :=
  { filed := date 2010 6 1, sued := .bothAtOnce, isEmployee := false, withinScope := true,
    unitMovedToDismiss := true }

#rules vaughn

#disputed "Vaughn, a contractor's employee, has the protection of § 101.106 and is out"
  "§ 101.001(2) excludes an employee of an independent contractor; Transp. Code § 452.056(d) speaks only of the contractor's liability for damages; the majority extended it to the driver, three justices dissenting" :
  employeeDismissed vaughn = true

#claim "Had the Authority employed her directly, she would be out" :
  employeeDismissed { vaughn with isEmployee := true } = true

end Cases.C6241703
