import TxLaw.Cases.Harness
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-2013-gelinas-v-state-2948201/case.md`, formalized.
The day of the stop is not stated; 1 January 2009 is assumed. -/

namespace Cases.C2948201

#date "the stop was made (assumed)" (date 2009 1 1)
def obtained : Day := date 2009 1 1

/-- The stop on the version the instruction supposed: the trooper saw a
license-plate light that was not white. -/
def stopForNonWhiteLight : Evidence := { act := .stop, sawTrafficViolation := true }

#rules stopForNonWhiteLight obtained

#claim "A light that did not comply made the stop legal: the evidence could be considered" :
  excludedOn obtained stopForNonWhiteLight = false

#rejected "Trial instruction: a light that did not comply made the stop illegal" :
  excludedOn obtained stopForNonWhiteLight = true

end Cases.C2948201
