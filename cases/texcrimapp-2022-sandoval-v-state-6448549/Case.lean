import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2022-sandoval-v-state-6448549/case.md`. -/

namespace Cases.C6448549

#date "the statements were made (year of the cause number)" (date 2015 1 1)

/-- Voluntariness litigated on a motion to suppress; no request for findings. -/
def issue : JuryIssue := { voluntarinessQuestioned := true }

#rules issue

#claim "Written findings on voluntariness were required (§ 6)" :
  s3822_6_findingsRequired issue = true

end Cases.C6448549
