import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `cases/tex-1983-sax-v-votteler-2407818/case.md`, formalized. -/

namespace Cases.C2407818

#date "suit was filed" (date 1979 2 20)

/-- Lori Beth's own malpractice claim: thirteen when the two years ran out. -/
def daughters : Filing :=
  { source := .commonLaw, deadline := date 1978 8 5, filed := date 1979 2 20,
    discoverable := date 1976 5 10, minorAtDeadline := true }

/-- The parents' own claims for the same injury. -/
def parents : Filing := { daughters with minorAtDeadline := false }

#rules daughters
#rules parents

#claim "The minor's own claim is not barred by art. 5.82 § 4" :
  limitationsBars daughters = some false

#claim "The parents' own claims are barred by limitations" :
  limitationsBars parents = some true

#rejected "The minor's claim is barred (court of appeals)" :
  limitationsBars daughters = some true

end Cases.C2407818
