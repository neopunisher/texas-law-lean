import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2024-in-re-ce-9480586/case.md`, formalized. -/

namespace Cases.C9480586

open TxLaw.Rules.CP

-- The petition date is not given; it followed the February 2021 hospitalization.
#date "the suit was filed (approximate)" (date 2021 3 1)

def dates : CommonClaims.SuitDates := { filed := date 2021 3 1, ordered := date 2022 6 1 }

/-- The inflicted skull fracture: the conduct the Court says endangered the child. -/
def mother : CommonClaims.ParentFacts := { acts := [.abuseOrNeglect] }

#rules dates mother

#disputed "Ground (E): legally sufficient evidence that the mother engaged in endangering conduct"
  "Entered as one act, the block's course-of-conduct gloss (CaseLaw.singleActEndangers, open) gives no (E); the Court judged the evidence taken together and did not say one act is enough" :
  CommonClaims.groundProved dates mother .endangeringConduct = true

/-- If the rough handling at later visits counts as a second act, (E) follows. -/
example : CommonClaims.groundProved dates { acts := [.abuseOrNeglect, .otherEndangering] }
    .endangeringConduct = true := by decide

end Cases.C9480586
