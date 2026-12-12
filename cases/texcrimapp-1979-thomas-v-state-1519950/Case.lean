import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.PE.RepeatFelonyOffenders
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1979-thomas-v-state-1519950/case.md`, formalized. -/

namespace Cases.C1519950

def committed : Day := date 1977 6 1
#date "the offense was committed (assumed; not in the opinion)" committed
def trialDay : Day := date 1978 1 1
def decided : Day := date 1979 9 19

def attempt : PE.CulpabilityAndParties.Attempt :=
  { intended := .first, mind := { consciousObjective := true }, step := .other true }

/-- Attempted murder (second degree) with one prior felony. -/
def thomas : PE.RepeatFelonyOffenders.Facts :=
  { grade := .second, priors := [{ kind := .other }] }

/-- Errors only outside the application of the offense of conviction. -/
def charge : CR.JuryChargeAndPunishment.Review :=
  { trial := trialDay, appealDecided := decided, complaint := none }

#rules attempt
#rules thomas
#rules charge

#claim "Criminal attempt to commit murder is a felony of the second degree" :
  PE.CulpabilityAndParties.attemptGradeOn committed attempt = some .second

#claim "The prior felony makes him liable to punishment for a first degree felony" :
  PE.RepeatFelonyOffenders.punishment thomas = .forGrade .first

#claim "That range is life or 5 to 99 years: no less than 5 years" :
  PE.RepeatFelonyOffenders.minimum (PE.RepeatFelonyOffenders.punishment thomas) = .years 5

#claim "That range reaches confinement for life" :
  maxConfinement .first = .life

#claim "Affirmed: the unobjected charge errors are not fundamental error" :
  CR.JuryChargeAndPunishment.reversal
    { charge with trial := trialDay, appealDecided := decided } = some false

end Cases.C1519950
