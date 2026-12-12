import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1999-surgitek-v-abel-2419866/case.md`, formalized. -/

namespace Cases.C2419866

open TxLaw.Rules.CP.AppellateJurisdiction

def filed : Day := date 1996 6 1
def signed : Day := date 1997 6 1

#date "the trial court signed the transfer order (placeholder day)" (date 1997 6 1)

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, interlocutory := true, dissent := true }

#rules (review signed)

#claim "The dissent gave the Supreme Court jurisdiction" :
  supremeCourtHasJurisdiction (review signed) = true

#claim "Ordinarily there is none over such an interlocutory appeal" :
  finalInCourtOfAppeals { review signed with dissent := false } = true

end Cases.C2419866
