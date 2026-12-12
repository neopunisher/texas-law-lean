import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1466634

#date "the order reducing the sentence was signed" (date 2002 6 25)
def entered : Day := date 2002 6 25

/-- The signed order reducing the sentence already imposed. -/
def order : Order := { kind := .modifiesJudgment }

/-- The State's notice (date not stated; not read for an (a)(2) order). -/
def notice : Notice := { filed := date 2002 7 1 }

#rules order notice entered

#claim "The State may appeal the order reducing the sentence, as one that modifies a judgment" :
  appealableOrder entered order notice = true

#rejected "Court of appeals: the State's appeal of this order does not lie" :
  appealableOrder entered order notice = false

end Cases.C1466634
