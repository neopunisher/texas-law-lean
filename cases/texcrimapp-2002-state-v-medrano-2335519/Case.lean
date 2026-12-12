import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2335519

#date "the suppression order was signed (stand-in; not stated)" (date 1998 6 1)
def entered : Day := date 1998 6 1

/-- The written order granting the pretrial motion to suppress the in-court
identification. -/
def order : Order := { kind := .grantsSuppression }

/-- The State's notice, with its certification. -/
def notice : Notice := { filed := date 1998 6 5, certified := some (date 1998 6 5) }

#rules order notice entered

#claim "The State may appeal the order suppressing the identification" :
  appealableOrder entered order notice = true

#rejected "Court of appeals: no jurisdiction over the State's appeal of this order" :
  appealableOrder entered order notice = false

end Cases.C2335519
