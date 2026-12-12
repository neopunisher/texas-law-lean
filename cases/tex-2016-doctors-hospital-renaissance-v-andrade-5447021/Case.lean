import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP.AppellateJurisdiction

/-! The facts of
`cases/tex-2016-doctors-hospital-renaissance-v-andrade-5447021/case.md`,
formalized. -/

namespace Cases.C5447021

#date "the trial court signed the order permitted to be appealed (date not stated)" (date 2014 6 1)

/-- The petition for review from the permissive appeal of the denial of summary
judgment; the merits turn on the partnership statute. No dissent or conflict is
relied on. -/
def review : Review :=
  { orderSigned := date 2014 6 1, actionFiled := date 2012 1 1, interlocutory := true,
    permissive := true, statuteConstruction := true }

#rules review

#claim "A petition for review is allowed from a § 51.014(d) appeal" :
  d_petitionAllowed review = true

#claim "The court of appeals' judgment is not final" : finalInCourtOfAppeals review = false

#claim "The Supreme Court has jurisdiction over the permissive appeal" :
  supremeCourtHasJurisdiction review = true

end Cases.C5447021
