import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1991-orange-county-v-ware-1663673/case.md`, formalized. -/

namespace Cases.C1663673

def order : DirectAppeal :=
  { grantsOrDeniesInjunction := true, onConstitutionalGround := true }

#date "the temporary injunction was signed" (date 1990 1 1)

#rules order

#claim "The temporary injunction on constitutional grounds may be appealed directly" :
  c_directAppeal order = true

end Cases.C1663673
