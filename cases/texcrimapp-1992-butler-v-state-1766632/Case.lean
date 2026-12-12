import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1766632

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial (voir dire ruling)" (date 1989 3 13)

def robberyTrial : Trial := {}

/-- Anxious about lost pay and a trial of several days. -/
def decarlucci : Juror := { preoccupied := true }

#rules robberyTrial decarlucci

#claim "Art. 35.16 is a complete list: her hardship was no ground for cause" :
  challengeable robberyTrial decarlucci .state = false ∧
    challengeable robberyTrial decarlucci .defense = false

#claim "She was not absolutely disqualified" :
  absolutelyDisqualified robberyTrial decarlucci = false

end Cases.C1766632
