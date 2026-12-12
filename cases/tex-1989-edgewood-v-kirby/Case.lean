import TxLaw.Cases.Harness
import TxLaw.Rules.CN.MarriageAndSchoolFinance
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1989-edgewood-v-kirby/case.md`, formalized. -/

namespace Cases.EdgewoodVKirby

open TxLaw.Rules.CN.MarriageAndSchoolFinance

#date "the Supreme Court of Texas decided the case (the record is from 1985-86)" (date 1989 10 2)

/-- Highland Park ISD, Dallas County: 35.16 cents, $4,836 a student. -/
def highlandPark : District := { rate := 3516, spendPerStudent := 4836 }
/-- Wilmer-Hutchins ISD, Dallas County: $1.05, $3,513. -/
def wilmerHutchins : District := { rate := 10500, spendPerStudent := 3513 }
/-- Deer Park ISD, Harris County: 64.37 cents, $4,846. -/
def deerPark : District := { rate := 6437, spendPerStudent := 4846 }
/-- North Forest ISD, Harris County: $1.05, $3,182. -/
def northForest : District := { rate := 10500, spendPerStudent := 3182 }
/-- The average of the 100 poorest districts: 74.5 cents, $2,978. -/
def poorestHundred : District := { rate := 7450, spendPerStudent := 2978 }
/-- The average of the 100 wealthiest: 47 cents, $7,233. -/
def wealthiestHundred : District := { rate := 4700, spendPerStudent := 7233 }

#rules highlandPark wilmerHutchins

#claim "The figures the court relied on include districts that tax more and spend less (its conclusion that there is no direct and close correlation is not itself computed)" :
  noInversion [highlandPark, wilmerHutchins, deerPark, northForest,
    poorestHundred, wealthiestHundred] = false

#claim "The poorest districts taxed more and spent less than the wealthiest" :
  inverted poorestHundred wealthiestHundred = true

#claim "Dallas County: Wilmer-Hutchins taxed about three times as hard as Highland Park and spent less" :
  inverted wilmerHutchins highlandPark = true

#claim "Harris County: North Forest taxed harder than Deer Park and spent less" :
  inverted northForest deerPark = true

#claim "Wealth per student ran 700 to 1, so at $1.00 per $100 the wealthiest district raises 700 times per student what the poorest does" :
  localYield 14000000 10000 = 700 * localYield 20000 10000

#claim "From the court's wealth figures: at the same rate Alamo Heights raises more than fourteen times what Edgewood raises" :
  14 * localYield 38854 10000 < localYield 570109 10000

end Cases.EdgewoodVKirby
