import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2008-in-re-jorden-894964/case.md`, formalized. -/

namespace Cases.C894964

open TxLaw.Rules.CP.AppellateJurisdiction

def signed : Day := date 2005 6 1
def filed : Day := date 2005 5 1

#date "the trial court refused leave to depose (placeholder day)" (date 2005 6 1)

/-- The order on the Rule 202 petition. -/
def depositionOrder (d : Day) : Order :=
  { signed := d, actionFiled := filed, motion := .discovery, outcome := .denied }

/-- The split among courts of appeals, offered as a ground for review of an
order that is neither final nor appealable. -/
def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true,
    appealableOrder := false,
    conflict := some { inconsistent := true, wouldOverrule := true } }

#rules (depositionOrder signed)
#rules (review signed)

#claim "A presuit deposition order is not appealable under § 51.014(a)" :
  appealableByRight (depositionOrder signed) = false

#claim "The split alone does not invoke the Court's conflicts jurisdiction" :
  supremeCourtHasJurisdiction (review signed) = false

end Cases.C894964
