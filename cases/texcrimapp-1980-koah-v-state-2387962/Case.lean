import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! Koah v. State (1980): see case.md. -/

namespace Cases.C2387962

#date "the sale of the unregistered security" (date 1973 6 30)
def committed : Day := date 1973 6 30

/-- Art. 581-29, V.A.C.S.: no culpable mental state named, none expressly excused. -/
def unregisteredSale : Definition := { prescribes := none, saysNoneRequired := false, offense := .other }

#rules unregisteredSale committed

#claim "The offense requires intent, knowledge or recklessness" :
  requiredMensOn committed unregisteredSale = some .reckless

#claim "An indictment alleging intent charges a sufficient culpable mental state" :
  s6_02a (requiredMensOn committed unregisteredSale) (some .intentional) = true

#rejected "Appellant: the proper culpable mental state is 'knowingly'" :
  requiredMensOn committed unregisteredSale = some .knowing

end Cases.C2387962
