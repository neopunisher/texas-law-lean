import TxLaw.Cases.Harness
import TxLaw.Rules.CP.CommonClaims
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1997-newman-v-obersteller-2427962/case.md`, formalized. -/

namespace Cases.C2427962

#date "the suit was filed (stand-in day)" (date 1994 1 1)

def filed : Day := date 1994 1 1
def signed : Day := date 1995 8 1

/-- Student and parents against the school district and its coach; the
district's summary judgment became final. -/
def suit (d : Day) : CP.CommonClaims.ElectionFacts :=
  { filed := d, sued := .bothAtOnce, judgmentForOrAgainstUnit := true }

/-- The petition for review from the court of appeals' refusal of jurisdiction. -/
def review (d : Day) : CP.AppellateJurisdiction.Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true,
    under51_014a := [5], conflict := some { wouldOverrule := true } }

#rules (suit filed)
#rules (review signed)

#claim "§ 101.106: the judgment for the district bars further action against Newman" :
  CP.CommonClaims.employeeDismissed (suit filed) = true

#claim "The Supreme Court has jurisdiction to resolve the conflict" :
  CP.AppellateJurisdiction.supremeCourtHasJurisdiction (review signed) = true

end Cases.C2427962
