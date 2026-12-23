import TxLaw.Cases.Harness
import TxLaw.Rules.CN.LegislativeVoteThresholds
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.LegislativeVoteThresholds

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5079791

#date "the Greer County act was passed" (date 1879 2 25)

def passed : Day := date 1879 2 25
/-- Not in the opinion; see case.md. -/
def adjourned : Day := date 1879 4 24
/-- The act under which the company's certificates issued. -/
def certificateAct : Day := date 1881 3 15

/-- Counts are not stated: a vote that meets two-thirds of all members. -/
def house : Vote := full .house 150 150
def senate : Vote := full .senate 31 31

#rules house senate

#claim "In any event the 1879 act was in force before the company acquired any right" :
  art3_39 false adjourned none house senate certificateAct = true

#claim "With the two-thirds direction the act was in force from passage" :
  art3_39 false adjourned (some passed) house senate passed = true

end Cases.C5079791
