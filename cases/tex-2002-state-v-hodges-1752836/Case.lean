import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-2002-state-v-hodges-1752836/case.md`, formalized. -/

namespace Cases.C1752836

/-- A permanent injunction resting on § 162.015 being unconstitutional as applied. -/
def judgment : DirectAppeal :=
  { grantsOrDeniesInjunction := true, onConstitutionalGround := true }

#date "the judgment enjoining the party was signed" (date 2002 7 1)

#rules judgment

#claim "Direct appeal jurisdiction under § 22.001(c)" :
  c_directAppeal judgment = true

end Cases.C1752836
