import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1983-ellard-v-state-1502516/case.md`. -/

namespace Cases.C1502516

#date "the trial before the court (year inferred)" (date 1980 6 1)
def tried : Day := date 1980 6 1

def elements : List String :=
  ["possessed the substance", "knowingly or intentionally", "it was morphine"]

def stipulation : Evidence := { form := .writtenStipulation, covers := elements }

def ellard : Conviction :=
  { waiver := { pleadingGuilty := false }
    elements := elements
    evidence := [stipulation]
    consent := { courtApprovedInWriting := false, filed := false } }

#rules ellard tried

#claim "The stipulation may not be considered" :
  counts ellard.consent tried stipulation = false

#claim "The evidence fails to support the conviction (reversed)" :
  evidenceSatisfied ellard tried = false

#claim "Approved and filed, the stipulation would have supported the finding" :
  sufficientEvidence elements [stipulation] {} tried = true

end Cases.C1502516
