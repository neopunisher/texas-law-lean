import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1971-garza-v-state-1534444/case.md`, formalized. -/

namespace Cases.C1534444

#date "the offense was committed" (date 1969 5 2)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1970 3 1
def decided : Day := date 1971 5 26

/-- The missing charge on circumstantial evidence. -/
def circumstantial : Review := { trial := tried, appealDecided := decided }

/-- The "or" wording outside the one objection made. -/
def disjunctive : Review := { trial := tried, appealDecided := decided }

#rules circumstantial

#claim "No circumstantial-evidence charge, no objection or request: no reversal" :
  reversal { circumstantial with trial := tried, appealDecided := decided } = some false

#claim "Disjunctive wording not objected to: not before the court, no reversal" :
  reversal { disjunctive with trial := tried, appealDecided := decided } = some false

end Cases.C1534444
