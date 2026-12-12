import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1977-duran-v-state-2452484/case.md` (cause 53,652). -/

namespace Cases.C2452484

#date "the trial before the court" (date 1975 10 22)
def tried : Day := date 1975 10 22

def elements : List String := ["possessed the substance", "the substance was heroin"]

def officers : Evidence := { form := .liveTestimony, covers := ["possessed the substance"] }
def stipulation : Evidence := { form := .oralStipulation, covers := ["the substance was heroin"] }
def report : Evidence := { form := .documents, covers := ["the substance was heroin"] }

def duran : Conviction :=
  { waiver := { pleadingGuilty := false }
    elements := elements
    evidence := [officers, stipulation, report]
    consent := { waivedConfrontation := false, toOralStipulation := false, toDocuments := false,
                 courtApprovedInWriting := false, filed := false } }

#rules duran tried

#claim "The evidence is insufficient: cause 53,652 reversed" :
  evidenceSatisfied duran tried = false

#claim "Only the identification of the heroin is left unproved" :
  unproved elements duran.evidence duran.consent tried = ["the substance was heroin"]

#claim "With the written formalities the stipulation would have counted (not a holding)" :
  sufficientEvidence elements duran.evidence {} tried = true

end Cases.C2452484
