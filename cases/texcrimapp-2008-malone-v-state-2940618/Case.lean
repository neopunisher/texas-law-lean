import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2008-malone-v-state-2940618/case.md`, formalized. -/

namespace Cases.C2940618

#date "the offense was committed (autumn 2003)" (date 2003 10 1)

def other : List Item := [.presentNearScene, .ownAdmission, .offenseOccurred]

/-- What the court of appeals had left: presence, and proof of the delivery,
with the recording put aside for want of the informant's identification. -/
def withoutRecording : List Item := [.presentNearScene, .offenseOccurred]

/-- Stands for the informant; the block's `tendsToConnect` does not use it. -/
def informant : Witness := {}

#rules informant other

#claim "The other evidence tends to connect Malone with the delivery" :
  tendsToConnect other = true

#claim "Without the recording, presence alone would not connect him" :
  tendsToConnect withoutRecording = false

#rejected "Court of appeals: the other evidence does not tend to connect him" :
  tendsToConnect other = false

end Cases.C2940618
