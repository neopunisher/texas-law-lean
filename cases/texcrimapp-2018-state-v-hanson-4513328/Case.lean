import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4513328

#date "the amended order was signed" (date 2015 6 25)

def amendedOrderSigned : Day := date 2015 6 25

/-- The State's notice from the amended order. -/
def notice : Notice := { filed := date 2015 7 13 }

#rules notice amendedOrderSigned

#claim "The notice filed 13 July 2015, 18 days after the amended order was signed, was timely" :
  timely amendedOrderSigned notice = true

end Cases.C4513328
