import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-awde-v-dabeit-2369582/case.md`, formalized. -/

namespace Cases.C2369582

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1995 11 1
def signed : Day := date 1995 12 8

#date "the county court signed its judgment" (date 1995 12 8)

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, countyCourtCase := true,
    statuteConstruction := true }

#rules (review signed)

#claim "The judgment in this county court case was not final in the court of appeals" :
  finalInCourtOfAppeals (review signed) = false

#claim "The Supreme Court had jurisdiction" :
  supremeCourtHasJurisdiction (review signed) = true

#claim "Ordinarily there is none in a county court case" :
  finalInCourtOfAppeals { review signed with statuteConstruction := false } = true

end Cases.C2369582
