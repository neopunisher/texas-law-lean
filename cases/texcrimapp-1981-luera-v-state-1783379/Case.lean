import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1981-luera-v-state-1783379/case.md`, formalized. -/

namespace Cases.C1783379

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed (date not stated; stand-in)" (date 1978 1 1)

/-- Count one: shot at Robinson with a gun and narrowly missed him. -/
def attemptedMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "Robinson",
    elements := ["uses a gun as a deadly weapon"], attempt := true,
    averred := ["uses a gun as a deadly weapon"] }

def assaultByThreat : Offense :=
  { mental := .knowing, injury := 0, victim := "Robinson",
    elements := ["uses a gun as a deadly weapon"] }

def assaultByInjury : Offense :=
  { mental := .reckless, injury := 1, victim := "Robinson",
    elements := ["uses a gun as a deadly weapon"] }

def review : Review :=
  { trial := date 1978 6 1, appealDecided := date 1983 10 26, complaint := none,
    convictsOnUnallegedTheory := !lesserIncluded assaultByInjury attemptedMurder }

#rules assaultByThreat attemptedMurder
#rules assaultByInjury attemptedMurder
#rules review

#claim "The threat theory is included in the attempted murder count" :
  lesserIncluded assaultByThreat attemptedMurder = true

#rejected "State: the bodily-injury theory is a lesser included offense" :
  lesserIncluded assaultByInjury attemptedMurder = true

#claim "Reversed for fundamental error without objection" :
  reversal review = some true

#claim "Art. 37.09(1): the threat theory meets it, the bodily-injury theory does not" :
  s3709_1 assaultByThreat attemptedMurder = true ∧
    s3709_1 assaultByInjury attemptedMurder = false

end Cases.C1783379
