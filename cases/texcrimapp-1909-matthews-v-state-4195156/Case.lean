import TxLaw.Cases.Harness
import TxLaw.Rules.CR.CriminalLimitations
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1909-matthews-v-state-4195156/case.md`, formalized. -/

namespace Cases.C4195156

open CR.CriminalLimitations

#date "the sales were made (summer and fall of 1908)" (date 1908 6 1)

/-- An unlawful sale under the local option law: a misdemeanor (fine of $25 and
20 days in the county jail). The 1908 law had no classes; every misdemeanor
class gets the same period, so Class B stands for "a misdemeanor". -/
def sale : Facts := { kind := .other, grade := .classB }

/-- The earliest day the charge let the jury convict on: "any time during the
year 1908 and before the 11th day of December". Indictment returned
11 December 1908. -/
def earliestCharged : Dates := { committed := date 1908 1 1, presented := date 1908 12 11 }

/-- A sale in the summer of 1908, as the witness Bailey testified. -/
def summerSale : Dates := { committed := date 1908 6 21, presented := date 1908 12 11 }

#rules sale earliestCharged (periodOf sale)

#claim "Misdemeanor limitation: two years before the return of the indictment" :
  periodOf sale = .fromCommission 2

#claim "No reversible error: a sale on the earliest day the charge allowed is within limitation" :
  timely (periodOf sale) earliestCharged = true

#claim "The sales testified to (summer 1908) are within limitation" :
  timely (periodOf sale) summerSale = true

end Cases.C4195156
