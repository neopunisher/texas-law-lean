import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-fields-v-state-1512654/case.md`, formalized. -/

namespace Cases.C1512654

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the trial (date not stated)" (date 1975 1 1)

/-- Stand-in for the day of trial. -/
def trial : Day := date 1975 1 1

/-- No objection and no requested instruction; the charge did apply the law on
lawfulness; lawfulness was not contested. -/
def review : Review :=
  { trial := trial, appealDecided := date 1976 12 8, complaint := none,
    lawNeverApplied := false, contested := false }

#rules review

#claim "No objection and no request: the convictions are not reversed for the charge" :
  reversal { review with trial := trial } = some false

#rejected "The omission complained of is fundamental error" :
  fundamental { review with trial := trial } = true

end Cases.C1512654
