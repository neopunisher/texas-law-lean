import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2017-levinson-alcoser-v-el-pistolon-5447939/case.md`, formalized. -/

namespace Cases.C5447939

def signed : Day := date 2014 6 1
def filed : Day := date 2013 6 1

#date "the trial court signed the order appealed" (date 2014 6 1)

def review : Review :=
  { orderSigned := signed, actionFiled := filed, interlocutory := true,
    conflict := some { inconsistent := true } }

#rules review

#claim "Without a conflict the § 150.002(f) appeal is final in the court of appeals" :
  finalInCourtOfAppeals { review with orderSigned := signed, conflict := none } = true

#claim "The inconsistency with Dunham gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C5447939
