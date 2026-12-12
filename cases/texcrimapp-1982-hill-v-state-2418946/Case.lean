import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1982-hill-v-state-2418946/case.md`, formalized. -/

namespace Cases.C2418946

open CR.JuryChargeAndPunishment

#date "the offense was committed (25 February 1979); the trial date is not stated" (date 1979 2 25)

/-- The application paragraph required theft of Paula Cagle's property, but
neither "in the course of committing theft" nor, in its place, "without the
effective consent of the owner". It applied the law to the facts on the theory
alleged, so neither of the block's two marks of fundamental error is set. No
objection is treated as shown. The day of trial is assumed. -/
def hillCharge : Review :=
  { trial := date 1980 1 1, appealDecided := date 1982 9 22, elementOmitted := true }

/-- The day `reversal` keys the fundamental-error doctrine on. Naming it in the
claim marks the claim as using the dated rule. -/
def decided : Day := date 1982 9 22

#rules hillCharge

#claim "Affirmed: the reversal stands, the omission being fundamental error without objection" :
  reversal { hillCharge with appealDecided := decided } = some true

end Cases.C2418946
