import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1369551

#date "the suppression order was signed (stand-in; not stated)" (date 2004 3 1)
def entered : Day := date 2004 3 1

/-- The order granting the motion to suppress. -/
def order : Order := { kind := .grantsSuppression }

/-- Timely notice; the district attorney's certifying affidavit attached. -/
def notice : Notice := { filed := date 2004 3 5, certified := some (date 2004 3 5) }

#rules order notice entered

#claim "The State perfected its appeal, the certification attached to the notice sufficing" :
  mayAppeal entered order notice = true

#rejected "Court of appeals: the appeal fails because the certification is not in the notice" :
  mayAppeal entered order notice = false

end Cases.C1369551
