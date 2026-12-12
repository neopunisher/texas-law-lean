import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-green-v-state-2946035/case.md`, formalized. -/

namespace Cases.C2946035

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial court ruled on the challenges (stand-in)" (date 2010 10 1)
def ruled : Day := date 2010 10 1

def trial : Trial := { capital := true, stateSeeksDeath := true }

def chancellor : Juror := { stances := [.evidenceNotMitigating] }

def ogle : Juror := { stances := [.evidenceNotMitigating] }

def frazier : Juror := { stances := [.slightlyFavorsWitnessClass] }

def yrigollen : Juror := { stances := [.slightlyFavorsWitnessClass] }

def moe : Juror := { vacillates := true }

#rules chancellor trial Side.defense ruled

#claim "Chancellor, not treating some evidence as mitigating, was not challengeable" :
  challengeableOn ruled trial chancellor .defense = some false

#claim "Ogle, not treating some evidence as mitigating, was not challengeable" :
  challengeableOn ruled trial ogle .defense = some false

#claim "Frazier's mild leaning toward police did not make him challengeable" :
  challengeableOn ruled trial frazier .defense = some false

#claim "Yrigollen's mild leaning toward police did not make her challengeable" :
  challengeableOn ruled trial yrigollen .defense = some false

#claim "Denial of the challenge to Moe, whose answers conflicted, is upheld" :
  rulingUpheld trial moe .defense false = true

end Cases.C2946035
