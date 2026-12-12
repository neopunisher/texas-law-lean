import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1634046

#date "the order granting a new trial was signed" (date 1991 7 3)

def entered : Day := date 1991 7 3

/-- "Order Granting New Trial as to Punishment Only". -/
def julyOrder : Order := { kind := .grantsNewTrial }

/-- The State's notice, filed no earlier than the February 1992 order it appealed. -/
def notice : Notice := { filed := date 1992 2 4 }

#rules julyOrder notice entered

#claim "The July order was one the State could appeal (art. 44.01(a)(3))" :
  appealableOrder entered julyOrder notice = true

#claim "The State's attack on the July order was too late (15 days)" :
  timely entered notice = false

#claim "The State could not then appeal the July order" :
  mayAppeal entered julyOrder notice = false

#rejected "Court of Appeals: the July order could be reviewed and set aside in this appeal" :
  mayAppeal entered julyOrder notice = true

end Cases.C1634046
