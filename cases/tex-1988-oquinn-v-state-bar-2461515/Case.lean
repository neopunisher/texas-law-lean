import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1988-oquinn-v-state-bar-2461515/case.md`, formalized. -/

namespace Cases.C2461515

/-- The district court denied O'Quinn's injunction, finding the State Bar Act
and the rules constitutional. -/
def order : DirectAppeal :=
  { grantsOrDeniesInjunction := true, onConstitutionalGround := true }

#date "the injunction was denied" (date 1988 1 1)

#rules order

#claim "A direct appeal lies to the Supreme Court under § 22.001(c)" :
  c_directAppeal order = true

end Cases.C2461515
