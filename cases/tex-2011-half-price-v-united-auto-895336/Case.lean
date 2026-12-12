import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2011-half-price-v-united-auto-895336/case.md`, formalized. -/

namespace Cases.C895336

def signed : Day := date 2008 6 1
def filed : Day := date 2007 6 1

#date "the trial court signed the order appealed" (date 2008 6 1)

def review : Review :=
  { orderSigned := signed, actionFiled := filed, countyCourtCase := true,
    statuteConstruction := true,
    conflict := some { wouldOverrule := true, inconsistent := true } }

/-- The court's stated route: county-court finality, then the conflict exception. -/
def countyRoute : Review := { review with statuteConstruction := false }

#rules review

#claim "A county-court case with no exception is final in the court of appeals" :
  finalInCourtOfAppeals { countyRoute with orderSigned := signed, conflict := none } = true

#claim "The conflict alone gives the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction { countyRoute with orderSigned := signed } = true

#claim "The Supreme Court has jurisdiction on the facts as a whole" :
  supremeCourtHasJurisdiction { review with orderSigned := signed } = true

end Cases.C895336
