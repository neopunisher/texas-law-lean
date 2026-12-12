import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2008-oursbourn-v-state-2334003/case.md`. -/

namespace Cases.C2334003

#date "the statement was made" (date 2003 11 24)
def made : Day := date 2003 11 24

/-- What the trial evidence raised: his state of mind, no force, threat or
promise. -/
def issue : JuryIssue :=
  { voluntarinessRaisedByEvidence := true, coercionRaisedByEvidence := false }

/-- The videotaped statement: Miranda warnings, a waiver, a lie about the
line-up. -/
def statement : Statement :=
  { custody := { formallyArrested := true },
    warnings := { silent := true, usedInCourt := true, lawyerPresent := true,
                  appointedLawyer := true },
    expresslyWaived := true,
    recording := some {},
    officerMisstatedEvidence := true,
    offenseSection := "29.03" }

#rules issue
#rules made statement

#claim "Art. 38.22 § 6 voluntariness instruction required" :
  s3822_6_instruction issue = true

#claim "No art. 38.23 instruction: no police overreaching" :
  voluntariness3823_instruction issue = false

#claim "Lying about the evidence was not police overreaching" :
  coerced statement = false

end Cases.C2334003
