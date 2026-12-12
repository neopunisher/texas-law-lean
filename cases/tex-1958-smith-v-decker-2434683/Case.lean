import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of `cases/tex-1958-smith-v-decker-2434683/case.md`, formalized. -/

namespace Cases.C2434683

/-- The district court's judgment: an injunction against enforcing the Bail
Bond Law was asked and refused, the Act being held constitutional. -/
def judgment : DirectAppeal :=
  { grantsOrDeniesInjunction := true, onConstitutionalGround := true }

#date "the district court's judgment was signed (decision date standing in)" (date 1958 4 30)

#rules judgment

#claim "A direct appeal lies to the Supreme Court from the judgment refusing the injunction" :
  c_directAppeal judgment = true

end Cases.C2434683
