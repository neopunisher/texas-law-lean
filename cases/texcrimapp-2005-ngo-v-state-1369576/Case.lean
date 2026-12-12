import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2005-ngo-v-state-1369576/case.md`, formalized. -/

namespace Cases.C1369576

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the trial (day not given)" (date 2003 6 1)

/-- Counsel stated he had no objection to the charge; the disjunctive
application paragraphs were contested ground, not an abstract definition. -/
def review : Review :=
  { trial := date 2003 6 1, appealDecided := date 2005 3 16, complaint := none,
    contested := true, abstractOnly := false }

#rules review

#claim "Stating 'no objection' leaves the charge error unpreserved" :
  preserved review.trial review.complaint = false

#rejected "The 'no objection' forfeits review: affirm without weighing the harm" :
  reversal review = some false

#claim "Unpreserved, so 'some' harm would not reverse (egregious harm is needed)" :
  s3619 (preserved review.trial review.complaint) .some = false

end Cases.C1369576
