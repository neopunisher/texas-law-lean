import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1983-newton-v-state-2407737/case.md`, formalized. -/

namespace Cases.C2407737

#date "the trial (stand-in: the opinion gives no trial date)" (date 1980 1 1)
def trialDay : Day := date 1980 1 1
def decided : Day := date 1983 4 13

/-- The acts the application paragraph told the jury to find for aggravated
robbery, the charged offense. -/
def aggravatedParagraph : List String :=
  ["in the course of committing theft", "intent to obtain property",
   "without effective consent", "intent to deprive", "used and exhibited a deadly weapon",
   "intentionally and knowingly placed in fear of imminent bodily injury"]

/-- The acts it told the jury to find for robbery, the offense of conviction:
none, only "committed the offense of robbery, as herein defined". -/
def robberyParagraph : List String := []

def review : Review :=
  { trial := trialDay, appealDecided := decided, complaint := none,
    lawNeverApplied := robberyParagraph.isEmpty }

#rules review

#claim "Reversed: the charge never applied the law of robbery to the facts" :
  reversal { review with trial := trialDay, appealDecided := decided } = some true

end Cases.C2407737
