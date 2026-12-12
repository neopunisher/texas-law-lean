import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1510251

#date "the offense was committed" (date 1976 9 12)
def committed : Day := date 1976 9 12

def blast : PE.AssaultGrading.Facts :=
  { injury := { impairment := true, seriousPermanentDisfigurement := true,
                protractedLossOrImpairment := true },
    injuryMens := some .criminalNegligence,
    victim := { age := 14 } }

#rules blast committed

#claim "Injury to a child, second degree: conviction affirmed" :
  PE.AssaultGrading.injuryGradeOn committed blast = .offense .second

#rejected "panel on original submission: no offense, the boy was past fourteen" :
  PE.AssaultGrading.injuryGradeOn committed blast = .noOffense

end Cases.C1510251
