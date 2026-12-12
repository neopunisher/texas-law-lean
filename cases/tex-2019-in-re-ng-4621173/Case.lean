import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2019-in-re-ng-4621173/case.md`, formalized. -/

namespace Cases.C4621173

open TxLaw.Rules.CP

-- The petition date is not given; the day of the allegations stands in.
#date "the suit was filed (approximate)" (date 2015 10 25)

/-- The ground the court of appeals declined to review. -/
def groundD : CommonClaims.Ground := .endangeringSurroundings

/-- The mother challenged it on appeal. -/
def challenged : Bool := true

#rules groundD challenged

#claim "The challenged (D) finding must be reviewed although (O) supports the judgment" :
  CommonClaims.appealsMustReview .endangeringSurroundings challenged = true

#claim "The challenged (E) finding must be reviewed although (O) supports the judgment" :
  CommonClaims.appealsMustReview .endangeringConduct challenged = true

#rejected "Court of appeals: with (O) upheld, (D) and (E) need not be reviewed" :
  CommonClaims.appealsMustReview .endangeringSurroundings challenged = false

end Cases.C4621173
