import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1565150

#date "the statement was made" (date 1978 8 5)

/-- State's Exhibit 12, read in part to impeach appellant; before it was read
the defense asked the court to determine whether it was voluntary. -/
def exhibit12 : JuryIssue := { voluntarinessQuestioned := true }

#rules exhibit12

#claim "The judge had to make a voluntariness finding, though the use was impeachment" :
  s3822_6_findingsRequired exhibit12 = true

end Cases.C1565150
