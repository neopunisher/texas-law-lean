import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1511441

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial began (voir dire rulings)" (date 1978 8 14)

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Heard of the case in the media; holds an opinion on guilt that would
influence the verdict (three veniremen). -/
def mediaVenireman : Juror := { conclusion := some { saysWillInfluence := true } }

/-- Would vote against death whatever the facts. -/
def guidry : Juror := { stances := [.neverDeath] }

#rules capitalTrial mediaVenireman
#rules capitalTrial guidry

#claim "The three veniremen with a conclusion on guilt were subject to a challenge for cause" :
  challengeable capitalTrial mediaVenireman .state = true ∧
    challengeable capitalTrial mediaVenireman .defense = true

#claim "They were not absolutely disqualified, so not to be excused on the court's own motion" :
  absolutelyDisqualified capitalTrial mediaVenireman = false

#claim "Guidry was properly excused on the State's challenge" :
  challengeable capitalTrial guidry .state = true

#claim "Sustaining the State's challenge to Guidry was not error" :
  rulingUpheld capitalTrial guidry .state true = true

end Cases.C1511441
