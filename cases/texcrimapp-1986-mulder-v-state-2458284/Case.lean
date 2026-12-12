import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1986-mulder-v-state-2458284/case.md`, formalized. -/

namespace Cases.C2458284

open TxLaw.Rules.CR

#date "the break-in" (date 1979 8 10)

/-- Roger Green: furnished the shotguns and truck, to be paid from the proceeds. -/
def green : StatementsAndSuppression.Witness := { affirmativeAct := true, sharedIntent := true }

/-- Glen: both Hamiltons identified him as the intruder. -/
def glen : List StatementsAndSuppression.Item := [.eyewitness]

/-- Claude: asked directions to the house the afternoon before; blood match. -/
def claude : List StatementsAndSuppression.Item := [.presentNearScene, .physicalTrace]

#rules green glen

#claim "Green is charged to the jury as an accomplice as a matter of law" :
  StatementsAndSuppression.accompliceCharge green = .instructAccomplice

#claim "His testimony needs corroboration" :
  StatementsAndSuppression.corroborationRequired green = true

#claim "Glen: the other evidence corroborates Green" :
  StatementsAndSuppression.maySustainConviction green glen = true

#claim "Claude: the other evidence tends to connect him with the offense" :
  StatementsAndSuppression.maySustainConviction green claude = true

#rejected "Claude: the evidence without Green's testimony is insufficient" :
  StatementsAndSuppression.maySustainConviction green claude = false

end Cases.C2458284
