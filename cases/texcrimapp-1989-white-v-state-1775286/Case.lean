import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1989-white-v-state-1775286/case.md`, formalized. -/

namespace Cases.C1775286

open TxLaw.Rules.CR.StatementsAndSuppression

def taken : Day := date 1977 3 8
#date "the statement was made (8 March 1977)" taken

/-- The warnings printed on State's Exhibit 28. -/
def exhibit28 : Warnings :=
  { silent := true, usedInCourt := true, lawyerPresent := true,
    appointedLawyer := true, terminate := true }

/-- The written confession taken in Myrtle Beach. -/
def confession : Statement :=
  { medium := .written, custody := { formallyArrested := true, atPoliceStation := true },
    warnings := exhibit28, expresslyWaived := true,
    writing := { signed := true, showsWarnings := true, showsWaiver := true },
    takenBy := .otherState }

/-- No voluntariness issue was made before the jury. -/
def atTrial : JuryIssue := {}

#rules confession taken atTrial

#claim "The warnings on the face of the statement satisfy art. 38.22 § 2(a)" :
  s3822_2a confession.warnings = true

#claim "The written statement meets § 2 as the court quoted it" :
  s3822_2 (date 1977 8 29) confession = true

#claim "Affirmed: the confession was admissible (on the day it was taken)" :
  admissibleOn taken confession = true

#claim "No § 6 voluntariness instruction was required" :
  s3822_6_instruction atTrial = false

#rejected "Appellant: the wording differed from the statute, so the statement was inadmissible" :
  admissibleOn taken confession = false

end Cases.C1775286
