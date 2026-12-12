import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2011-taylor-v-state-2292714/case.md`, formalized. -/

namespace Cases.C2292714

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the earliest offense alleged" (date 2002 9 1)

/-- Stands in for the trial date, which is not given. -/
def tried : Day := date 2006 1 1

/-- The § 8.07(b) instruction: nobody asked, the evidence showed juvenile acts. -/
def ageInstruction : Instruction :=
  { subject := .ageLimit, requested := false, raisedByEvidence := true }

def review : Review :=
  { trial := tried, appealDecided := date 2011 3 9, complaint := none }

#rules ageInstruction
#rules review

#claim "Omitting the § 8.07(b) instruction was error though nobody asked" :
  isError ageInstruction = true

#rejected "State: without a request, leaving out the § 8.07(b) instruction is not error" :
  isError ageInstruction = false

#claim "No objection: some harm would not reverse, egregious harm would" :
  s3619 (preserved tried none) .some = false ∧
    s3619 (preserved tried none) .egregious = true

#claim "Harm had to be weighed on the whole record" :
  reversal review = none

end Cases.C2292714
