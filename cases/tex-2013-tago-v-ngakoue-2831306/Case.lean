import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2013-tago-v-ngakoue-2831306/case.md`, formalized. -/

namespace Cases.C2831306

#date "the suit was filed (stand-in)" (date 2009 6 1)
def filed : Day := date 2009 6 1

/-- Barnum sued first; TAGO added by amendment within thirty days of Barnum's
(f) motion. -/
def suit : ElectionFacts :=
  { filed := filed, sued := .employeeThenUnit, employeeMoved := some (date 2009 7 1),
    unitNamed := some (date 2009 7 20) }

/-- The same suit had the plaintiff never substituted the unit. -/
def neverSubstituted : ElectionFacts :=
  { filed := filed, sued := .employeeOnly, employeeMoved := some (date 2009 7 1) }

#rules suit

#claim "Barnum was entitled to dismissal under § 101.106(f)" :
  employeeDismissed { suit with filed := filed } = true

#claim "The suit against TAGO was not barred by § 101.106(b)" :
  unitBarred { suit with filed := filed } = false

#claim "Failing to substitute the unit does not bar a claim against it" :
  unitBarred { neverSubstituted with filed := filed } = false

end Cases.C2831306
