import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-1984-lerma-v-state-2454368/case.md`, formalized. -/

namespace Cases.C2454368

#date "the offense was committed" (date 1978 3 25)

/-- Guadalupe Lerma and the shot his brother fired. -/
def guadalupe : Complicity :=
  { required := some .reckless, element := .result, acts := [.directed],
    wantedOffense := true, knewOfOffense := true, present := true }

def party : Party := { ownConduct := false, complicity := some guadalupe }

#rules party
#rules guadalupe

#claim "Guadalupe directed the reckless act with intent to assist it: responsible under § 7.02(a)(2)" :
  s7_02a2 guadalupe = true

#claim "Guadalupe is a party to the involuntary manslaughter, though he did not fire" :
  s7_01a party = true

#claim "Charging him without saying principal or accomplice changes nothing" :
  s7_01c .unstated party = true

end Cases.C2454368
