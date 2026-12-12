import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1988-capistran-v-state-2436384/case.md`. -/

namespace Cases.C2436384

#date "the second trial (year inferred)" (date 1978 6 1)
def tried : Day := date 1978 6 1

def elements : List String := ["possessed marihuana", "knowingly or intentionally"]

/-- The first trial's testimony, adopted by agreement aloud. -/
def adopted : Evidence := { form := .oralStipulation, covers := elements }

def capistran : Conviction :=
  { waiver := { pleadingGuilty := false }
    elements := elements
    evidence := [adopted]
    consent := { waivedConfrontation := false, courtApprovedInWriting := false } }

#rules capistran tried

#claim "A felony defendant may waive confrontation (art. 1.14(a))" :
  mayWaive .confrontation capistran.waiver.charge tried = true

#disputed "Art. 1.15's substance was accomplished and the judgment stands"
  "Art. 1.15 lets evidence be stipulated only on written consent in open court, approved by the court in writing; the court rested on invited error, which the article does not contain." :
  evidenceSatisfied capistran tried = true

end Cases.C2436384
