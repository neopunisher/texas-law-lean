import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1971-beaty-v-state-1782915/case.md`. -/

namespace Cases.C1782915

#date "the pleas of guilty" (date 1970 6 8)
def pleaded : Day := date 1970 6 8

def elements : List String :=
  ["took the automobile", "without the owner's consent", "with intent to deprive"]

def oralStips : Evidence := { form := .oralStipulation, covers := elements }

def jimmerson : Evidence := { form := .documents, covers := [] }

/-- The unsworn, out-of-court written confession. -/
def confession : Evidence := { form := .extrajudicialConfession, covers := elements }

def cause78077 : Conviction := { elements := elements, evidence := [jimmerson, oralStips] }

def cause80141 : Conviction := { elements := elements, evidence := [confession, oralStips] }

#rules cause78077 pleaded

#claim "Oral stipulations are not evidence for a plea taken 8 June 1970" :
  counts {} pleaded oralStips = false

#claim "No. 78077: the evidence does not support the plea (reversed)" :
  evidenceSatisfied cause78077 pleaded = false

#claim "No. 80141: the extrajudicial confession alone does not support the plea (reversed)" :
  evidenceSatisfied cause80141 pleaded = false

end Cases.C1782915
