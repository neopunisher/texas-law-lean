import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1885-lufkin-v-city-of-galveston-5079060/case.md`, formalized. -/

namespace Cases.C5079060

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the municipal year of the levy began" (date 1884 3 1)

/-- Galveston, a city of "more than ten thousand inhabitants". The exact number
is not in the opinion; 10,001 stands in. -/
def galveston : City := { inhabitants := 10001 }

/-- The two levies, in cents per $100 of taxable property. -/
def generalLevy : Cents := 99
def emergencyLevy : Cents := 7
/-- $100 of taxable property. -/
def perHundred : Cents := 100_00

/- `taxWithinCap` takes bare amounts. Passing them to `#rules` also feeds them to
unrelated functions of numbers, so only the city is passed; the claims below run
the rule. -/
#rules galveston

#claim "The 99-cent levy for general purposes was lawful under the art. XI § 5 ceiling" :
  taxWithinCap generalLevy perHundred = true

#claim "Both taxes (99 cents and the 7-cent emergency levy) were lawful: together within the ceiling" :
  taxWithinCap (generalLevy + emergencyLevy) perHundred = true

end Cases.C5079060
