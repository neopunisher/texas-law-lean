import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2405635

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1985 9 21)
def ruled : Day := date 1985 9 21

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Could never return a verdict that had the effect of assessing death. -/
def casey : Juror := { stances := [.neverDeath] }

/-- Child-care hardship; attention might wander. -/
def haskin : Juror := { preoccupied := true }

/-- Could not assess as little as five years for murder. -/
def scott : Juror := { stances := [.wouldNotConsiderMinimum] }

#rules capitalTrial casey
#rules capitalTrial haskin ruled
#rules capitalTrial scott

#claim "Casey was properly excused" :
  challengeable capitalTrial casey .state = true

#claim "Art. 35.16 lists no ground that reached Haskin" :
  challengeable capitalTrial haskin .state = false

#claim "Haskin's preoccupation was cause for excusing her" :
  otherUnfitnessIsCause ruled haskin = true

#claim "Scott was properly excused: could not consider the minimum for murder" :
  challengeable capitalTrial scott .state = true

end Cases.C2405635
