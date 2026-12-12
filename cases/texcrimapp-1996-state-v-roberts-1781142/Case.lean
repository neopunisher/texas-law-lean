import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1996-state-v-roberts-1781142/case.md`, formalized. -/

namespace Cases.C1781142

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the order excluding the deposition (day not given)" (date 1995 1 1)

/-- A pretrial order granting the defendant's motion to keep the civil
deposition out, on hearsay and Chapter 39 grounds. -/
def order : Order := { kind := .grantsSuppression }

#rules order

#disputed "The order excluding the deposition is not appealable under art. 44.01(a)(5)"
  "(a)(5) says 'grants a motion to suppress evidence' with no limit to illegally obtained evidence; State v. Medrano (2002) overruled Roberts, and the block follows Medrano" :
  s4401a5 order = false

end Cases.C1781142
