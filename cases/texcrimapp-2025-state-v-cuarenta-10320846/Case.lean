import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C10320846

#date "the deferred disposition order was entered (day not stated)" (date 2023 6 1)

def entered : Day := date 2023 6 1

/-- Filed in time; the day is a placeholder. -/
def notice : Notice := { filed := date 2023 6 1 }

#rules notice entered

#claim "No State appeal under art. 44.01(b) from an order of deferred disposition" :
  mayAppealSentence entered notice .deferredOrder = false

end Cases.C10320846
