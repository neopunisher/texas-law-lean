import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1977-ex-parte-winton-1526926/case.md`, formalized. -/

namespace Cases.C1526926

#date "the offense was committed (stand-in day)" (date 1975 1 1)
def committed : Day := date 1975 1 1

/-- § 30.02(a)(3): "enters a building or habitation and commits or attempts to
commit a felony or theft". No mental state is named. -/
def burglaryByTheft : PE.CulpabilityAndParties.Definition :=
  { prescribes := none, saysNoneRequired := false, offense := .other }

def indictment (d : Day) : CR.PleasAndWaivers.Charging :=
  { presented := d, defect := .missingElement, objected := none, trialDay := date 1975 7 9 }

#rules burglaryByTheft committed

#claim "§ 30.02(a)(3) requires a culpable mental state (§ 6.02(b))" :
  (PE.CulpabilityAndParties.requiredMensOn committed burglaryByTheft).isSome = true

#rules (indictment committed)

#claim "Leaving it out may be raised after the unobjected guilty plea" :
  CR.PleasAndWaivers.forfeited (indictment committed) = false

end Cases.C1526926
