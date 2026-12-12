import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5211455

#date "the arrest (day not given; the day of decision stands in)" (date 1969 11 12)
def arrested : Day := date 1969 11 12

/-- Before Judge Davis about two hours after arrest; the card's warnings. -/
def magistration : Magistration :=
  { takenBeforeMagistrate := true, hours := 2, county := .countyOfArrest,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .appointedCounselIfIndigent,
      .examiningTrial, .rightToSilence, .statementNotRequiredAndUsable, .counselAtInterview,
      .terminateInterview] }

#rules magistration arrested

#claim "The warnings left out nothing art. 15.17 requires" :
  missingWarnings arrested magistration = []

#claim "Appellant's rights were protected as required under art. 15.17" :
  breached arrested magistration = false

end Cases.C5211455
