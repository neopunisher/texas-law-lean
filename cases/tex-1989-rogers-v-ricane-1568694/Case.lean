import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AdversePossessionPeriods
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1989-rogers-v-ricane-1568694/case.md`, formalized. -/

namespace Cases.C1568694

open TxLaw.Rules.CP.AdversePossessionPeriods

#date "the suit was filed" (date 1984 4 2)

/-- The Ricane Group's possession as its motion showed it: no title chain. -/
def ricane : Facts := { chain := .neither, cultivatesUsesEnjoys := true }

/-- From 31 December 1979 to 2 April 1984. -/
def elapsed : Elapsed := { years := 4, extraDays := 93 }

#rules ricane elapsed

#claim "More than three years had passed" : barredAfter 3 elapsed = true

#claim "Without title or color of title the three-year statute is not met" :
  s024 ricane = false

#rejected "REVERSED: limitations bars the Rogers Group's suit on this record" :
  barred ricane elapsed = true

end Cases.C1568694
