import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-1975-mcelroy-v-state-1524307/case.md`, formalized. -/

namespace Cases.C1524307

#date "the offense was committed" (date 1974 4 26)
def committed : Day := date 1974 4 26

/-- A pocket knife, capable as used of causing death (the doctor's testimony). -/
def knife : Weapon := { usedOrExhibited := true, capableAsUsed := true }

/-- A cut across the chest needing about thirty sutures. -/
def cutting : Facts := {
  injury := { impairment := true }, injuryMens := some .intentional, weapon := knife }

#rules cutting committed

#rejected "The knife, not a deadly weapon per se, does not aggravate the assault" :
  aggravatedGradeOn committed cutting = .noOffense

#claim "Aggravated assault under the new Penal Code, a third-degree felony" :
  aggravatedGradeOn committed cutting = .offense .third

end Cases.C1524307
