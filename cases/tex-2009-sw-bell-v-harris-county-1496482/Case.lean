import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2009-sw-bell-v-harris-county-1496482/case.md`, formalized. -/

namespace Cases.C1496482

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the county required the relocation (2001; month and day assumed)" (date 2001 7 1)

/-- The county knowingly forced the lines out of the right-of-way to build a toll
road. -/
def relocation : Harm :=
  { taker := .politicalSubdivision, knewActWasCausingHarm := true, forPublicUse := true,
    claimantsPropertyHarmed := false }

#rules relocation

#claim "No taking: the company had no right to be paid for relocating its lines" :
  compensableHarm relocation = false

end Cases.C1496482
