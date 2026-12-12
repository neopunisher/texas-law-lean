import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1925-houston-v-magnolia-park-4209138/case.md`, formalized. -/

namespace Cases.C4209138

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "Houston's annexation election" (date 1925 4 13)
def annexed : Day := date 1925 4 13

/-- More than ten thousand inhabitants in fact (under 5,000 at the last census). -/
def magnoliaPark : City := { inhabitants := 10_001 }

#rules magnoliaPark

#claim "Magnolia Park had the right to adopt its own charter if a majority voted for it" :
  mayAdoptCharter annexed magnoliaPark 1 0 = true

end Cases.C4209138
