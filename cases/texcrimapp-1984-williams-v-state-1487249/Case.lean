import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1984-williams-v-state-1487249/case.md`, formalized. -/

namespace Cases.C1487249

open CR.JuryChargeAndPunishment

#date "the offense was committed (22 March 1979)" (date 1979 3 22)

/-- The charge did not require a finding that the theft in the robbery was
without the owner's consent. It applied the law to the facts on the theory
alleged. No objection is treated as shown: the complaint came as fundamental
error. The sentence date, 16 July 1979, stands in for the trial date. -/
def williamsCharge : Review :=
  { trial := date 1979 7 16, appealDecided := date 1984 1 4 }

/-- The day `reversal` keys the fundamental-error doctrine on. -/
def decided : Day := date 1984 1 4

#rules williamsCharge

#rejected "Supplemental ground: the omission was fundamental error, reversible without objection" :
  reversal { williamsCharge with appealDecided := decided } = some true

end Cases.C1487249
