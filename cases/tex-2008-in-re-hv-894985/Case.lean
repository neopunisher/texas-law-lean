import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2008-in-re-hv-894985/case.md`, formalized. -/

namespace Cases.C894985

def signed : Day := date 2004 6 1
def filed : Day := date 2003 10 1

#date "the trial court signed the order appealed" (date 2004 6 1)

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    importantError := true, conflict := some { inconsistent := true } }

#rules review

#rejected "The State: an error of law requiring correction alone gives jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed, conflict := none } = true

#claim "For a case filed after September 1, 2003, inconsistency is a conflict" :
  holdsDifferently { inconsistent := true } filed = true

#claim "The conflict gives the Supreme Court jurisdiction over the suppression appeal" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C894985
