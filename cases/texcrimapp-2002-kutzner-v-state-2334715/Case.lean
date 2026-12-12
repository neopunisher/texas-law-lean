import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
import TxLaw.Rules.CR.DnaTesting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2334715

#date "the motion for DNA testing was filed" (date 2001 7 16)
def filed : Day := date 2001 7 16

/-- The appeal from the denial of testing in a death sentence case. -/
def dnaAppeal : Appeal :=
  { kind := .criminal, trialCourtsHaveJurisdiction := true, restrictedByLaw := true }

#rules dnaAppeal filed

#claim "No court of appeals jurisdiction: the law restricts it" :
  coaHasJurisdiction filed dnaAppeal = some false

#rejected "State: the appeal lies in a court of appeals" :
  coaHasJurisdiction filed dnaAppeal = some true

#claim "The restriction bars the courts of appeals whether the proceeding is civil or criminal" :
  coaHasJurisdiction filed { dnaAppeal with kind := .civil } = some false

#claim "Art. 64.05: the appeal goes directly to the Court of Criminal Appeals" :
  TxLaw.Rules.CR.DnaTesting.appealGoesTo true true = .courtOfCriminalAppeals

end Cases.C2334715
