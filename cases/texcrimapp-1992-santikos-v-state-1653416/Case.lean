import TxLaw.Cases.Harness
import TxLaw.Rules.AL.AlcoholHoursOfSale
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1992-santikos-v-state-1653416/case.md`, formalized. -/

namespace Cases.C1653416

open TxLaw.Rules.AL

#date "the inspection" (date 1986 7 18)

/-- The Cowgirl Club, a mixed beverage permittee, about 8:30 p.m. on Friday
18 July 1986. -/
def inspection : AlcoholHoursOfSale.Sale :=
  { day := { weekday := .friday, month := 7, dayOfMonth := 18 },
    minute := 20 * 60 + 30,
    seller := .mixedBeverage }

#rules inspection

#claim "18 July 1986 was a Friday" : weekday (day 1986 7 18) = 4

#claim "The club was permitted to serve (mixed beverage hours, § 105.03)" :
  AlcoholHoursOfSale.Mixed.permitted inspection = true

#claim "The hour was one permitted under § 105.01 and its exceptions" :
  AlcoholHoursOfSale.Liquor.permittedWithExceptions inspection = true

end Cases.C1653416
