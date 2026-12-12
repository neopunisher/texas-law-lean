import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1783097

open CR.StatementsAndSuppression

#date "the statements were made" (date 1969 3 1)
def made : Day := date 1969 3 1

/-- Pena: voluntariness challenged by objection before any of it was heard. -/
def pena : JuryIssue := { voluntarinessQuestioned := true }

/-- Israel's written statement, used to impeach him. -/
def israel : Statement :=
  { medium := .written
    custody := { formallyArrested := true }
    warnings := { fromMagistrate := true, silent := true, lawyerPresent := true }
    offeredFor := .impeachment }

#rules pena
#rules israel made

#claim "Pena: the court had to make its own finding, outside the jury, first" :
  s3822_6_findingsRequired pena = true

#claim "Israel: Miranda does not bar the statement used to impeach him" :
  mirandaViolated made israel = true → Bar.miranda ∉ barsOn made israel

#claim "Israel: the statement was admissible to impeach him" :
  admissibleOn made israel = true

end Cases.C1783097
