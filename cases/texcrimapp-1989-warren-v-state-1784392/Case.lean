import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1784392

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial (voir dire rulings)" (date 1982 12 31)

def robberyTrial : Trial := {}

/-- Could not convict on one witness's testimony without more evidence. -/
def chapman : Juror := { stances := [.neverConvictOnKindOfEvidence] }

/-- Could not assess life for a robbery without bodily injury. -/
def egleston : Juror := { stances := [.wouldNotConsiderMaximum] }

#rules robberyTrial chapman
#rules robberyTrial egleston

#claim "Neither juror was absolutely disqualified, so the sua sponte excusals were error" :
  absolutelyDisqualified robberyTrial chapman = false ∧
    absolutelyDisqualified robberyTrial egleston = false

#claim "Chapman was subject to a challenge for cause" :
  challengeable robberyTrial chapman .state = true

#claim "Egleston was subject to a challenge for cause" :
  challengeable robberyTrial egleston .state = true

end Cases.C1784392
