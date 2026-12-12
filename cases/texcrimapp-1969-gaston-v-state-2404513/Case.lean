import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1969-gaston-v-state-2404513/case.md`, formalized. -/

namespace Cases.C2404513

#date "the confession was signed" (date 1967 6 23)
def made : Day := date 1967 6 23

/-- Written, signed confession in custody after the magistrate's warnings. -/
def confession : Statement :=
  { medium := .written, custody := { formallyArrested := true },
    warnings := { fromMagistrate := true, silent := true, usedAtTrial := true },
    answeredAfterWarnings := true,
    writing := { signed := true, showsWarnings := true } }

/-- Voluntariness was litigated outside the jury; nothing on it went to the jury. -/
def issue : JuryIssue :=
  { voluntarinessQuestioned := true, voluntarinessRaisedByEvidence := false }

#rules confession made

#claim "The written confession was admissible" : admissibleOn made confession = true

#claim "The voluntariness question called for findings by the judge" :
  s3822_6_findingsRequired issue = true

#claim "No jury instruction on voluntariness was owed" : s3822_6_instruction issue = false

end Cases.C2404513
