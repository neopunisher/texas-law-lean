import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2021-wheeler-v-state-4856401/case.md`, formalized. -/

namespace Cases.C4856401

#date "the blood was drawn" (date 2016 7 9)
def obtained : Day := date 2016 7 9

/-- The blood warrant: the officer signed the affidavit without swearing to it,
and knew it. -/
def bloodWarrant : Warrant := { affidavitSworn := false, officerKnewDefect := true }

def bloodEvidence : Evidence := { act := .bloodDraw, warrant := some bloodWarrant }

#rules bloodEvidence obtained

#claim "The good-faith exception does not apply" :
  s3823b bloodEvidence = false

#claim "The blood evidence is excluded" :
  excludedOn obtained bloodEvidence = true

#rejected "Trial court: the good-faith exception lets the blood evidence in" :
  excludedOn obtained bloodEvidence = false

end Cases.C4856401
