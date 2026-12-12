import TxLaw.Cases.Harness
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.AssaultGrading

/-! The facts of `cases/texcrimapp-2006-butler-v-state-1401898/case.md`, formalized. -/

namespace Cases.C1401898

#date "the offense was committed (day not stated)" (date 2004 1 1)
def committed : Day := date 2004 1 1

/-- Two blows to the head and a push into a wall: bruises and abrasions. -/
def assault : Facts := {
  injury := { pain := true, impairment := true }, injuryMens := some .reckless,
  victim := { tie := some .household } }

/-- The same, had he a prior family-violence assault conviction. -/
def withPrior : Facts := { assault with priors := [{}] }

/-- The same against someone with no family or household tie. -/
def noTie : Facts := { assault with victim := {} }

#rules assault committed

#claim "Class A misdemeanor assault" :
  simpleGradeOn committed assault = .offense .classA

#claim "Without a prior conviction the family relationship does not raise the grade" :
  simpleGradeOn committed assault = simpleGradeOn committed noTie

#claim "With a prior family-violence conviction: third degree felony" :
  simpleGradeOn committed withPrior = .offense .third

end Cases.C1401898
