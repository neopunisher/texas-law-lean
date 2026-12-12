import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1977-key-v-state-5223553/case.md`, formalized. -/

namespace Cases.C5223553

#date "the trial (stand-in: the opinion gives no trial date)" (date 1976 6 1)
def trialDay : Day := date 1976 6 1
def decided : Day := date 1977 9 21

/-- The written, timely objection that the charge did not confine the jury to
false token; overruled. -/
def objection : Complaint := { means := .writing }

/-- The charge let the jury convict by deception or threat, which the
information did not allege. -/
def review : Review :=
  { trial := trialDay, appealDecided := decided, complaint := some objection,
    convictsOnUnallegedTheory := true }

#rules review

#claim "The timely written objection preserved the error" :
  preserved trialDay (some objection) = true

#claim "Judgment reversed for a charge authorizing conviction on an unalleged theory" :
  reversal { review with trial := trialDay } = some true

end Cases.C5223553
