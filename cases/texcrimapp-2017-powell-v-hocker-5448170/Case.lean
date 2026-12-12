import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5448170

#date "the discovery order was signed (day not stated)" (date 2016 6 1)

/-- Stands in for the day of the order, which the opinion does not give. -/
def entered : Day := date 2016 6 1

/-- The order letting the defense give the defendant copies of discovery. -/
def discoveryOrder : Order := { kind := .ordersDiscovery }

/-- No notice was filed (the State sought mandamus). Placeholder. -/
def noNotice : Notice := { filed := date 2016 6 1 }

#rules discoveryOrder noNotice entered

#claim "The State has no appeal from the discovery order under art. 44.01(a)" :
  appealableOrder entered discoveryOrder noNotice = false

end Cases.C5448170
