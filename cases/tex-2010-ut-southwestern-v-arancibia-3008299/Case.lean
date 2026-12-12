import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.CommonClaims

/-! The facts of `cases/tex-2010-ut-southwestern-v-arancibia-3008299/case.md`. -/

namespace Cases.C3008299

#date "suit filed (stand-in: after September 2003)" (date 2004 3 1)

def watson : ElectionFacts :=
  { filed := date 2004 3 1, sued := .employeeThenUnit, withinScope := true,
    employeeMoved := some (date 2005 1 20), unitNamed := some (date 2005 1 28) }

/-- Southwestern's reading: the answer was the motion. Its date is a stand-in. -/
def answerAsMotion : ElectionFacts :=
  { watson with employeeMoved := some (date 2004 10 1) }

#rules watson

#claim "Southwestern was substituted within 30 days of the motion" :
  substitutedInTime watson = true

#claim "§ 101.106 does not bar the suit against Southwestern" :
  unitBarred watson = false

#claim "Watson is dismissed on his motion" :
  employeeDismissed watson = true

#rejected "Southwestern: the answer started the 30 days, so the substitution was late" :
  substitutedInTime answerAsMotion = true

end Cases.C3008299
