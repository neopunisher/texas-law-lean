import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C4278327

#date "the suppression order was signed" (date 2014 4 1)

def orderSigned : Day := date 2014 4 1

/-- The notice of 7 April, signed by an assistant district attorney. Only its
date is used here. -/
def firstNotice : Notice := { filed := date 2014 4 7, signer := .assistantOnOwn }

/-- The amended notice of 5 May, signed by the district attorney. -/
def amendedNotice : Notice := { filed := date 2014 5 5, signer := .prosecutingAttorney }

#rules firstNotice orderSigned

#claim "The State had until 21 April 2014 to perfect its appeal" :
  lastDayToAppeal orderSigned = date 2014 4 21

#claim "The notice of 7 April was filed inside the time" :
  timely orderSigned firstNotice = true

#claim "The district attorney's amended notice of 5 May came too late" :
  timely orderSigned amendedNotice = false

end Cases.C4278327
