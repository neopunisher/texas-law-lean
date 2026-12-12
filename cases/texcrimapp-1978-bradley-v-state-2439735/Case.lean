import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-bradley-v-state-2439735/case.md`, formalized. -/

namespace Cases.C2439735

open CR.JuryChargeAndPunishment

#date "the trial (assumed; not in the opinion)" (date 1975 7 1)
def trialDay : Day := date 1975 7 1
def decided : Day := date 1978 1 18

/-- An element left out of the law of the case. -/
def omitted : Instruction := { subject := .lawOfTheCase, requested := false }

/-- The application paragraph applied the law on the indicted theory but did not
require a finding of no effective consent. -/
def charge : Review :=
  { trial := trialDay, appealDecided := decided, complaint := none, elementOmitted := true }

#rules charge omitted

#claim "Omitting an element is error though not requested" :
  isError omitted = true

#claim "Reversed: the charge omitting an element was fundamentally defective without objection" :
  reversal { charge with trial := trialDay, appealDecided := decided } = some true

end Cases.C2439735
