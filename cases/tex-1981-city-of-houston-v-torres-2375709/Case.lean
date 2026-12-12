import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2375709

#date "the injury was sustained" (date 1974 5 11)

/-- Ninety days allowed by the charter; the City first heard on the 171st day;
an adult who believed the injury trivial. -/
def torres : Notice := { daysAllowed := 90, daysTaken := 171, thoughtTrivial := true }

#rules torres

#claim "The charter's 90-day notice condition bars the claim" : noticeBars torres = true

#rejected "Courts below: Torres's belief that the injury was trivial excused the notice" :
  noticeBars torres = false

end Cases.C2375709
