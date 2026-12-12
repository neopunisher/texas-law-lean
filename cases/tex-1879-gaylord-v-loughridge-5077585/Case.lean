import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1879-gaylord-v-loughridge-5077585/case.md`, formalized. -/

namespace Cases.C5077585

#date "the husband signed the note" (date 1872 8 30)
def signed : Day := date 1872 8 30

/-- Lumber to complete the family dwelling; the note signed by the husband
alone. -/
def note : Improvement :=
  { newConstruction := true, writtenContract := true, familyHomestead := true,
    bothSpousesConsented := false }

#rules note signed

#claim "No lien on the homestead from the husband's note without the wife's consent" :
  improvementLienValid signed note = false

#rejected "District court: lien enforced on the building and lot" :
  improvementLienValid signed note = true

end Cases.C5077585
