import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2000-jimenez-v-state-2187760/case.md`, formalized. -/

namespace Cases.C2187760

open CR.JuryChargeAndPunishment

#date "the offense was committed" (date 1995 9 11)

/-- The trial date is not in the opinion; it does not matter with no complaint. -/
def trial : Day := date 1997 1 1

/-- A punishment-phase parole instruction nobody objected to; fifteen years
assessed; decided on petition for discretionary review on 13 September 2000. -/
def review : Review :=
  { trial := trial, appealDecided := date 2000 9 13, complaint := none,
    punishmentPhase := true }

#rules review

#claim "No objection: the complaint about the charge was not preserved" :
  preserved review.trial review.complaint = false

#claim "Unpreserved: only egregious harm reverses (art. 36.19)" :
  s3619 (preserved review.trial review.complaint) .some = false ∧
  s3619 (preserved review.trial review.complaint) .egregious = true

#rejected "Appellant: constitutional charge error reverses on less than egregious harm" :
  s3619 (preserved review.trial review.complaint) .some = true

end Cases.C2187760
