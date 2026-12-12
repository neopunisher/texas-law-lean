import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2010-jennings-v-state-2004052/case.md`, formalized. -/

namespace Cases.C2004052

#date "the case was tried (stand-in; the opinion gives no date)" (date 2007 1 1)
def tried : Day := date 2007 1 1

/-- The verdict form left out "not guilty" for the lesser offense; no objection. -/
def review : Review :=
  { trial := tried, appealDecided := date 2010 1 27, complaint := none,
    contested := true }

#rules review

#claim "Unobjected verdict-form error is still reviewed: egregious harm reverses" :
  s3619 (preserved review.trial review.complaint) .egregious = true

#claim "Some harm would not be enough without an objection" :
  s3619 (preserved review.trial review.complaint) .some = false

#claim "Neither affirmed nor reversed outright: remanded to weigh the harm" :
  reversal review = none

#rejected "Court of appeals: not objecting waived the complaint, so affirm" :
  reversal review = some false

end Cases.C2004052
