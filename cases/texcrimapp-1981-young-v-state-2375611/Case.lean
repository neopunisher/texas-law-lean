import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1981-young-v-state-2375611/case.md`, formalized. -/

namespace Cases.C2375611

open CR.JuryChargeAndPunishment

#date "the offense was committed (3 December 1977); the trial date is not stated" (date 1977 12 3)

/-- The application paragraph applied the law to the facts on the offense
alleged, but did not require a finding that the appropriation was without the
owner's effective consent, which the indictment alleged. No objection is shown.
It submitted no other theory, and it did apply the law, so neither of the
block's two marks of fundamental error is set. The day of trial is assumed. -/
def youngCharge : Review :=
  { trial := date 1978 6 1, appealDecided := date 1981 5 13, elementOmitted := true }

#rules youngCharge

#claim "Reversed: the charge omitting an element was fundamentally defective without objection" :
  reversal youngCharge = some true

end Cases.C2375611
