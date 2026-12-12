import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1967-smith-v-state-2445484/case.md`, formalized. -/

namespace Cases.C2445484

open TxLaw.Rules.CR.PleasAndWaivers

#date "the plea (day assumed, after indictment)" (date 1966 6 1)
def pleaDay : Day := date 1966 6 1

def elements : List String :=
  ["taking an automobile", "personal property of Joubert", "from his possession without consent",
   "intent to deprive and appropriate", "value over $50"]

def confession : Evidence := { form := .swornConfession, covers := elements }

/-- What the owner and the officers would have testified, stipulated orally. -/
def stipulatedTestimony : Evidence := { form := .oralStipulation, covers := elements }

def consent : Consent := {}

def theftPlea : Conviction :=
  { elements := elements, evidence := [confession, stipulatedTestimony], consent := consent }

#rules theftPlea pleaDay

#claim "Art. 1.15: the evidence supports the plea; judgment affirmed" :
  evidenceSatisfied theftPlea pleaDay = true

#claim "The judicial confession standing alone is sufficient" :
  sufficientEvidence elements [confession] consent pleaDay = true

#disputed "The stipulated testimony in the reporter's transcript met art. 1.15"
  "Before 15 June 1971 art. 1.15 allowed stipulated evidence only as written, filed matter (Beaty v. State (1971))" :
  counts consent pleaDay stipulatedTestimony = true

end Cases.C2445484
