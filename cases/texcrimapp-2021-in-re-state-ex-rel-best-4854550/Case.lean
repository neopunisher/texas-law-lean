import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4854550

#date "the recording order was signed (March 2019)" (date 2019 3 1)

def entered : Day := date 2019 3 1

/-- The order that pretrial DNA testing under art. 38.43 be recorded. -/
def recordingOrder : Order := { kind := .ordersDiscovery }

/-- No notice was filed (the State sought mandamus). Placeholder. -/
def noNotice : Notice := { filed := date 2019 3 1 }

#rules recordingOrder noNotice entered

#claim "The State could take no interlocutory appeal of the recording order under art. 44.01" :
  appealableOrder entered recordingOrder noNotice = false

#claim "The same if the order is classed as any other ruling" :
  appealableOrder entered { kind := .otherRuling } noNotice = false

end Cases.C4854550
