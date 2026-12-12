import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1977-valdez-v-state-2426489/case.md`. -/

namespace Cases.C2426489

#date "the trial before the court" (date 1975 8 20)
def tried : Day := date 1975 8 20

def elements : List String := ["possessed marihuana", "more than four ounces"]

def stipulation : Evidence := { form := .writtenStipulation, covers := elements }

def valdez : Conviction :=
  { waiver := { pleadingGuilty := false }
    elements := elements
    evidence := [stipulation]
    consent := { waivedConfrontation := false, toDocuments := false,
                 courtApprovedInWriting := false } }

#rules valdez tried

#claim "The stipulation may not be considered" :
  counts valdez.consent tried stipulation = false

#claim "The evidence is insufficient: judgment reversed" :
  evidenceSatisfied valdez tried = false

end Cases.C2426489
