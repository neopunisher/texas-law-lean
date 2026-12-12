import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2004-bluitt-v-state-1476953/case.md`, formalized. -/

namespace Cases.C1476953

#date "the case was tried (stand-in; the opinion gives no date)" (date 2000 1 1)
def tried : Day := date 2000 1 1

/-- The omitted reasonable-doubt instruction; counsel said "no objection", so
there is no complaint. The sentence was the maximum. -/
def review : Review :=
  { trial := tried, appealDecided := date 2004 6 9, complaint := none,
    punishmentPhase := true, minimumPunishment := false }

#rules review tried

#claim "Saying 'no objection' preserves nothing" :
  preserved review.trial review.complaint = false

#claim "Unpreserved: some harm is not enough" :
  s3619 (preserved review.trial review.complaint) .some = false

#rejected "State: an affirmative 'no objection' waives even egregious harm" :
  s3619 (preserved review.trial review.complaint) .egregious = false

#claim "The omission is left to be weighed, not waived outright" :
  reversal review = none

-- offered; a final conviction
#claim "No reasonable-doubt instruction owed for the final conviction" :
  needsReasonableDoubtCharge true true = false

-- offered; a probation with nothing to show revocation
#claim "No reasonable-doubt instruction owed for the probation" :
  needsReasonableDoubtCharge true true = false

-- offered; a deferred adjudication: neither a conviction nor a probated or suspended sentence
#disputed "No reasonable-doubt instruction owed for the deferred adjudications"
  "art. 37.07, § 3(a)(1) asks for proof beyond a reasonable doubt 'regardless of whether he has previously been charged with or finally convicted of the crime or act'; a deferred adjudication is a charge without a final conviction" :
  needsReasonableDoubtCharge true false = false

end Cases.C1476953
