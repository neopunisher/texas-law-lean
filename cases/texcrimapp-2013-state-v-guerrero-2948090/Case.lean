import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `case.md` (CourtListener cluster 2948090), formalized. -/

namespace Cases.C2948090

#date "the plea was taken" (date 1998 9 10)
def pleaDay : Day := date 1998 9 10

/-- Possession of less than two ounces of marijuana, pleaded to without counsel. -/
def plea : PleaContext := { charge := .misdemeanor }

#rules plea pleaDay

#claim "Art. 26.13 owed no admonishment on this misdemeanor plea" :
  requiredList plea pleaDay = []

#rejected "He had to be admonished on deportation" :
  required plea pleaDay .deportation = true

end Cases.C2948090
