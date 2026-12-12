import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SelfDefense
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SelfDefense

/-! The facts of `cases/texcrimapp-1999-granger-v-state/case.md`, formalized. -/

namespace Cases.GrangerVState

#date "the shooting" (date 1995 2 4)
def committed : Day := date 1995 2 4

/-- His written statement: he did not think anybody was inside the car.
`foundReasonable` is `false` here, the court of appeals' own view, to check
that raising the defense does not depend on it. -/
def granger : Mistake := { mistakenAbout := [.personThere], foundReasonable := false }

#rules granger committed

#claim "Entitled to a mistake-of-fact instruction under § 8.02" :
  mistakeRaisedOn committed granger = some true

#rejected "Court of appeals: the defense was not raised, no evidence showing the belief was reasonable" :
  mistakeRaisedOn committed granger = some false

#claim "Whether the belief was reasonable was for the jury, and decides the defense" :
  s8_02aOn committed { granger with foundReasonable := true } = some true ∧
    s8_02aOn committed granger = some false

#claim "If believed and reasonable, the belief leaves no murder" :
  homicideAfterMistakeOn committed .knowing { granger with foundReasonable := true } = some Option.none

end Cases.GrangerVState
