import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2014-rodriguez-v-state-2949419/case.md`, formalized. -/

namespace Cases.C2949419

#date "the child died" (date 2008 11 26)
def committed : Day := date 2008 11 26

/-- The male twin, about seven weeks old, dead of malnutrition and dehydration;
the mental state not yet found. -/
def infant : Facts :=
  { injury := { death := true, substantialRiskOfDeath := true }
    victim := { age := 0 } }

def infantKnowing : Facts := { infant with injuryMens := some .knowing }
def infantReckless : Facts := { infant with injuryMens := some .reckless }
def infantNegligent : Facts := { infant with injuryMens := some .criminalNegligence }

/-- His mother, the only adult responsible for his care, failing to feed him. -/
def omission : Care := { byOmission := true, legalDuty := true }

#rules infantReckless committed omission

#claim "By omission with criminal negligence: not an offense" :
  injuryGradeOn committed infantNegligent omission = .noOffense

#claim "Reckless injury to a child by omission: second degree" :
  injuryGradeOn committed infantReckless omission = .offense .second

#claim "Knowing injury to a child by omission: first degree" :
  injuryGradeOn committed infantKnowing omission = .offense .first

end Cases.C2949419
