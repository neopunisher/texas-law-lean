import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1925-davis-v-state-4151055/case.md`, formalized. -/

namespace Cases.C4151055

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the testimony charged as perjury was given" (date 1923 5 10)

/-- A felony perjury trial: tried to a jury in 1876. -/
def trial : Proceeding := .other true

/-- Not guilty plea, tried to a jury. -/
def juryDemandedAndNotWaived : Bool := true

/-- Nothing contradicted the proof that the grand jury was investigating the assault. -/
def evidenceConflicts : Bool := false

#rules trial juryDemandedAndNotWaived evidenceConflicts

#claim "The judge could assume the uncontroverted fact without submitting it to the jury" :
  judgeMayDecideFact trial juryDemandedAndNotWaived evidenceConflicts = true

#rejected "Appellant: art. I § 15 required the fact to go to the jury" :
  judgeMayDecideFact trial juryDemandedAndNotWaived evidenceConflicts = false

end Cases.C4151055
