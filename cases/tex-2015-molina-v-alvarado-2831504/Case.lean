import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2015-molina-v-alvarado-2831504/case.md`, formalized. -/

namespace Cases.C2831504

/-- Stand-in: the opinion gives no filing date; the post-2003 text applies. -/
def filed : Day := date 2012 1 1
#date "the suit was filed (stand-in; post-2003 text)" (date 2012 1 1)

def suit : ElectionFacts := { filed := filed, sued := .unitThenEmployee }

#rules suit

#claim "Molina is entitled out of the suit (§ 101.106(a))" :
  employeeDismissed { suit with filed := filed } = true

#rejected "court of appeals: (a) does not reach an employee who acted outside the scope of employment" :
  employeeDismissed { suit with filed := filed, withinScope := false } = false

end Cases.C2831504
