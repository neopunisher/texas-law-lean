import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2014-stinson-v-fontenot-2831379/case.md`, formalized. -/

namespace Cases.C2831379

#date "suit filed (stand-in: not stated)" (date 2008 6 1)

/-- Intentional-tort suit against the deputy, then a suit against the County. -/
def fontenot : ElectionFacts :=
  { filed := date 2008 6 1, theory := .commonLawTort, sued := .employeeThenUnit,
    withinScope := true, employeeMoved := some (date 2009 6 1) }

#rules fontenot

#claim "Fontenot is entitled to dismissal of the tort claims" :
  employeeDismissed fontenot = true

#rejected "Court of appeals: subsection (a) bars him once the County is sued, motion aside" :
  employeeDismissed { fontenot with employeeMoved := none } = true

end Cases.C2831379
