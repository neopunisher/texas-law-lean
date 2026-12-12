import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2012-vasquez-v-state-2946013/case.md`, formalized. -/

namespace Cases.C2946013

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 2008 11 14)

/-- Stands in for the trial date, which is not given. -/
def tried : Day := date 2009 1 1

/-- The objection at the charge conference, on the record, not in writing. -/
def objection : Complaint := { means := .dictated }

def review : Review :=
  { trial := tried, appealDecided := date 2012 10 3, complaint := some objection }

#rules review

#claim "The objection preserved the complaint about the application paragraph" :
  preserved tried (some objection) = true

#claim "No per se harm: the record must be weighed" :
  reversal review = none

#rejected "Court of appeals: the preserved parties error reverses without weighing" :
  reversal review = some true

end Cases.C2946013
