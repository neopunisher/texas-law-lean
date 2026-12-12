import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1976-mott-v-state-2430627/case.md`, formalized. -/

namespace Cases.C2430627

#date "the offense was committed (stand-in; not stated)" (date 1975 1 15)

/-- Trial and appellate decision: the block's dated rules key on these. -/
def tried : Day := date 1975 6 1
def decided : Day := date 1976 11 17

def disjunctiveMentalState : Review :=
  { trial := tried, appealDecided := decided,
    convictsOnUnallegedTheory := false }

def abstractParties : Review :=
  { trial := tried, appealDecided := decided, lawNeverApplied := false }

#rules disjunctiveMentalState

#claim "Disjunctive mental states, no objection: not fundamental, no reversal" :
  reversal { disjunctiveMentalState with trial := tried, appealDecided := decided } = some false

#claim "Abstract law of parties not applied, no objection: no reversal" :
  reversal { abstractParties with trial := tried, appealDecided := decided } = some false

end Cases.C2430627
