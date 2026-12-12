import TxLaw.Cases.Harness
import TxLaw.Rules.Theft
import TxLaw.Rules.PE.MoneyLaundering
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2018-obrien-v-state-6241380/case.md`, formalized. -/

namespace Cases.C6241380

#date "the theft and the transfers" (date 2011 2 5)

def committed : Day := date 2011 2 5

/-- The jewelry, valued at what the refiner paid for the melted gold. -/
def stolen : Theft.Facts := { value := 2_900_000_00 }

#rules stolen committed

#claim "Theft of this jewelry is a first degree felony" :
  Theft.grade stolen = .first

#claim "Laundering the $2.9 million is a first degree felony (text of 2011)" :
  (PE.MoneyLaundering.versionOn committed).bind
    (fun v => PE.MoneyLaundering.s34_02e v 2_900_000_00) = some .first

#claim "Even the $1.2 million passed to O'Brien is first degree laundering" :
  (PE.MoneyLaundering.versionOn committed).bind
    (fun v => PE.MoneyLaundering.s34_02e v 1_200_000_00) = some .first

end Cases.C6241380
