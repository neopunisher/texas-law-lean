import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1753581

#date "the offense was committed" (date 2003 7 29)
def committed : Day := date 2003 7 29

def shaken : PE.AssaultGrading.Facts :=
  { injury := { impairment := true, substantialRiskOfDeath := true, death := true },
    injuryMens := some .intentional,
    victim := { age := 0 } }

/-- Not seeking medical care, by the child's father. -/
def noCare : PE.AssaultGrading.Care := { byOmission := true, legalDuty := true }

#rules shaken noCare committed

#claim "By act, intentionally: first degree" :
  PE.AssaultGrading.injuryGradeOn committed shaken = .offense .first

#claim "By omission, intentionally, with a legal duty: first degree" :
  PE.AssaultGrading.injuryGradeOn committed shaken noCare = .offense .first

#claim "Recklessly, by act or omission: second degree" :
  PE.AssaultGrading.injuryGradeOn committed { shaken with injuryMens := some .reckless }
      = .offense .second ∧
    PE.AssaultGrading.injuryGradeOn committed { shaken with injuryMens := some .reckless } noCare
      = .offense .second

#claim "Criminal negligence: no offense by omission, state jail felony by act" :
  PE.AssaultGrading.injuryGradeOn committed
      { shaken with injuryMens := some .criminalNegligence } noCare = .noOffense ∧
    PE.AssaultGrading.injuryGradeOn committed
      { shaken with injuryMens := some .criminalNegligence } = .offense .stateJail

end Cases.C1753581
