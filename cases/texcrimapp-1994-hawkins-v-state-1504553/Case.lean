import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1504553

#date "the offense was committed" (date 1991 4 5)
def committed : Day := date 1991 4 5

def brainDamage : PE.AssaultGrading.Facts :=
  { injury := { impairment := true, protractedLossOrImpairment := true },
    injuryMens := some .intentional,
    victim := { age := 0 } }

/-- Failure to remove the child, by a man with no legal duty who had assumed
its care. -/
def boyfriend : PE.AssaultGrading.Care :=
  { byOmission := true, legalDuty := false, assumedCare := true }

#rules brainDamage boyfriend committed

#claim "Assumed care alone makes the omission an offense, with no familial duty" :
  PE.AssaultGrading.s2204a brainDamage boyfriend committed = true

#rejected "court of appeals: without a familial relationship he had no duty to act" :
  PE.AssaultGrading.s2204a brainDamage boyfriend committed = false

end Cases.C1504553
