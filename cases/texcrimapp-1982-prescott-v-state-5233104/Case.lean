import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5233104

#date "the statement was made (the day of the offense)" (date 1978 3 3)
def made : Day := date 1978 3 3

/-- What he told Officer Collier at the hospital: unrecorded, offered to
impeach his testimony that he had no gun. -/
def hospital : Statement :=
  { custody := { formallyArrested := true },
    offeredFor := .impeachment }

#rules hospital made

#claim "The unrecorded oral statement was not admissible even to impeach" :
  admissibleOn made hospital = false

#claim "The reason is art. 38.22 § 3 as amended in 1977: no recording" :
  barsOn made hospital = [.notRecorded]

end Cases.C5233104
