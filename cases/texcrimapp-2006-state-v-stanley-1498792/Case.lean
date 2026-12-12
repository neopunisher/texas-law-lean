import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1498792

#date "the dismissal order was signed (stand-in; not stated)" (date 2004 6 1)
def entered : Day := date 2004 6 1

/-- The signed order dismissing all charges after the evidence closed in a bench
trial. It makes no finding on any element. -/
def order : Order := { kind := .dismissesCharge, pleadedToBench := true }

/-- The State's notice (date not stated; not read for an (a)(1) order). -/
def notice : Notice := { filed := date 2004 6 8 }

#rules order notice entered

#claim "The State may appeal the dismissal ordered after jeopardy attached" :
  appealableOrder entered order notice = true

#rejected "Court of appeals: a dismissal ordered after jeopardy attached is not appealable" :
  appealableOrder entered order notice = false

end Cases.C1498792
