import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-rider-v-state-2420067/case.md`, formalized. -/

namespace Cases.C2420067

open CR.JuryChargeAndPunishment

#date "the trial began (26 May 1976)" (date 1976 5 26)

def trial : Day := date 1976 5 26

/-- The written objection to the paragraph applying the law to the facts. -/
def objection : Complaint := { means := .writing }

/-- The element of the intended theft left out of that paragraph. -/
def omittedElement : Instruction := { subject := .lawOfTheCase, requested := true }

/-- The former wording of the abstract definition of theft, not objected to. -/
def formerWording : Review :=
  { trial := trial, appealDecided := date 1978 6 7, complaint := none, abstractOnly := true }

#rules objection trial
#rules omittedElement
#rules formerWording

#claim "The written objection preserved the complaint" :
  preservesOn trial objection = true

#claim "Leaving an element out of the application of the law to the facts was error" :
  isError omittedElement = true

#claim "The unobjected former wording of the abstract definition is no ground for reversal" :
  reversal formerWording = some false

end Cases.C2420067
