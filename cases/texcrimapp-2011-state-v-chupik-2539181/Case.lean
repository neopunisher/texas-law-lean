import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

namespace Cases.C2539181

#date "the suppression order was signed (stand-in; not stated)" (date 2009 6 1)
def entered : Day := date 2009 6 1

def order : Order := { kind := .grantsSuppression }

/-- Notice by the County Attorney with the (a)(5) certification. -/
def notice : Notice := { filed := date 2009 6 10, certified := some (date 2009 6 10) }

#rules order notice entered

#claim "The State may appeal the suppression order on its certification" :
  mayAppeal entered order notice = true

#rejected "Court of appeals: the State's appeal does not lie without the suppressed evidence in the record" :
  mayAppeal entered order notice = false

end Cases.C2539181
