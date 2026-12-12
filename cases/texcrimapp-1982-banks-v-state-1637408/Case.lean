import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1637408

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1980 4 15)

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- "would automatically vote against the death penalty, regardless of what the
facts were" (Swanger; Rogers answered the same). -/
def swanger : Juror := { stances := [.neverDeath] }
def rogers : Juror := { stances := [.neverDeath] }

#rules capitalTrial swanger

#claim "Swanger was properly excused for cause" :
  challengeable capitalTrial swanger .state = true

#claim "Rogers was properly excused for cause" :
  challengeable capitalTrial rogers .state = true

end Cases.C1637408
