import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-renteria-v-state-2945069/case.md`, formalized. -/

namespace Cases.C2945069

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial court ruled on the challenges (stand-in)" (date 2008 4 1)
def ruled : Day := date 2008 4 1

def trial : Trial := { capital := true, stateSeeksDeath := true }

def gurany : Juror := { stances := [.evidenceNotMitigating] }

def bryan : Juror := { stances := [.slightlyFavorsWitnessClass] }

def ochoa : Juror := { vacillates := true }

def martinez : Juror := { vacillates := true }

/-- An impression from the media that he says he can set aside. -/
def impression : Conclusion :=
  { source := .hearsayOrReports, saysWillInfluence := false, saysCanBeImpartial := true,
    courtSatisfied := true }

def williams : Juror := { conclusion := some impression }

#rules gurany trial Side.defense ruled

#claim "Gurany, not treating some evidence as mitigating, was not challengeable" :
  challengeableOn ruled trial gurany .defense = some false

#claim "Bryan, slightly favouring police witnesses, was not challengeable" :
  challengeableOn ruled trial bryan .defense = some false

#claim "Denial of the challenge to the vacillating Ochoa is upheld" :
  rulingUpheld trial ochoa .defense false = true

#claim "Denial of the challenge to the vacillating Martinez is upheld" :
  rulingUpheld trial martinez .defense false = true

#claim "Williams's impression from the media did not require his discharge" :
  groundApplies trial williams .a10 = false

#claim "Williams was not challengeable for cause" :
  challengeableOn ruled trial williams .defense = some false

end Cases.C2945069
