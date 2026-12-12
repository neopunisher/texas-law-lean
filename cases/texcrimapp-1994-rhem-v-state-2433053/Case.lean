import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1994-rhem-v-state-2433053/case.md`, formalized. -/

namespace Cases.C2433053

#date "the plea was taken and judgment entered" (date 1991 7 24)

/-- Nolo contendere under a plea bargain; 25 years and a $50,000 fine, taken to
be within the recommendation; the notice of appeal (sufficiency of the
evidence) showed neither permission nor a ruled-on pretrial motion. -/
def rhem : BargainAppeal :=
  { agreedRecommendation := true, withinRecommendation := true }

#rules rhem

#claim "The trial court's permission was needed to appeal" :
  needsPermission rhem = true

#claim "Without it the sufficiency complaint may not be appealed" :
  mayProsecuteAppeal rhem = false

#rejected "Appellant: the sufficiency of the evidence may be raised on appeal without permission" :
  mayProsecuteAppeal rhem = true

end Cases.C2433053
