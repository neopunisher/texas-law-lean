import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1675432

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial (voir dire rulings)" (date 1981 3 1)

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Equivocated throughout on whether his scruples would affect him. -/
def sliger : Juror := { stances := [.neverDeath], vacillates := true }

/-- Could never convict of capital murder on circumstantial evidence. -/
def allen : Juror := { stances := [.neverConvictOnKindOfEvidence] }

/-- Had a conclusion on guilt that would influence his verdict. -/
def barnes : Juror := { conclusion := some { saysWillInfluence := true } }

#rules capitalTrial sliger
#rules capitalTrial allen
#rules capitalTrial barnes

#claim "No error in sustaining the State's challenge to Sliger" :
  rulingUpheld capitalTrial sliger .state true = true

#claim "No error in granting the State's challenge to Allen" :
  challengeable capitalTrial allen .state = true

#claim "Barnes was correctly excused for his conclusion on guilt" :
  challengeable capitalTrial barnes .state = true

end Cases.C1675432
