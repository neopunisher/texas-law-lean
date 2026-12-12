import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of
`cases/tex-2022-industrial-specialists-v-blanchard-6476872/case.md`,
formalized. -/

namespace Cases.C6476872

#date "the application for permissive appeal was filed (date not stated)" (date 2019 6 1)

def applied : Day := date 2019 6 1

/-- The petition for review of the refusal. The trial court had permitted the
appeal. -/
def review : Review :=
  { orderSigned := date 2019 5 25, actionFiled := date 2016 1 1, interlocutory := true,
    permissive := true }

#rules review

#claim "No statute required the court of appeals to state specific reasons for refusing" :
  g_mustStateReason applied false = false

#claim "The Supreme Court may review the permitted appeal though the court of appeals refused it: the order is not final below" :
  finalInCourtOfAppeals review = false

end Cases.C6476872
