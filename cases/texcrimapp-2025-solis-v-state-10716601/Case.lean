import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JurySizeAndPeremptoryChallenges
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2025-solis-v-state-10716601/case.md`, formalized. -/

namespace Cases.C10716601

open TxLaw.Rules.CR TxLaw.Rules.PE

#date "the offense was committed" (date 2019 9 27)
def committed : Day := date 2019 9 27

/-- The one death charged: a uniformed deputy on patrol, whom Solis knew to be
a peace officer. The age is a placeholder for "adult". -/
def dhaliwal : CapitalMurder.Death :=
  { age := 40, intentionally := true, officerOrFireman := true,
    lawfulDischarge := true, actorKnewOfficer := some true, uniformOrBadge := true }

def charge : CapitalMurder.Charge := { deaths := [dhaliwal], actorAge := 47 }

#rules charge committed

#claim "Evidence sufficient for capital murder (§ 19.03(a)(1)); conviction affirmed" :
  CapitalMurder.gradeOn committed charge = some .capital

#claim "Sentence of death affirmed: death was an available penalty" :
  CapitalMurder.deathAvailableOn committed charge = some true

#date "the trial was held" (date 2022 10 1)

/-- A district-court capital trial of one defendant, death sought. -/
def trial : JurySizeAndPeremptoryChallenges.Trial :=
  { court := .district, grade := .capital, deathSought := true }

#rules trial

#claim "The defendant was allotted fifteen peremptory challenges (art. 35.15(a))" :
  (JurySizeAndPeremptoryChallenges.base trial).eachDefendant = 15

#claim "The State likewise: fifteen each" :
  (JurySizeAndPeremptoryChallenges.base trial).state = 15

end Cases.C10716601
