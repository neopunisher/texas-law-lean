import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2275280

#date "the suppression order was signed" (date 2003 10 7)
def suppressed : Day := date 2003 10 7

/-- The day of the refusal to reconsider is not given; the day the motion was
filed stands in. -/
def refused : Day := date 2004 5 3

/-- The order refusing to reconsider the suppression ruling. -/
def reconsideration : Order := { kind := .refusesReconsideration }

/-- The State's late appeal, at the earliest it could have been filed. -/
def notice : Notice := { filed := date 2004 5 3, certified := some (date 2004 5 3) }

#rules reconsideration notice refused

#claim "The State had no right to appeal the order on the motion for reconsideration" :
  appealableOrder refused reconsideration notice = false

#claim "The State had 15 days from 7 October 2003: the last day was 22 October 2003" :
  lastDayToAppeal suppressed = date 2003 10 22

#claim "An appeal filed in May 2004 was too late for the order of 7 October 2003" :
  timely suppressed notice = false

#rejected "Court of appeals: the order refusing to reconsider is appealable" :
  appealableOrder refused reconsideration notice = true

end Cases.C2275280
